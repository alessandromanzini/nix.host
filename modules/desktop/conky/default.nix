# conky/default.nix

# Conky system overlay in the top-left corner: its options, and the system half.
#
# The panel itself (config, scripts, autostart, accent watcher) is the user's,
# in home/desktop/conky. `conky-probes.nix` adds the system services that feed
# its SSH and DDNS rows.

{ lib, ... }:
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

    scale = lib.mkOption {
      type = lib.types.numbers.positive;
      default = 1.0;
      example = 1.25;
      description = "Size of the whole panel: fonts, spacing, graphs and border.";
    };
  };
}