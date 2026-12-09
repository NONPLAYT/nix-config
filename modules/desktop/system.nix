{ pkgs, ... }:

{
  networking = {
    useDHCP = false;
    networkmanager.enable = true;
  };
  systemd.services.NetworkManager-wait-online.serviceConfig = {
    ExecStart = [
      ""
      "${pkgs.networkmanager}/bin/nm-online -q --timeout=2"
    ];
    SuccessExitStatus = [ "1" ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Experimental = true;
      FastConnectable = true;
    };
  };

  services.blueman.enable = true;

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  services.userborn.enable = true;
  system.etc.overlay.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
