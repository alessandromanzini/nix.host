# pantheon/default.nix

{ pkgs, setup, ... }:
{
  imports = [ ./apps ./debloat ./keyboard-shortcuts.nix ];

  # Enable the Pantheon Desktop Environment with wayland.
  services.xserver.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.desktopManager.pantheon.enable = true;
  services.displayManager.defaultSession = "pantheon-wayland";

  services.displayManager.autoLogin = {
    enable = setup.desktop.skipLogin;
    user = setup.user;
  };
}