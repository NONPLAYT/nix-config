{ pkgs, inputs, ... }:

let
  noctaliaConfig = builtins.fromTOML (builtins.readFile ../../users/nonplay/session/noctalia/config.toml);

  wallpaper = ../.. + builtins.replaceStrings [ "/etc/nixos" ] [ "" ] noctaliaConfig.wallpaper.default.path;

  template = pkgs.writeText "limine-colors.json" (builtins.toJSON (
    builtins.listToAttrs (map
      (token: {
        name = token;
        value = "{{colors.${token}.default.hex_stripped}}";
      }) [
      "primary"
      "secondary"
      "on_surface"
      "on_surface_variant"
      "surface"
      "surface_container"
      "terminal_normal_black"
      "terminal_normal_red"
      "terminal_normal_green"
      "terminal_normal_yellow"
      "terminal_normal_blue"
      "terminal_normal_magenta"
      "terminal_normal_cyan"
      "terminal_normal_white"
      "terminal_bright_black"
      "terminal_bright_red"
      "terminal_bright_green"
      "terminal_bright_yellow"
      "terminal_bright_blue"
      "terminal_bright_magenta"
      "terminal_bright_cyan"
      "terminal_bright_white"
    ])
  ));

  rendered = pkgs.runCommand "limine-colors.json"
    { nativeBuildInputs = [ inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default ]; }
    ''
      export HOME="$TMPDIR"
      noctalia theme ${wallpaper} \
        --scheme ${noctaliaConfig.theme.wallpaper_scheme} \
        --default-mode ${noctaliaConfig.theme.mode} \
        -r ${template}:$out
    '';

  c = builtins.fromJSON (builtins.readFile rendered);

  ansi = kind: builtins.concatStringsSep ";" (map (hue: c."terminal_${kind}_${hue}") [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ]);
in
{
  boot.loader.limine.style = {
    interface = {
      brandingColor = c.primary;
      helpColor = c.on_surface_variant;
      helpColorBright = c.secondary; # the countdown digit
    };

    graphicalTerminal = {
      palette = ansi "normal";
      brightPalette = ansi "bright";
      foreground = c.on_surface;
      brightForeground = "ffffff";
      background = "40${c.surface}"; # leading byte is alpha
      brightBackground = c.surface_container;
    };
  };
}
