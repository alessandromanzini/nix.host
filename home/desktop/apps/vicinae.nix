# apps/vicinae.nix

# Spotlight-style launcher, running as a background service.

{ config, pkgs, ... }:
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;

    # Vicinae has no settings for these, so ./vicinae.patch changes its QML:
    # - Confirmation dialogs (reboot, log out, ...) focus the confirm button,
    #   so Enter goes ahead. The focused button is filled with its colour, the
    #   other outlined: red for destructive actions, muted for Cancel.
    # - The corners it hardcodes on list rows, action rows and dialog buttons
    #   follow the 6 px used everywhere else.
    # Patching means Vicinae builds locally instead of coming from the cache.
    package = pkgs.vicinae.overrideAttrs (old: {
      patches = (old.patches or []) ++ [ ./vicinae.patch ];
    });

    settings = {
      theme = {
        dark.name = "macos-dark";
        light.name = "macos-dark";
      };
      launcher_window.rounding = 6;
    };

    themes.macos-dark = {
      meta = {
        name = "macOS Dark";
        description = "Graphite surfaces with the macOS system blue";
        variant = "dark";
        inherits = "vicinae-dark";
      };
 
      colors = {
        core = {
          background = "#1e1e1e";
          secondary_background = "#252527";
          foreground = "#dfdfdf";
          accent = "#0a84ff";
          accent_foreground = "#ffffff";
          border = "#3a3a3c";
        };
 
        main_window = {
          border = "#3a3a3c";
          footer.background = "#232325";
        };
        settings_window.border = "#3a3a3c";
 
        accents = {
          blue = "#0a84ff";
          green = "#32d74b";
          magenta = "#bf5af2";
          orange = "#ff9f0a";
          red = "#ff453a";
          yellow = "#ffd60a";
          cyan = "#64d2ff";
          purple = "#bf5af2";
        };
 
        shortcut.border = "#48484a";
 
        text = {
          default = "#dfdfdf";
          muted = "#98989d";
          placeholder = "#6e6e73";
          danger = "#ff453a";
          success = "#32d74b";
          selection = {
            background = "#3f638b";
            foreground = "#ffffff";
          };
          links = {
            default = "#409cff";
            visited = "#da8fff";
          };
        };
 
        input = {
          border = "#3a3a3c";
          border_focus = "#0a84ff";
          border_error = "#ff453a";
        };
 
        button.primary = {
          background = "#2c2c2e";
          foreground = "#dfdfdf";
          hover.background = "#3a3a3c";
          focus.outline = "#0a84ff";
        };
 
        list.item = {
          hover = {
            foreground = "#ffffff";
            secondary_foreground = "#c7c7cc";
          };
          selection = {
            background = "#323235";
            foreground = "#ffffff";
            secondary_background = "#3a3a3d";
            secondary_foreground = "#c7c7cc";
          };
        };
 
        grid.item = {
          background = "#252527";
          hover.outline = "#48484a";
          selection.outline = "#0a84ff";
        };
 
        scrollbars.background = "#48484a";
 
        loading = {
          bar = "#0a84ff";
          spinner = "#98989d";
        };
      };
    };
  };

  # Apps started from the launcher inherit this service's environment. Give it
  # the same PATH the old system-level unit had, plus this user's own profile.
  systemd.user.services.vicinae.Service.Environment = [
    "PATH=/run/wrappers/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
  ];
}