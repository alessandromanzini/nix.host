# conky/default.nix

# The Conky panel itself: its config, built from the system's
# `host.desktop.conky` options, its autostart entry, and the watcher that hands
# it the desktop's accent colour. The probes feeding its SSH and DDNS rows run
# system-wide (modules/desktop/conky).
#
# `.conf` and `conky-containers.sh` are templates: @name@ placeholders are
# filled in below.

{ config, osConfig, pkgs, ... }:
let
  cfg = osConfig.host.desktop.conky;

  # The system's default fonts, as fontconfig picks them: the first entry of
  # each list (Inter and JetBrains Mono today).
  inherit (osConfig.fonts.fontconfig) defaultFonts;
  font = builtins.head defaultFonts.sansSerif;
  monoFont = builtins.head defaultFonts.monospace;

  scale = toString cfg.scale;

  containersScript = pkgs.replaceVars ./conky-containers.sh {
    docker = "${pkgs.docker}/bin/docker";
  };

  panelScript = pkgs.replaceVars ./conky-panel.lua { inherit scale; };

  # Conky 1.26.1+ sizes its window the way it draws the text. Older releases
  # (1.22.3 in NixOS 26.05) under-measure lines that switch fonts or put a
  # voffset before a graph, so the panel's last lines ran into the bottom
  # margin. 
  # TODO: drop this once nixpkgs ships 1.26.1 or later.
  conky = pkgs.conky.overrideAttrs (old: {
    version = "1.26.3";
    src = pkgs.fetchFromGitHub {
      owner = "brndnmtthws";
      repo = "conky";
      tag = "v1.26.3";
      hash = "sha256-21HqfgGMQv+HgZ+f4ebRiqaaYKTzR+JivZw7zozlkns=";
    };
    buildInputs = old.buildInputs ++ [ pkgs.libxi ]; # Newer releases always build XInput2 support.
  });

  conkyConf = pkgs.replaceVars ./conky-server.conf {
    inherit font monoFont scale;
    ddnsHost = toString osConfig.host.ddns.domain; # "" when there is no domain
    luaScript = "${panelScript}";
    containersScript = "${containersScript}";
    cpuTempScript = "${./conky-cputemp.sh}";
    inherit (cfg) netInterface;
    gapX = toString cfg.gap.x;
    gapY = toString cfg.gap.y;
  };

  # Writes the desktop's accent colour to $XDG_RUNTIME_DIR/conky-panel/accent
  # as RRGGBB, once at start and again whenever it changes, and makes Conky
  # reload so the panel picks it up. The accent comes from the XDG desktop
  # portal, so any desktop that has one works.
  gdbus = "${pkgs.glib}/bin/gdbus";
  accentWatcher = pkgs.writeShellScript "conky-accent" ''
    set -u
    out="$XDG_RUNTIME_DIR/conky-panel"
    mkdir -p "$out"

    write_accent() {
      ${gdbus} call --session --dest org.freedesktop.portal.Desktop \
        --object-path /org/freedesktop/portal/desktop \
        --method org.freedesktop.portal.Settings.ReadOne \
        org.freedesktop.appearance accent-color \
      | grep -oE '[0-9]+\.?[0-9]*' | head -3 \
      | awk '{ printf "%02x", $1 * 255 + 0.5 } END { print "" }' > "$out/accent.tmp" \
      && mv "$out/accent.tmp" "$out/accent" \
      && { ${pkgs.procps}/bin/pkill -USR1 -x conky || true; } # Reload with the new colour.
    }

    write_accent
    ${gdbus} monitor --session --dest org.freedesktop.portal.Desktop \
      --object-path /org/freedesktop/portal/desktop \
    | while read -r line; do
        case "$line" in *accent-color*) write_accent ;; esac
      done
  '';

  confPath = "${config.xdg.configHome}/conky/conky.conf";
in
{
  home.packages = [ conky ];

  xdg.configFile."conky/conky.conf".source = conkyConf;

  # Start with the desktop session, once XWayland answers.
  xdg.configFile."autostart/conky.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Conky
    Exec=${pkgs.bash}/bin/bash -c 'for i in $(seq 60); do ${pkgs.xset}/bin/xset q >/dev/null 2>&1 && break; sleep 0.5; done; exec ${conky}/bin/conky -c ${confPath}'
  '';

  systemd.user.services.conky-accent = {
    Unit = {
      Description = "Desktop accent colour for the Conky panel";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${accentWatcher}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}