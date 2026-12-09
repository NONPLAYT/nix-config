{ pkgs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/server/services/nginx
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader.grub = {
      enable = true;
      device = "/dev/sda";
    };
  };

  systemd.generators.systemd-gpt-auto-generator = "/dev/null";

  networking = {
    hostName = "vega";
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

  users.users.root.openssh.authorizedKeys.keys = lib.mkAfter [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKGvxxKIkxf7R7XYY0wmTbIgtGJ5zh5T8tmbo1Rv1LXc eblan@asgard"
  ];

  # Cover site for the proxy node: reality and hysteria both fall back to it.
  services.nginx.virtualHosts."notes.bxteam.org" = {
    enableACME = true;
    forceSSL = true;
    root = ./site;
  };
}
