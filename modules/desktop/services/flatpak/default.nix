{ config, inputs, ... }:

{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  services.flatpak = {
    enable = true;

    overrides.settings.global.Environment.TZ = config.time.timeZone;

    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];

    packages = [
      "com.discordapp.Discord"
      "org.vinegarhq.Sober"
      "org.vinegarhq.Vinegar"
      "com.soulfiremc.soulfire"
    ];

    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
