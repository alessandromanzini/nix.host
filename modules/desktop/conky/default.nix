# conky/default.nix

# Conky system overlay in the top-left corner.
#
# `.conf`, `conky-panel.lua` and `conky-containers.sh` are templates: @name@
# placeholders are filled in below from the options of this module.
# `conky-probes.nix` adds the background services that feed the SSH and DDNS rows.

{ config, lib, pkgs, ... }:
let
  cfg = config.host.desktop.conky;
  inherit (cfg) accent;

  docker = "${pkgs.docker}/bin/docker";
  conkyEntry = "conky-server.conf";

  containersScript = pkgs.replaceVars ./conky-containers.sh {
    inherit docker;
    font = cfg.font.regular;
  };

  conkyLua = pkgs.replaceVars ./conky-panel.lua { inherit accent; };
  conkyConf = pkgs.replaceVars ./${conkyEntry} {
    inherit accent;
    font = cfg.font.regular;
    monoFont = cfg.font.mono;
    ddnsHost = toString config.host.ddns.domain; # "" when there is no domain
    luaScript = conkyLua;
    containersScript = "${containersScript}";
    cpuTempScript = "${./conky-cputemp.sh}";
    inherit (cfg) netInterface;
    gapX = toString cfg.gap.x;
    gapY = toString cfg.gap.y;
  };
in
{
  imports = [ ./conky-probes.nix ];

  options.host.desktop.conky = {
    enable = lib.mkEnableOption "the Conky system panel (shown only with `host.desktop`)";

    netInterface = lib.mkOption {
      type = lib.types.str;
      example = "wlp4s0";
      description = "Interface shown in the NETWORK section. List them with `ip -br link`.";
    };

    gap = {
      x = lib.mkOption {
        type = lib.types.int;
        default = 48;
        description = "Distance in pixels from the left edge of the screen.";
      };
      y = lib.mkOption {
        type = lib.types.int;
        default = 48;
        description = "Distance in pixels from the top edge, top panel included.";
      };
    };

    accent = lib.mkOption {
      type = lib.types.strMatching "[0-9a-fA-F]{6}";
      default = "8ab4f8";
      description = "Accent color as RRGGBB hex, without `#`.";
    };

    font = {
      regular = lib.mkOption {
        type = lib.types.str;
        default = "sans";
        description = "Font for labels.";
      };
      mono = lib.mkOption {
        type = lib.types.str;
        default = "JetBrains Mono";
        description = "Fixed-width font for values.";
      };
    };
  };

  config = lib.mkIf (config.host.desktop.enable && cfg.enable) {
    environment.systemPackages = [ pkgs.conky ];
    fonts.packages = [ pkgs.jetbrains-mono ];

    environment.etc."conky/${conkyEntry}".source = conkyConf;

    # Start with the desktop session; XDG autostart inherits its display and PATH.
    environment.etc."xdg/autostart/conky.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Conky
      Exec=${pkgs.bash}/bin/bash -c 'for i in $(seq 60); do ${pkgs.xset}/bin/xset q >/dev/null 2>&1 && break; sleep 0.5; done; exec ${pkgs.conky}/bin/conky -c /etc/conky/${conkyEntry}'
    '';
  };
}