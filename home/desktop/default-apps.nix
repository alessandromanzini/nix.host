# home/desktop/default-apps.nix

# Which app opens what. Home Manager owns `~/.config/mimeapps.list`. 
# Don't use System Settings, since HM overwrites these on switch.

let
  browser = "firefox.desktop";
  textEditor = "code.desktop";
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = browser;
      "x-scheme-handler/http" = browser;
      "x-scheme-handler/https" = browser;
      "x-scheme-handler/about" = browser;
      "x-scheme-handler/unknown" = browser;
      "application/pdf" = browser;
      "text/plain" = textEditor;
      "application/x-trash" = textEditor;
    };
  };

  # Overwrite files apps rewrote, instead of stopping the switch.
  xdg.configFile."mimeapps.list".force = true;
}