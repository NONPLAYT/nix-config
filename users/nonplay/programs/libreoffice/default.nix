{ config, inputs, lib, pkgs, ... }:

let
  libreoffice = pkgs.libreoffice-stable;
  upstream = "${inputs.noctalia-templates}/libreoffice";
  state = "${config.xdg.stateHome}/noctalia/libreoffice";

  defaults = pkgs.writeText "Defaults.xcu" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <oor:component-data xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" oor:name="Common" oor:package="org.openoffice.Office">
      <node oor:name="Misc">
        <!-- 255 = toolbar in the dialog color only, no module tint -->
        <prop oor:name="NotebookbarColorTransparency" oor:op="fuse"><value>255</value></prop>
      </node>
    </oor:component-data>
  '';

  scheme = pkgs.writeText "Scheme.xcu" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <oor:component-data xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" oor:name="UI" oor:package="org.openoffice.Office">
      <node oor:name="ColorScheme">
        <prop oor:name="CurrentColorScheme" oor:op="fuse"><value>Noctalia</value></prop>
      </node>
    </oor:component-data>
  '';

  apply = pkgs.writeShellApplication {
    name = "noctalia-libreoffice-theme";
    runtimeInputs = [ libreoffice pkgs.perl pkgs.zip pkgs.procps pkgs.systemd ];
    text = ''
      state=${lib.escapeShellArg state}
      oxt="$state/noctalia.oxt"
      ext_id="dev.noctalia.libreoffice.theme"
      registry="''${XDG_CONFIG_HOME:-$HOME/.config}/libreoffice/4/user/registrymodifications.xcu"

      build() {
        local pkg="$state/pkg"
        rm -rf "$pkg"
        mkdir -p "$pkg/META-INF"
        perl -pe 's{<value>([0-9a-fA-F]{6})</value>}{"<value>" . hex($1) . "</value>"}ge' \
          "$state/Theme_Colors.xcu" >"$pkg/Theme_Colors.xcu"
        cp ${defaults} "$pkg/Defaults.xcu"
        cp ${scheme} "$pkg/Scheme.xcu"
        cp ${upstream}/description.xml ${upstream}/pkg-description.en "$pkg/"
        cat >"$pkg/META-INF/manifest.xml" <<'EOF'
      <?xml version="1.0" encoding="UTF-8"?>
      <manifest:manifest xmlns:manifest="http://openoffice.org/2001/manifest">
        <manifest:file-entry manifest:full-path="Theme_Colors.xcu" manifest:media-type="application/vnd.sun.star.configuration-data"/>
        <manifest:file-entry manifest:full-path="Defaults.xcu" manifest:media-type="application/vnd.sun.star.configuration-data"/>
        <manifest:file-entry manifest:full-path="Scheme.xcu" manifest:media-type="application/vnd.sun.star.configuration-data"/>
      </manifest:manifest>
      EOF
        chmod -R u+w "$pkg"
        rm -f "$oxt"
        (cd "$pkg" && zip -qr "$oxt" .)
      }

      install() {
        # A scheme picked in Tools > Options sits in the user layer and shadows Scheme.xcu.
        if [ -f "$registry" ]; then
          sed -i 's|\(oor:path="/org.openoffice.Office.UI/ColorScheme"><prop oor:name="CurrentColorScheme" oor:op="fuse"><value>\)[^<]*|\1Noctalia|' "$registry"
        fi
        # add --force alone can leave a stale cache entry behind.
        unopkg remove "$ext_id" >/dev/null 2>&1 || true
        unopkg add --force "$oxt"
      }

      running() { pgrep -x soffice.bin >/dev/null; }

      case "''${1:-apply}" in
        apply)
          build
          if running; then
            # unopkg corrupts the extension cache under a running LibreOffice:
            # install once it exits. A waiter already queued picks up this build too.
            systemd-run --user --quiet --collect --unit=noctalia-libreoffice-theme "$0" wait || true
          else
            install
          fi
          ;;
        wait)
          while running; do sleep 5; done
          install
          ;;
      esac
    '';
  };
in
{
  home.packages = [ libreoffice ];

  xdg.configFile."noctalia/libreoffice.toml".source = (pkgs.formats.toml { }).generate "noctalia-libreoffice.toml" {
    theme.templates.user.libreoffice = {
      input_path = "${upstream}/Theme_Colors.xcu";
      output_path = "${state}/Theme_Colors.xcu";
      post_hook = "${lib.getExe apply} apply";
    };
  };
}
