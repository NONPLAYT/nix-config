final: prev: {
  librepods-airpods = prev.callPackage ./librepods-airpods.nix { };
  pgtui = prev.callPackage ./pgtui.nix { };
  rkn-block-checker = prev.callPackage ./rkn-block-checker.nix { };
  spotify = prev.callPackage ./spotify.nix { inherit (prev) spotify; };
  xray = prev.callPackage ./xray.nix { inherit (prev) xray; };
}
