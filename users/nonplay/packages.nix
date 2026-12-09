{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    bun # bun
    python3 # python3
    gh # github cli
    jetbrains.idea # intellij idea
    sqlite # cli sqlite db viewer
    pgtui # tui postgres client
    typst # typesetting to pdf
    tinymist # typst lsp and previewer
    sops # sops
    age # age

    filezilla # ftp and sftp client
    anydesk # remote desktop
    mtr # better traceroute
    dnsutils # dnsutils
    tcpdump # tcp dump
    cloudflared # cloudflare tunnel cli
    qbittorrent # torrent client

    file # file
    file-roller # archive manager
    unar # decompress files
    zip # compress files
    ntfs3g # ntfs driver
    appimage-run # tool to run appimage in nixos
    loupe # image viewer

    vlc # video player
    mediainfo # media info
    flac # tagging support
    naps2 # scanner for printers

    hydralauncher # game launcher with torrent client
    inputs.riven.packages.${pkgs.stdenv.hostPlatform.system}.riven # riven launcher, gui and cli
    r2modman # modding tool
    scanmem # memory scanner

    any-nix-shell # zsh support for nix shell
    fetch # 3d fastfetch
    eza # ls but better
    jq # json parser
    dex # .config/autostart helper for WMs
    xrdb # xrdb for setting Xft.dpi
    adw-gtk3 # gtk3 theme
    volatility3 # mem dump viewer
  ];
}
