# pantheon/default.nix

# Pantheon on Wayland. `pantheon.active` option for other modules
# to uniform the check.

{ config, lib, ... }:
let
  cfg = config.host.desktop;
in
{
  imports = lib.host.importFragments (config: config.host.desktop.pantheon.active) [
    ./debloat/elementary.nix
    ./indicators/wingpanel.nix
  ];

  options.host.desktop.pantheon.active = lib.mkOption {
    type = lib.types.bool;
    readOnly = true;
    internal = true;
    default = cfg.enable && cfg.environment == "pantheon";
    description = "Whether Pantheon is the running desktop. Computed, not set.";
  };

  config = lib.mkIf cfg.pantheon.active {
    # Enable the Pantheon Desktop Environment with wayland.
    services.xserver.enable = true;
    services.xserver.displayManager.lightdm.enable = true;
    services.desktopManager.pantheon.enable = true;
    services.displayManager.defaultSession = "pantheon-wayland";

    services.displayManager.autoLogin = {
      enable = cfg.autoLogin;
      user = config.host.user;
    };
  };
}