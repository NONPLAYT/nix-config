{ config, lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/server/services/nginx
    ../../modules/server/services/vaultwarden
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      grub.enable = false;
      generic-extlinux-compatible = {
        enable = true;
        configurationLimit = 5;
      };
    };
  };

  networking = {
    hostName = "pi";
    networkmanager = {
      enable = true;
      ensureProfiles.profiles.home = {
        connection = {
          id = "home";
          type = "ethernet";
        };
        ipv4 = {
          method = "manual";
          address1 = "10.20.0.2/30";
          never-default = true;
        };
        ipv6.method = "disabled";
      };
    };
  };

  services.qemuGuest.enable = false;

  services.nginx.virtualHosts."_" = {
    default = true;
    rejectSSL = true;
    locations."/".return = "444";
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "wake-home" ''
      exec ${lib.getExe pkgs.wakeonlan} -i 10.20.0.3 "$(cat ${config.sops.secrets."pi/home-mac".path})"
    '')
  ];

  system.stateVersion = "26.11";
}
