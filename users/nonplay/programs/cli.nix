{ pkgs, ... }:

{
  programs = {
    bat.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    btop = {
      enable = true;
      package = pkgs.btop.override {
        cudaSupport = true;
      };
      settings = {
        color_theme = "noctalia";
        theme_background = false;
        rounded_corners = true;
        proc_sorting = "cpu direct";
        update_ms = 1000;
      };
    };
    command-not-found.enable = false;
  };
}
