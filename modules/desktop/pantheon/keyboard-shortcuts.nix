# pantheon/keyboard-shortcuts.nix

# Keyboard shortcuts for the Pantheon session, declared as dconf settings.
#
# To add a shortcut, edit the matching section below. Nothing else needs to change.
#
# NOTE: a shortcut changed by hand in Settings is stored in the user's own dconf
# database and overrides what is declared here. Hand it back to this file with
# `dconf reset <key path>`, then rebuild.

{ lib, ... }:
let
  inherit (lib.gvariant)
    mkTuple mkInt32 mkDictionaryEntry mkVariant mkEmptyArray type;

  # Application shortcut: run `action` of `desktop` when any of `keys` is pressed.
  appShortcut = desktop: action: keys: mkTuple [
    (mkInt32 0)
    desktop
    [ (mkDictionaryEntry "action" (mkVariant action)) ]
    keys
  ];

  # A window manager shortcut that is switched off completely. An empty list
  # needs an explicit type, otherwise Nix cannot tell what kind of array it is.
  unbound = mkEmptyArray type.string;
in
{
  programs.dconf.profiles.user.databases = [{
    settings = {

      # Application shortcuts
      #
      # Keep every entry in this one list: a dconf key holds a single value,
      # so a second definition elsewhere would not be merged.
      "io/elementary/settings-daemon/applications".application-shortcuts = [

        # `Alt+Space` / `Ctrl+Space`: toggle Vicinae launcher.
        (appShortcut "vicinae.desktop" "toggle" [ "<Alt>space" ])
        (appShortcut "vicinae.desktop" "toggle" [ "<Control>space" ])

        # Add new application shortcuts here.
      ];

      # Window manager shortcuts
      #
      # Each value is a list of key combinations, or `unbound` to free the key.
      "org/gnome/desktop/wm/keybindings" = {
        activate-window-menu = unbound; # Free `Alt+Space`.

        # Example of rebinding (not enabled):
        # close = [ "<Super>q" ];
      };

      # Bare Super key: by default it toggles the Applications menu.
      "io/elementary/desktop/wm/behavior" = {
        overlay-action = "false";
        panel-main-menu-action = "false";
      };

    };
  }];
}