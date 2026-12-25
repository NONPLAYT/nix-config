{ ... }:

let
  domain = "vault.bxteam.org";
in
{
  services = {
    vaultwarden = {
      enable = true;
      dbBackend = "sqlite";
      backupDir = "/var/backup/vaultwarden";
      config = {
        DOMAIN = "https://${domain}";
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8222;
        ENABLE_WEBSOCKET = true;
        SIGNUPS_ALLOWED = false;
        INVITATIONS_ALLOWED = false;
        IP_HEADER = "X-Real-IP";
      };
    };

    nginx.virtualHosts.${domain} = {
      enableACME = true;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8222";
        proxyWebsockets = true;
      };
    };

    fail2ban.jails.vaultwarden.settings = {
      enabled = true;
      backend = "systemd";
      filter = "vaultwarden";
      port = "80,443";
      findtime = "10m";
      maxretry = 5;
      bantime = "1h";
    };
  };

  environment.etc."fail2ban/filter.d/vaultwarden.local".text = ''
    [Definition]
    failregex = ^.*Username or password is incorrect\. Try again\. IP: <ADDR>\. Username:.*$
                ^.*Invalid TOTP code!.* IP: <ADDR>.*$
    journalmatch = _SYSTEMD_UNIT=vaultwarden.service
  '';
}
