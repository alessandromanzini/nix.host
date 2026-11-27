# home/desktop/pantheon/dconf.nix

# Pantheon settings this user wants on every machine. To find a key, run 
# `dconf watch /` and change the setting in Settings.
# Each switch writes dconf settings to the user's dconf database, so a change 
# made through GUI Settings to one of the HM keys lasts only until the next 
# switch, and a key deleted from HM goes back to its default.

{ lib, ... }:
let
  inherit (lib.hm.gvariant)
    mkTuple mkInt32 mkDictionaryEntry mkVariant mkEmptyArray type;

  # Application shortcut: run `action` of `desktop` when any of `keys` is pressed.
  appShortcut = desktop: action: keys: mkTuple [
    (mkInt32 0)
    desktop
    [ (mkDictionaryEntry [ "action" (mkVariant action) ]) ]
    keys
  ];

  # A window manager shortcut that is switched off completely. An empty list
  # needs an explicit type, otherwise Nix cannot tell what kind of array it is.
  unbound = mkEmptyArray type.string;
in
{
  dconf.settings = {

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

    # Bare Super key: by default it toggles the Applications menu. Off.
    "io/elementary/desktop/wm/behavior" = {
      overlay-action = "false";
      panel-main-menu-action = "false";
    };
    "io/elementary/desktop/wm/keybindings".panel-main-menu = [ "" ];

    # Always show hidden files.
    "io/elementary/files/preferences" = {
      show-hiddenfiles = true;
      default-viewmode = "icon";
    };

    "org/gnome/desktop/peripherals/mouse" = {
      natural-scroll = false;
      speed = -0.75;
    };

  };
}