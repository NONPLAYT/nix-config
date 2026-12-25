{ pkgs
, inputs
, ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./vault-backup.nix
    inputs.hardware.nixosModules.common-cpu-amd

    ../../modules/boot
    ../../modules/hardware/nvidia.nix
    ../../modules/desktop/services/printing
  ];

  boot = {
    binfmt.emulatedSystems = [ "aarch64-linux" ];
    kernelPackages = pkgs.linuxPackages_latest;
    extraModulePackages = [
      pkgs.linuxPackages_latest.v4l2loopback
      pkgs.linuxPackages_latest.nct6687d
    ];

    kernelParams = [ "nvidia-drm.fbdev=1" "preempt=full" ];
    kernelModules = [ "tun" "v4l2loopback" "ntsync" "hid_playstation" "nct6687" ];
    blacklistedKernelModules = [ "nct6683" ];

    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=0 card_label="OBS Virtual Camera" exclusive_caps=1
    '';

    loader.limine.extraEntries = ''
      /Windows 11
        protocol: efi
        path: guid(ee7a92b1-a072-461a-ac7d-7816643be29f):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
  };

  services.udev.packages = [
    pkgs.openrgb
    (pkgs.writeTextDir "lib/udev/rules.d/60-peripheral-lighting.rules" ''
      SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="04d9", ATTR{idProduct}=="a09f", TAG+="uaccess"
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="258a", ATTRS{idProduct}=="0163", TAG+="uaccess"
    '')
  ];

  networking = {
    hostName = "home";
    domain = "bxteam.org";

    networkmanager.ensureProfiles.profiles.pi = {
      connection = {
        id = "pi";
        type = "ethernet";
        interface-name = "enp42s0";
      };
      ethernet.wake-on-lan = 64;
      ipv4 = {
        method = "manual";
        address1 = "10.20.0.1/30";
        never-default = true;
      };
      ipv6.method = "link-local";
    };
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
