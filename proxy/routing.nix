{
  name = "relay routing";

  geo = {
    ip = {
      url = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip@202612012055/release/geoip.dat";
      hash = "sha256-YmJPNQvuVO2cpDh0ZVmW2yG7YL7s9OVwvTjJ+Wwte+8=";
    };
    site = {
      url = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite@202610120948/release/geosite.dat";
      hash = "sha256-lfFcQ+bzNWxR4UpES8nZml5IEGQAcAibe6RrMdbN8AE=";
    };
  };

  dns = {
    remote = { ip = "8.8.8.8"; doh = "https://dns.google/dns-query"; };
    domestic = { ip = "77.88.8.8"; doh = "https://77.88.8.8/dns-query"; };
    hosts = { };
  };

  globalProxy = true;
  domainStrategy = "IPIfNonMatch";

  direct = {
    sites = [
      "geosite:private"
      "geosite:category-ru"
      "geosite:whitelist"
      "geosite:microsoft"
      "geosite:apple"
      "geosite:epicgames"
      "geosite:riot"
      "geosite:escapefromtarkov"
      "geosite:steam"
      "geosite:twitch"
      "geosite:pinterest"
      "geosite:faceit"
    ];
    ips = [
      "geoip:private"
      "geoip:direct"
    ];
  };

  proxy = {
    sites = [
      "geosite:google-play"
      "geosite:github"
      "geosite:twitch-ads"
      "geosite:youtube"
      "geosite:telegram"
    ];
    ips = [ ];
  };

  block = {
    sites = [
      "geosite:win-spy"
      "geosite:torrent"
      "geosite:category-ads"
    ];
    ips = [ ];
  };
}
