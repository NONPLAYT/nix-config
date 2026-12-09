{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/server/services/cloudflared
    ../../modules/server/services/frp
    ../../modules/server/services/mailserver
    ../../modules/server/services/mojang-proxy
    ../../modules/server/services/nginx
    ../../modules/server/services/reposilite
    ../../modules/server/services/rfc-bot
    ../../modules/server/services/vaultwarden
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader.grub = {
      enable = true;
      device = "/dev/sda";
    };
  };

  networking = {
    hostName = "stockholm";
    enableIPv6 = false;
    dhcpcd = {
      enable = true;
      extraConfig = "nooption domain_name_servers";
    };
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
  };

  time.timeZone = "Europe/Stockholm";
}
