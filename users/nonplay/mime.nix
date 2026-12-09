{ lib, ... }:

let
  apps = {
    "helium.desktop" = [
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "application/xml"
      "application/rdf+xml"
      "application/rss+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/chromium"
      "application/pdf"
      "image/png"
      "image/jpeg"
      "image/gif"
      "image/webp"
      "image/avif"
      "image/bmp"
      "image/svg+xml"
      "image/vnd.microsoft.icon"
    ];
    "org.gnome.Loupe.desktop" = [
      "image/tiff"
      "image/svg+xml-compressed"
      "image/jxl"
      "image/heic"
      "image/qoi"
      "image/vnd-ms.dds"
      "image/vnd.radiance"
      "image/x-dds"
      "image/x-exr"
      "image/x-portable-anymap"
      "image/x-portable-bitmap"
      "image/x-portable-graymap"
      "image/x-portable-pixmap"
      "image/x-qoi"
      "image/x-tga"
    ];
    "dev.zed.Zed.desktop" = [
      "text/plain"
      "text/markdown"
      "text/css"
      "text/javascript"
      "text/x-c"
      "text/x-c++"
      "text/x-c++hdr"
      "text/x-c++src"
      "text/x-chdr"
      "text/x-csrc"
      "text/x-go"
      "text/x-java"
      "text/x-makefile"
      "text/x-moc"
      "text/x-pascal"
      "text/x-python"
      "text/x-rust"
      "text/x-tcl"
      "text/x-tex"
      "text/english"
      "application/json"
      "application/toml"
      "application/x-yaml"
      "application/x-zerosize"
      "x-scheme-handler/zed"
    ];
    "kitty.desktop" = [
      "application/x-sh"
      "application/x-shellscript"
    ];
    "org.gnome.FileRoller.desktop" = [
      "application/zip"
      "application/x-tar"
      "application/x-compressed-tar"
      "application/x-bzip-compressed-tar"
      "application/x-xz-compressed-tar"
      "application/x-zstd-compressed-tar"
      "application/gzip"
      "application/x-7z-compressed"
      "application/x-rar"
      "application/x-rar-compressed"
      "application/vnd.rar"
      "application/x-cd-image"
    ];
    "vlc.desktop" = [
      "audio/aac"
      "audio/ac3"
      "audio/basic"
      "audio/flac"
      "audio/m4a"
      "audio/midi"
      "audio/mp3"
      "audio/mp4"
      "audio/mpeg"
      "audio/mpegurl"
      "audio/ogg"
      "audio/opus"
      "audio/vorbis"
      "audio/wav"
      "audio/webm"
      "audio/x-aac"
      "audio/x-aiff"
      "audio/x-ape"
      "audio/x-flac"
      "audio/x-m4a"
      "audio/x-matroska"
      "audio/x-mp3"
      "audio/x-mpeg"
      "audio/x-mpegurl"
      "audio/x-ms-wma"
      "audio/x-musepack"
      "audio/x-pn-realaudio"
      "audio/x-vorbis+ogg"
      "audio/x-wav"
      "audio/x-wavpack"
      "video/3gpp"
      "video/3gpp2"
      "video/avi"
      "video/divx"
      "video/dv"
      "video/mp2t"
      "video/mp4"
      "video/mpeg"
      "video/ogg"
      "video/quicktime"
      "video/webm"
      "video/x-avi"
      "video/x-flv"
      "video/x-m4v"
      "video/x-matroska"
      "video/x-mpeg"
      "video/x-ms-wmv"
      "video/x-msvideo"
      "video/x-ogm+ogg"
      "video/x-theora+ogg"
    ];
    "dev.noctalia.luciole.desktop" = [
      "inode/directory"
    ];
    "steam.desktop" = [
      "x-scheme-handler/steam"
      "x-scheme-handler/steamlink"
    ];
    "com.ayugram.desktop.desktop" = [
      "x-scheme-handler/tg"
      "x-scheme-handler/tonsite"
    ];
    "com.discordapp.Discord.desktop" = [
      "x-scheme-handler/discord"
    ];
    "riven.desktop" = [
      "x-scheme-handler/riven"
      "application/x-riven-pack"
      "application/x-modrinth-modpack+zip"
    ];
    "appimage-run.desktop" = [
      "application/vnd.appimage"
      "application/x-iso9660-appimage"
    ];
    "libreoffice-calc.desktop" = [
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.ms-excel"
    ];
    "libreoffice-writer.desktop" = [
      "application/vnd.oasis.opendocument.text"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/msword"
    ];
    "libreoffice-impress.desktop" = [
      "application/vnd.oasis.opendocument.presentation"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.ms-powerpoint"
    ];
  };
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = lib.concatMapAttrs (app: mimes: lib.genAttrs mimes (_: app)) apps;
  };
}
