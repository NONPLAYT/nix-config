{ config, pkgs, inputs, ... }:

{
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.luciole.nixosModules.default
    ./services/greetd
  ];

  programs = {
    umbriel.enable = true;
    luciole.enable = true;
  };

  services = {
    libinput.enable = true;
    seatd.enable = true;
    udisks2.enable = true;
    gvfs.enable = true;
    gnome.gnome-keyring.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;
  };

  security.pam.services.greetd.enableGnomeKeyring = true;

  fonts.packages = with pkgs; [
    font-awesome
    inter
    material-design-icons
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.symbols-only
    nerd-fonts.caskaydia-cove
    nerd-fonts.jetbrains-mono
  ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  xdg.portal = {
    xdgOpenUsePortal = true;
    extraPortals = [ config.programs.luciole.package ];
  };
}
