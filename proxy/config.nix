{ config, host, lib, xctrlApiPath, xctrlUsers, xctrlGroups, xctrlNodes, xctrlIsNode, ... }:

let
  inherit (lib) optionalAttrs;

  placeholder = config.sops.placeholder;

  routing = import ./routing.nix;

  datagramMtu = 1300;

  fingerprints = {
    default = "firefox";
  };

  xmux = {
    maxConnections = "2";
    hMaxReusableSecs = "900-1800";
  };

  protocolOf = i: i.protocol or "vless";
  tagOf = i: "${protocolOf i}-${i.group}";

  vlessLink = n: i: {
    scheme = "vless";
    inherit (i) port;
    params = {
      security = "reality";
      encryption = "none";
      type = "xhttp";
      mode = "packet-up";
      inherit (i) path;
      extra = builtins.toJSON { inherit xmux; };
      fp = fingerprints.default;
      sni = n.fqdn;
      pbk = placeholder."proxy/nodes/${n.name}/pbk";
      sid = placeholder."proxy/nodes/${n.name}/sid";
    };
  };

  hysteriaLink = n: i: {
    scheme = "hysteria2";
    inherit (i) port;
    params = {
      sni = n.fqdn;
      up = toString n.bandwidth.up;
      down = toString n.bandwidth.down;
      mtu = toString datagramMtu;
    };
  };

  node = n: {
    inherit (n) name flag fqdn;
    inbounds = map
      (i: {
        inherit (i) group;
        tag = tagOf i;
        link = if protocolOf i == "hysteria" then hysteriaLink n i else vlessLink n i;
      } // optionalAttrs (protocolOf i == "hysteria") {
        suffix = "⚡ udp";
      })
      n.inbounds;
  } // optionalAttrs (n.name == host) {
    api = "http://127.0.0.1:10086";
  };

  user = u: {
    inherit (u) name group;
    admin = u.admin or false;
    uuid = placeholder."proxy/users/${u.name}/uuid";
    sub_token = placeholder."proxy/users/${u.name}/sub_token";
  } // optionalAttrs (u ? limit) { inherit (u) limit; }
  // optionalAttrs (u ? expires) { inherit (u) expires; };

  routingProfile = {
    Name = routing.name;
    GlobalProxy = lib.boolToString routing.globalProxy;
    DomainStrategy = routing.domainStrategy;
    RemoteDNSType = "DoH";
    RemoteDNSDomain = routing.dns.remote.doh;
    RemoteDNSIP = routing.dns.remote.ip;
    DomesticDNSType = "DoH";
    DomesticDNSDomain = routing.dns.domestic.doh;
    DomesticDNSIP = routing.dns.domestic.ip;
    DnsHosts = routing.dns.hosts;
    FakeDNS = "false";
    Geoipurl = routing.geo.ip.url;
    Geositeurl = routing.geo.site.url;
    DirectSites = routing.direct.sites;
    DirectIp = routing.direct.ips;
    ProxySites = routing.proxy.sites;
    ProxyIp = routing.proxy.ips;
    BlockSites = routing.block.sites;
    BlockIp = routing.block.ips;
  };

  group = g: { inherit (g) name; } // optionalAttrs (g.limit != null) {
    inherit (g) limit;
  };
in
{
  sops.templates.xctrl = {
    path = "/run/secrets/xctrl.json";
    group = "xctrl";
    mode = "0440";
    content = builtins.toJSON ({
      sub_domain = "sub.bxteam.org";
      title = "relay for {user}";
      support_url = "https://t.me/nonplay";
      token = placeholder."proxy/token";
      state_dir = "/var/lib/xctrl";
      serve_listen = "127.0.0.1:3001";
      agent_listen = "127.0.0.1:10086";
      admin_listen = "127.0.0.1:10087";
      controller_api = "http://127.0.0.1:10087";
      api_path = xctrlApiPath;
      quota = {
        reset_day = 29;
        reset_hour = 1;
        reset_minute = 0;
        reset_utc_offset_hours = 3;
      };
      routing = {
        happ = routingProfile // {
          RouteOrder = "block-proxy-direct";
          RemoteDns = routing.dns.remote.ip;
          DomesticDns = routing.dns.domestic.ip;
          UseChunkFiles = "true";
        };
        incy = routingProfile;
      };
      fingerprints = removeAttrs fingerprints [ "default" ];
      app_headers.rabbit-hole = {
        display-mode = "single";
        use-progress-bar = "1";
      };
      clash = {
        selector = "PROXY";
        auto = "⚡️ Авто";
        groups = [{ name = "PROXY-UDP"; scheme = "hysteria2"; }];
        profile = builtins.readFile ./profiles/clash.yaml;
      };
      groups = map group xctrlGroups;
      nodes = map node xctrlNodes;
      users = map user xctrlUsers;
    } // optionalAttrs xctrlIsNode {
      node = host;
      mihomo = {
        inherit (config.proxy.mihomo) api;
        secret = placeholder."proxy/token";
        base = config.proxy.mihomo.settings;
      };
    });
  };

  users.groups.xctrl = { };
  users.users.xctrl = {
    isSystemUser = true;
    group = "xctrl";
  };
}
