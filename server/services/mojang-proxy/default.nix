{ config, tunnel, tunneled, ... }:

{
  services.cloudflared.tunnels.${tunnel}.ingress."mojang.bxteam.org" = "http://127.0.0.1:80";

  services.nginx.virtualHosts."mojang.bxteam.org" = tunneled // {
    locations."/".return = "404";
    locations."= /session/minecraft/hasJoined" = {
      proxyPass = "https://sessionserver.mojang.com";
      recommendedProxySettings = false;
      extraConfig = ''
        include ${config.sops.templates."mojang-proxy-key.conf".path};
        limit_req zone=mojang burst=20 nodelay;
        proxy_ssl_server_name on;
        proxy_pass_request_headers off;
        proxy_set_header Host sessionserver.mojang.com;
      '';
    };
    locations."~ \"^/users/profiles/minecraft/[A-Za-z0-9_]{1,16}$\"" = {
      proxyPass = "https://api.mojang.com";
      recommendedProxySettings = false;
      extraConfig = ''
        include ${config.sops.templates."mojang-proxy-key.conf".path};
        limit_req zone=mojang burst=20 nodelay;
        proxy_ssl_server_name on;
        proxy_pass_request_headers off;
        proxy_set_header Host api.mojang.com;
      '';
    };
  };

  services.nginx.appendHttpConfig = ''
    limit_req_zone $server_name zone=mojang:1m rate=10r/s;
  '';

  sops.templates."mojang-proxy-key.conf" = {
    owner = config.services.nginx.user;
    restartUnits = [ "nginx.service" ];
    content = ''
      if ($http_x_proxy_key != "${config.sops.placeholder."stockholm/mojang-proxy/key"}") {
        return 403;
      }
    '';
  };
}
