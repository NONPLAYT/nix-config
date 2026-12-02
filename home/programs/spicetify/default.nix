{ inputs, pkgs, config, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  cfg = config.programs.spicetify;

  colorsFile = "${config.xdg.stateHome}/spicetify/noctalia-colors.json";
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
          src = ./extension;
          name = "noctalia.js";
        }
      ];

    experimentalFeatures = true;

    enabledCustomApps = with spicePkgs.apps; [
      lyricsPlus
    ];
  };

  home.packages = cfg.theme.extraPkgs ++ [
    (cfg.spicedSpotify.overrideAttrs (old: {
      dontCheckForBrokenSymlinks = true;
      postInstall = old.postInstall + ''
        ln -s '${colorsFile}' "$out/share/spotify/Apps/xpui/extensions/noctalia-colors.json"
      '';
    }))
  ];
}
