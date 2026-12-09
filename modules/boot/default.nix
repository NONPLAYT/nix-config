{ lib, ... }:

{
  imports = [
    ./patch.nix
    ./theme.nix
  ];

  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };

    limine = {
      enable = true;
      maxGenerations = lib.mkDefault 3;
      secureBoot.enable = lib.mkDefault true;

      style = {
        wallpapers = [ ];

        graphicalTerminal = {
          margin = 64;
          marginGradient = 24;
        };
      };
    };
  };
}
