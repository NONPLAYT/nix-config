{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;

  xdg.configFile."fontconfig/conf.d/99-ui-font-aliases.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <alias binding="strong">
        <family>Adwaita Sans</family>
        <prefer><family>JetBrainsMono Nerd Font Propo</family></prefer>
      </alias>
      <alias binding="strong">
        <family>Cantarell</family>
        <prefer><family>JetBrainsMono Nerd Font Propo</family></prefer>
      </alias>
      <alias binding="strong">
        <family>Adwaita Mono</family>
        <prefer><family>JetBrainsMono Nerd Font Mono</family></prefer>
      </alias>
    </fontconfig>
  '';

  home.pointerCursor = {
    enable = true;
    package = pkgs.kdePackages.breeze;
    name = "breeze_cursors";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    gtk4.theme = null;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    font = {
      name = "JetBrainsMono Nerd Font Propo";
      size = 10;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    cursorTheme = {
      name = "breeze_cursors";
      package = pkgs.kdePackages.breeze;
      size = 24;
    };

    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
}
