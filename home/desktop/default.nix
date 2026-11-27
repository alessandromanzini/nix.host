# home/desktop/default.nix

# The user side of the desktop. It reads the system's switches through
# `osConfig` and desides the nix conf module accordingly.

{ lib, osConfig, ... }:
let
  desktop = osConfig.host.desktop;
in
{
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
    ]
    ++ lib.host.importFragments (_: desktop.enable && desktop.conky.enable) [ ./conky ];
}