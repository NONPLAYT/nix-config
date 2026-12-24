{ pkgs, ... }:

{
  imports = [
    ./noctalia
    ./umbriel
    ./night-mode
  ];

  home.packages = with pkgs; [
    pwvucontrol # pipewire gui
    playerctl # player controller
    sway-audio-idle-inhibit # idle inhibitor
    wl-clipboard # clipboard support
    hyprpicker # screen color picker
  ];

  home.sessionVariables = {
    MOZ_ENABLE_WAYLAND = 1;
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  xdg.configFile."electron-flags.conf".text = ''
    --enable-features=UseOzonePlatform
    --ozone-platform=wayland
  '';
}
