{ config, pkgs, ... }:

let
  night-mode-rgb = pkgs.writers.writePython3Bin "night-mode-rgb" { } (builtins.readFile ./rgb.py);
  night-mode-mouse = pkgs.writers.writePython3Bin "night-mode-mouse" { } (builtins.readFile ./mouse.py);
  night-mode-keyboard = pkgs.writers.writePython3Bin "night-mode-keyboard" { } (builtins.readFile ./keyboard.py);

  night-mode = pkgs.writeShellApplication {
    name = "night-mode";
    runtimeInputs = [
      config.programs.noctalia.package
      night-mode-rgb
      night-mode-mouse
      pkgs.jq
      pkgs.power-profiles-daemon
      pkgs.systemd
      pkgs.util-linux
    ];
    text = ''
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/night-mode"
      mkdir -p "$(dirname "$state")"

      exec 9> "$XDG_RUNTIME_DIR/night-mode.lock"
      flock -n 9 || exit 0

      if [ -e "$state" ]; then
        umbriel outputs --json | jq -r '.[] | select(.enabled | not) | .name' |
          while read -r output; do umbriel msg output-enable "$output" || true; done
        noctalia msg dpms-on || true
        powerprofilesctl set "$(cat "$state")" || true
        rm "$state"
        systemctl --user stop night-mode-keyboard || true
        [ ! -e "$state.rgb" ] || night-mode-rgb restore "$state.rgb" || true
        [ ! -e "$state.mouse" ] || night-mode-mouse restore "$state.mouse"
      else
        noctalia msg session lock || true
        powerprofilesctl get > "$state"
        powerprofilesctl set power-saver || true
        night-mode-rgb off "$state.rgb" || true
        night-mode-mouse off "$state.mouse" || true
        systemctl --user start night-mode-keyboard || true
        for _ in {1..30}; do
          [ "$(loginctl show-session "$(loginctl show-user "$USER" -p Display --value)" -p LockedHint --value)" != yes ] || break
          sleep 0.1
        done
        # Any input turns the monitors back on after dpms-off, but not after output-disable.
        umbriel outputs --json | jq -r '.[] | select(.enabled) | .name' |
          while read -r output; do umbriel msg output-disable "$output" || true; done
      fi
    '';
  };
in
{
  home.packages = [
    night-mode
    pkgs.openrgb
  ];

  systemd.user.services.night-mode-keyboard = {
    Unit.Description = "Keep the keyboard lighting off";
    Service = {
      ExecStart = "${night-mode-keyboard}/bin/night-mode-keyboard";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
