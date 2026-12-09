{ inputs, pkgs, config, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  cfg = config.programs.spicetify;

  template = "${inputs.noctalia-templates}/spicetify-noctalia/noctalia.js";
  rendered = "${config.xdg.stateHome}/spicetify/noctalia.js";
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.spicetify ];

  programs.spicetify = {
    enable = false;

    theme = spicePkgs.themes.comfy // {
      injectThemeJs = false;

      additionalCss = ''
        /* Comfy appends its Discord/GitHub buttons and the close button in a bare
           div, which Spotify 1.3 stacks vertically over the title. */
        .main-trackCreditsModal-header > div:last-child {
          display: flex;
          align-items: center;
          gap: 8px;
        }

        /* Spotify tints the action bar with the cover art's color; with the page
           in noctalia colors that reads as a stray band. */
        .main-actionBarBackground-background {
          background-color: transparent !important;
          background-image: none !important;
        }
      '';
    };

    enabledExtensions =
      (with spicePkgs.extensions; [
        beautifulLyrics
        fullAppDisplayMod
        history
        playNext
        volumePercentage
        showQueueDuration
        copyToClipboard
        hidePodcasts
      ])
      ++ [
        {
          src = "${inputs.noctalia-templates}/spicetify-noctalia";
          name = "noctalia.js";
        }
      ];

    experimentalFeatures = true;

    enabledCustomApps = with spicePkgs.apps; [
      lyricsPlus
    ];
  };

  xdg.configFile."noctalia/spicetify.toml".source = (pkgs.formats.toml { }).generate "noctalia-spicetify.toml" {
    theme.templates.user.spicetify = {
      input_path = template;
      output_path = rendered;
    };
  };

  home.packages = cfg.theme.extraPkgs ++ [
    (cfg.spicedSpotify.overrideAttrs (old: {
      dontCheckForBrokenSymlinks = true;
      postInstall = old.postInstall + ''
        ln -sf '${rendered}' "$out/share/spotify/Apps/xpui/extensions/noctalia.js"
      '';
    }))
  ];
}
