# desktop/default.nix

# The desktop switch, and the apps every desktop gets. Each environment folder
# decides from these options whether it is the one running.

{ lib, ... }:
{
  imports = [ ./apps ./conky ./pantheon ];

  # Each import below `desktop/` gates its own files from these options.
  options.host.desktop = {
    enable = lib.mkEnableOption "the graphical desktop";
    autoLogin = lib.mkEnableOption "logging `host.user` in at boot without a password";

    environment = lib.mkOption {
      type = lib.types.enum [ "pantheon" ];
      default = "pantheon";
      description = "Desktop environment to run when `host.desktop.enable` is on.";
    };
  };
}