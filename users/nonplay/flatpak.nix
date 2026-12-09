{ inputs, ... }:

{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

  services.flatpak = {
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
        name = "artcraft-oci";
        location = "https://getartcraft.com/artcraft-oci.flatpakrepo";
      }
    ];

    packages = [
      {
        appId = "ai.storyteller.photocraft";
        origin = "artcraft-oci";
      }
    ];

    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
  };
}
