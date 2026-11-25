# apps/ghostty.nix

# Fast, GPU-accelerated terminal emulator.

{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.ghostty ];

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/desktop/default-applications/terminal" = {
          exec = "ghostty";
          exec-arg = "-e";
        };
      };
    }
  ];

  # Change Ghostty icon to `utilities-terminal`.
  systemd.user.tmpfiles.rules =
    let
      ghosttyDesktop = pkgs.runCommand "ghostty.desktop" { } ''
        sed 's|^Icon=.*|Icon=utilities-terminal|' \
          ${pkgs.ghostty}/share/applications/com.mitchellh.ghostty.desktop > $out
      '';
    in [
      "L+ %h/.local/share/applications/com.mitchellh.ghostty.desktop - - - - ${ghosttyDesktop}"
    ];
}