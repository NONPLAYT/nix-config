{ config, host, lib, pkgs, xctrlNodes, xctrlUsers, ... }:

let
  apiPort = 9090;
  coverPort = 4443;
  forwardDomain = "xctrl";

  node = lib.findFirst (n: n.name == host) (throw "no node entry for ${host}") xctrlNodes;

  ruleSets = {
    torrent = {
      behavior = "domain";
      url = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite@202610120948/release/mihomo/torrent.mrs";
      hash = "sha256-AFGOdrpm/KLHb/802RkiWxUZ2LxCD5pPSgYMtfRidEo=";
    };
    category-ru = {
      behavior = "domain";
      url = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite@202610120948/release/mihomo/category-ru.mrs";
      hash = "sha256-I5IkQy2J4UHF+JT+83GljWHoyFEz8lcyj72/QvOZ6h4=";
    };
    direct = {
      behavior = "ipcidr";
      url = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip@202612012055/release/mihomo/direct.mrs";
      hash = "sha256-eAuruEuv5fKPzXX0zYSNzQbNiOVoVo+xACcxUPlnvtk=";
    };
  };
  ruleSetDir = pkgs.linkFarm "mihomo-rule-sets"
    (lib.mapAttrs' (name: r: lib.nameValuePair "${name}.mrs" (pkgs.fetchurl { inherit (r) url hash; })) ruleSets);

  protocolOf = i: i.protocol or "vless";
  tagOf = i: "${protocolOf i}-${i.group}";

  hysteriaNodes = lib.filter (i: protocolOf i == "hysteria") node.inbounds;
  hasHysteria = hysteriaNodes != [ ];

  acmeDir = config.security.acme.certs.${node.fqdn}.directory;
  cover = "127.0.0.1:${toString coverPort}";

  vlessListener = i: {
    name = tagOf i;
    type = "vless";
    listen = "0.0.0.0";
    inherit (i) port;
    users = [ ];
    xhttp-config.path = i.path;
    reality-config = {
      dest = cover;
      private-key = config.sops.placeholder."${host}/mihomo/private-key";
      short-id = [ config.sops.placeholder."proxy/nodes/${host}/sid" ];
      server-names = [ node.fqdn ];
    };
  };

  hysteriaListener = i: {
    name = tagOf i;
    type = "hysteria2";
    listen = "0.0.0.0";
    inherit (i) port;
    users = { };
    certificate = "${acmeDir}/fullchain.pem";
    private-key = "${acmeDir}/key.pem";
    alpn = [ "h3" ];
    up = "${toString node.bandwidth.node} Mbps";
    down = "${toString node.bandwidth.node} Mbps";
    masquerade = "https://${cover}";
  };

  listener = i: if protocolOf i == "hysteria" then hysteriaListener i else vlessListener i;

  admins = lib.concatStringsSep "/" (map (u: u.name) (lib.filter (u: u.admin or false) xctrlUsers));
  forwards = config.proxy.adminForwards;
  forwardName = name: "${name}.${forwardDomain}";

  settings = {
    mode = "rule";
    log-level = "warning";
    ipv6 = false;
    external-controller = "127.0.0.1:${toString apiPort}";
    secret = config.sops.placeholder."proxy/token";

    dns = {
      enable = true;
      ipv6 = false;
      nameserver = [
        "https://1.1.1.1/dns-query"
        "https://8.8.8.8/dns-query"
      ];
    };
    hosts = {
      "${node.fqdn}" = "127.0.0.1";
    } // lib.mapAttrs' (name: f: lib.nameValuePair (forwardName name) f.address) forwards;

    sniffer = {
      enable = true;
      override-destination = false;
      parse-pure-ip = true;
      sniff = {
        HTTP.ports = [ 80 ];
        TLS.ports = [ 443 ];
        QUIC.ports = [ 443 ];
      };
    };

    rule-providers = lib.mapAttrs
      (name: r: {
        type = "file";
        inherit (r) behavior;
        format = "mrs";
        path = "./rules/${name}.mrs";
      })
      ruleSets;

    listeners = map listener node.inbounds;

    rules = [
      "IN-TYPE,INNER,DIRECT"
    ] ++ lib.mapAttrsToList
      (name: f: "AND,((IN-USER,${admins}),(DOMAIN,${forwardName name}),(DST-PORT,${toString f.port})),DIRECT")
      forwards
    ++ [
      "GEOIP,lan,REJECT"
      "IP-CIDR,100.64.0.0/10,REJECT"
      "RULE-SET,torrent,REJECT"
      "DST-PORT,6881-6999,REJECT"
      "DST-PORT,51413,REJECT"
      "RULE-SET,category-ru,REJECT"
      "RULE-SET,direct,REJECT"
      "MATCH,DIRECT"
    ];
  };
in
{
  imports = [ ./forwards.nix ];

  options.proxy.mihomo = {
    api = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = "127.0.0.1:${toString apiPort}";
    };
    settings = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      default = settings;
    };
  };

  config = {
    services.mihomo = {
      enable = true;
      configFile = config.sops.templates."mihomo.json".path;
    };

    sops.templates."mihomo.json" = {
      content = builtins.toJSON settings;
      restartUnits = [ "mihomo.service" ];
    };

    sops.templates."xctrl-token" = {
      content = config.sops.placeholder."proxy/token";
      restartUnits = [ "mihomo.service" ];
    };

    systemd.services.mihomo = {
      after = [ "sops-install-secrets.service" ];
      wants = [ "sops-install-secrets.service" ];
      environment.SAFE_PATHS = acmeDir;
      serviceConfig = {
        LoadCredential = [ "xctrl-token:${config.sops.templates."xctrl-token".path}" ];
        AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
        CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
        PrivateUsers = lib.mkForce false;
        RestrictAddressFamilies = lib.mkForce "AF_INET AF_INET6 AF_NETLINK";
        SupplementaryGroups = lib.mkIf hasHysteria [ config.security.acme.certs.${node.fqdn}.group ];
        ExecStartPre = "${pkgs.coreutils}/bin/ln -sfn ${ruleSetDir} \${STATE_DIRECTORY}/rules";
        ExecStartPost = "-${pkgs.writeShellScript "mihomo-reapply" ''
          ${pkgs.curl}/bin/curl -s -o /dev/null -m 2 http://127.0.0.1:10086/health || exit 0
          exec ${pkgs.curl}/bin/curl -fsS -m 10 --retry 5 --retry-connrefused --retry-all-errors -X POST \
            -H "Authorization: Bearer $(< "$CREDENTIALS_DIRECTORY/xctrl-token")" \
            http://127.0.0.1:10086/sync
        ''}";
      };
    };

    networking.hosts."127.0.0.1" = [ node.fqdn ];

    services.nginx.defaultListen = [
      { addr = "0.0.0.0"; port = 80; ssl = false; }
      { addr = "127.0.0.1"; port = coverPort; ssl = true; }
    ];

    networking.firewall = {
      allowedTCPPorts = map (i: i.port) (lib.filter (i: protocolOf i == "vless") node.inbounds);
      allowedUDPPorts = map (i: i.port) hysteriaNodes;
    };
  };
}
