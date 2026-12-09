{
  imports = [
    ./flatpak.nix
    ./mime.nix
    ./packages.nix
    ./programs
    ./services.nix
    ./session
    ./theme.nix
    ./xdg.nix
  ];

  programs.home-manager.enable = true;

  home = {
    username = "nonplay";
    homeDirectory = "/home/nonplay";
    stateVersion = "24.11";

    sessionVariables = {
      BROWSER = "helium";
      DISPLAY = ":0";
      GIT_ASKPASS = "";
    };
  };

  systemd.user.startServices = "sd-switch";
  news.display = "silent";
}
