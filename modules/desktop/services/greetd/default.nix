{ config, pkgs, ... }:

let
  umbriel = "${config.programs.umbriel.package}/bin/start-umbriel";
in
{
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = umbriel;
        user = "nonplay";
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --cmd '${umbriel}' --remember --remember-session";
        user = "greeter";
      };
    };
  };
}
