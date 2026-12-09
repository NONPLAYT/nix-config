{ config, pkgs, ... }:

let
  rendered = "${config.xdg.configHome}/telegram-desktop/themes/noctalia.tdesktop-theme";
in
{
  home.packages = [ pkgs.ayugram-desktop ];

  xdg.configFile."noctalia/telegram.toml".source = (pkgs.formats.toml { }).generate "noctalia-telegram.toml" {
    theme.templates.user.telegram = {
      input_path = "${./noctalia.tdesktop-theme}";
      output_path = rendered;
    };
  };

  xdg.dataFile."AyuGramDesktop/themes/noctalia.tdesktop-theme".source =
    config.lib.file.mkOutOfStoreSymlink rendered;
}
