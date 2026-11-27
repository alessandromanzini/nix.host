# home/desktop/default.nix

# The user side of the desktop. It reads the system's switches through
# `osConfig` and desides the nix conf module accordingly.

{ lib, osConfig, ... }:
let
  desktop = osConfig.host.desktop;
in
{
  # Each switch writes `.conf` settings to the user's dconf database, so a change 
  # made through GUI Settings to one of the HM keys lasts only until the next switch, 
  # and a key deleted from HM goes back to its default.
  imports =
    lib.host.importFragments (_: desktop.enable) [
      ./apps/firefox.nix 
      ./apps/ghostty.nix 
      ./apps/vicinae.nix 
      ./apps/vscode.nix
      ./default-apps.nix
    ]
    ++ lib.host.importFragments (_: desktop.pantheon.active) [
      ./pantheon/dconf.nix
    ];
}