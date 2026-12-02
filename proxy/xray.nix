{ config, host, lib, pkgs, xctrlNodes, xctrlUsers, ... }:

let
  apiPort = 10085;

  node = lib.findFirst (n: n.name == host) (throw "no node entry for ${host}") xctrlNodes;

  geo = (import ./routing.nix).geo;
  geoAssets = pkgs.linkFarm "xray-geoassets" {
    "geoip.dat" = pkgs.fetchurl geo.ip;
    "geosite.dat" = pkgs.fetchurl geo.site;
  };

  coverPort = 4443;

  protocolOf = i: i.protocol or "vless";
  tagOf = i: "${protocolOf i}-${i.group}";

  hysteriaNodes = lib.filter (i: protocolOf i == "hysteria") node.inbounds;
  hasHysteria = hysteriaNodes != [ ];

  acmeDir = config.security.acme.certs.${node.fqdn}.directory;

  vlessInbound = i: {
    tag = tagOf i;
    listen = "0.0.0.0";
    inherit (i) port;
    protocol = "vless";
    settings = {
      clients = [ ];
      decryption = "none";
    };
    sniffing.enabled = true;
    streamSettings = {
      network = "xhttp";
      security = "reality";
      sockopt = {
        tcpKeepAliveIdle = 60;
        tcpKeepAliveInterval = 15;
      };
      realitySettings = {
        target = "127.0.0.1:${toString coverPort}";
        xver = 1;
        serverNames = [ node.fqdn ];
        privateKey = config.sops.placeholder."${host}/xray/private-key";
        shortIds = [ config.sops.placeholder."proxy/nodes/${host}/sid" ];
      };
      xhttpSettings.path = i.path;
    };
  };

  hysteriaInbound = i: {
    tag = tagOf i;
    listen = "0.0.0.0";
    inherit (i) port;
    protocol = "hysteria";
    settings = {
      version = 2;
      clients = [ ];
    };
    sniffing.enabled = true;
    streamSettings = {
      network = "hysteria";
      security = "tls";
      tlsSettings = {
        alpn = [ "h3" ];
        certificates = [{
          certificateFile = "${acmeDir}/fullchain.pem";
          keyFile = "${acmeDir}/key.pem";
        }];
      };
      hysteriaSettings = {
        version = 2;
        udpIdleTimeout = 60;
        masquerade = {
          type = "proxy";
          url = "https://127.0.0.1";
          rewriteHost = false;
          insecure = true;
        };
      };
      finalmask.quicParams = {
        congestion = "brutal";
        brutalUp = "${toString node.bandwidth.node} mbps";
        brutalDown = "${toString node.bandwidth.node} mbps";
      };
    };
  };

  inbound = i: if protocolOf i == "hysteria" then hysteriaInbound i else vlessInbound i;

  admins = map (u: u.name) (lib.filter (u: u.admin or false) xctrlUsers);
  forwards = config.proxy.adminForwards;

  settings = {
    dns = {
      servers = [
        "https+local://1.1.1.1/dns-query"
        "https+local://8.8.8.8/dns-query"
      ];
      queryStrategy = "UseIPv4";
      hosts = { "${node.fqdn}" = "127.0.0.1"; };
    };

    log = {
      loglevel = "warning";
      access = "/var/log/xray/access.log";
      error = "/var/log/xray/error.log";
    };
    stats = { };
    api = {
      tag = "api";
      services = [ "HandlerService" "StatsService" ];
    };
    policy = {
      levels."0" = {
        statsUserUplink = true;
        statsUserDownlink = true;
      };
      system = {
        statsInboundUplink = true;
        statsInboundDownlink = true;
      };
    };
    routing = {
      domainStrategy = "IPIfNonMatch";
      rules = [
        { inboundTag = [ "api" ]; outboundTag = "api"; }
      ] ++ lib.mapAttrsToList
        (name: f: {
          user = admins;
          network = "tcp";
          port = toString f.port;
          outboundTag = "admin-${name}";
        })
        forwards
      ++ [
        { ip = [ "geoip:private" ]; outboundTag = "blocked"; }
        { protocol = [ "bittorrent" ]; outboundTag = "blocked"; }
        { domain = [ "geosite:category-ru" ]; outboundTag = "blocked"; }
        { ip = [ "geoip:direct" ]; outboundTag = "blocked"; }
      ];
    };
    inbounds = [
      {
        tag = "api";
        listen = "127.0.0.1";
        port = apiPort;
        protocol = "dokodemo-door";
        settings.address = "127.0.0.1";
      }
    ] ++ map inbound node.inbounds;
    outbounds = [
      {
        protocol = "freedom";
        tag = "direct";
        settings.domainStrategy = "UseIPv4";
      }
      { protocol = "blackhole"; tag = "blocked"; }
    ] ++ lib.mapAttrsToList
      (name: f: {
        protocol = "freedom";
        tag = "admin-${name}";
        settings = {
          redirect = f.target;
          finalRules = [{
            action = "allow";
            network = "tcp";
            ip = [ (lib.head (lib.splitString ":" f.target)) ];
            port = lib.last (lib.splitString ":" f.target);
          }];
        };
      })
      forwards;
  };
in
{
  imports = [ ./forwards.nix ];

  services.xray = {
    enable = true;
    settingsFile = config.sops.templates."xray-config.json".path;
  };

  sops.templates."xray-config.json" = {
    content = builtins.toJSON settings;
    restartUnits = [ "xray.service" ];
  };

  sops.templates."xctrl-token" = {
    content = config.sops.placeholder."proxy/token";
    restartUnits = [ "xray.service" ];
  };

  systemd.services.xray = {
    after = [ "sops-install-secrets.service" ];
    wants = [ "sops-install-secrets.service" ];
    serviceConfig.LogsDirectory = "xray";
    environment.XRAY_LOCATION_ASSET = "${geoAssets}";
    serviceConfig.LoadCredential = lib.mkForce [
      "config.json:${config.sops.templates."xray-config.json".path}"
      "xctrl-token:${config.sops.templates."xctrl-token".path}"
    ];

    serviceConfig.ExecStartPost = "-${pkgs.writeShellScript "xray-reapply" ''
      ${pkgs.curl}/bin/curl -s -o /dev/null -m 2 http://127.0.0.1:10086/health || exit 0
      exec ${pkgs.curl}/bin/curl -fsS -m 10 -X POST \
        -H "Authorization: Bearer $(< "$CREDENTIALS_DIRECTORY/xctrl-token")" \
        http://127.0.0.1:10086/sync
    ''}";
  };

  services.logrotate.settings.xray = {
    files = [ "/var/log/xray/access.log" "/var/log/xray/error.log" ];
    frequency = "daily";
    rotate = 7;
    compress = true;
    delaycompress = true;
    missingok = true;
    notifempty = true;
    postrotate = "${pkgs.systemd}/bin/systemctl kill -s USR1 xray.service || true";
  };

  networking.hosts."127.0.0.1" = [ node.fqdn ];

  services.nginx = {
    defaultListen = [
      { addr = "0.0.0.0"; port = 80; ssl = false; }
      { addr = "127.0.0.1"; port = coverPort; ssl = true; proxyProtocol = true; }
    ];
    commonHttpConfig = ''
      set_real_ip_from 127.0.0.1;
      real_ip_header proxy_protocol;
    '';
  };

  networking.firewall = {
    allowedTCPPorts = map (i: i.port) (lib.filter (i: protocolOf i == "vless") node.inbounds);
    allowedUDPPorts = map (i: i.port) hysteriaNodes;
  };

  systemd.services.xray.serviceConfig.SupplementaryGroups =
    lib.mkIf hasHysteria [ config.security.acme.certs.${node.fqdn}.group ];
}
