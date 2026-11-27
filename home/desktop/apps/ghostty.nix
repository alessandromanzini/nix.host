# home/desktop/ghostty.nix

# The terminal: macOS's dark palette (Apple's system colours, with their
# increased-contrast variants as the bright row), JetBrains Mono, a block cursor
# and tighter window corners.

{ config, pkgs, ... }:
{
  programs.ghostty = {
    enable = true;
    # Home Manager would also start a background Ghostty at login, which makes
    # new windows open instantly. Off to keep today's behaviour; flip it on if
    # you want the faster start.
    systemd.enable = false;

    settings = {
      theme = "macos-dark";
      window-theme = "dark"; # The window frame stays dark whatever the system style.

      font-family = "JetBrains Mono";
      font-size = 11;
      adjust-cell-height = "10%"; # A little more air between lines.

      window-padding-x = 14;
      window-padding-y = 4;
      window-padding-balance = true; # Spread leftover pixels evenly, not all at the bottom.

      cursor-style = "block";
      cursor-style-blink = false;
      shell-integration-features = "no-cursor"; # Keep the block; the shell would switch it to a bar.
      mouse-hide-while-typing = true;
      confirm-close-surface = false; # No "are you sure" when closing a shell.

      keybind = [
        "performable:ctrl+c=copy_to_clipboard"
        "ctrl+v=paste_from_clipboard"
        "ctrl+shift+v=text:\\x16" # Literal next, what Ctrl+V used to do.
      ];

      gtk-custom-css = "${config.xdg.configHome}/ghostty/corners.css";
    };

    themes.macos-dark = {
      background = "1e1e1e"; # macOS dark window background.
      foreground = "dfdfdf"; # Label colour: white at about 85%.
      cursor-color = "dfdfdf";
      cursor-text = "1e1e1e"; # The character under the block stays readable.
      selection-background = "3f638b"; # macOS selected-text background.
      selection-foreground = "ffffff";
      palette = [
        "0=#3a3a3c" # Gray 4
        "1=#ff453a" # Red
        "2=#32d74b" # Green
        "3=#ffd60a" # Yellow
        "4=#0a84ff" # Blue
        "5=#bf5af2" # Purple
        "6=#64d2ff" # Cyan
        "7=#d1d1d6" # Light gray
        "8=#636366" # Gray 2
        "9=#ff6961" # Red, increased contrast
        "10=#31de4b" # Green, increased contrast
        "11=#ffd426" # Yellow, increased contrast
        "12=#409cff" # Blue, increased contrast
        "13=#da8fff" # Purple, increased contrast
        "14=#70d7ff" # Cyan, increased contrast
        "15=#f2f2f7" # Near white
      ];
    };
  };

  # Sharper window corners than libadwaita's default (about 12 px).
  xdg.configFile."ghostty/corners.css".text = ''
    window, window.csd, window.background { border-radius: 6px; }
  '';

  dconf.settings."org/gnome/desktop/default-applications/terminal" = {
    exec = "ghostty";
    exec-arg = "-e";
  };

  # The package's launcher entry with the `utilities-terminal` icon. A file of
  # the same name in ~/.local/share/applications wins over the package's own.
  xdg.dataFile."applications/com.mitchellh.ghostty.desktop".source =
    pkgs.runCommand "ghostty.desktop" { } ''
      sed 's|^Icon=.*|Icon=utilities-terminal|' \
        ${config.programs.ghostty.package}/share/applications/com.mitchellh.ghostty.desktop > $out
    '';
}