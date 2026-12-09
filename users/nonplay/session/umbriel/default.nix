{ inputs, ... }:

{
  imports = [ inputs.umbriel.homeModules.default ];

  programs.umbriel = {
    enable = true;
    package = null;
    settings = ./config.toml;
  };

  xdg.configFile."umbriel/config".source = ./config;
}
