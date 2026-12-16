{ pkgs
, inputs
, ...
}:

{
  imports = [
    ./hardware-configuration.nix
    inputs.hardware.nixosModules.common-cpu-amd

    ../../modules/boot
    ../../modules/hardware/nvidia.nix
    ../../modules/desktop/services/frp
    ../../modules/desktop/services/printing
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    extraModulePackages = [
      pkgs.linuxPackages_latest.v4l2loopback
    ];

    kernelParams = [ "nvidia-drm.fbdev=1" "preempt=full" ];
    kernelModules = [ "tun" "v4l2loopback" "ntsync" "hid_playstation" ];

    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=0 card_label="OBS Virtual Camera" exclusive_caps=1
    '';

    loader.limine.extraEntries = ''
      /Windows 11
        protocol: efi
        path: guid(ee7a92b1-a072-461a-ac7d-7816643be29f):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
  };

  networking = {
    hostName = "home";
    domain = "bxteam.org";
  };

  home-manager.users.nonplay.xdg.configFile = {
    "umbriel/outputs.toml".text = ''
      [output.HDMI-A-1]
      mode = "1920x1080@60"
      scale = 1.0
      transform = "normal"
      position = [0, 0]
    '';
  };

  programs.steam.gamescopeSession.args = [
    "-W"
    "1920"
    "-H"
    "1080"
    "-r"
    "60"
  ];

  system.stateVersion = "26.05";
}
