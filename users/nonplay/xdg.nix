{ config, ... }:

let
  home = config.home.homeDirectory;
in
{
  xdg = {
    enable = true;
    configHome = "${home}/.config";

    configFile."nixpkgs/config.nix".text = "{ allowUnfree = true; }";

    userDirs = {
      enable = true;
      setSessionVariables = false;
      createDirectories = true;
      download = "${home}/Downloads";
      videos = "${home}/Videos";
      music = "${home}/Music";
      pictures = "${home}/Pictures";
      desktop = home;
      documents = "${home}/Documents";
      publicShare = home;
      templates = home;
    };
  };
}
