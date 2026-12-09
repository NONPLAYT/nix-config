{ pkgs
, lib
, ...
}:

{
  imports = [
    ../common
    ./system.nix
    ./session.nix
    ./gaming.nix
    ./user.nix
    ./programs/helium
    ./services/flatpak
    ./services/mihomo
    ./services/pipewire
  ];

  networking = {
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    enableIPv6 = lib.mkDefault false;
    networkmanager.dns = "none";

    firewall = {
      allowedTCPPorts = [ 7000 7001 7100 ];
      allowedUDPPorts = [ 6000 6001 7011 ];
    };
  };

  programs = {
    dconf.enable = true;
    nix-ld.enable = true;
    nix-index-database.comma.enable = true;
  };

  environment = {
    systemPackages = with pkgs; [
      sbctl
      curl
      wget
      lm_sensors
      nettools
      usb-modeswitch
      libinput
      uxplay
    ];
  };

  security.sudo-rs.enable = true;

  nix.settings = {
    trusted-users = lib.mkAfter [ "nonplay" ];
    fallback = true;
    connect-timeout = 5;
    stalled-download-timeout = 30;
    substituters = lib.mkAfter [
      "https://noctalia.cachix.org"
      "https://zed.cachix.org"
    ];
    trusted-public-keys = lib.mkAfter [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU="
    ];
  };
}
