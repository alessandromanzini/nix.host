# apps/default.nix

# Apps every desktop gets.

{ lib, ... }:
{
  imports = lib.host.importFragments (config: config.host.desktop.enable) [
    ./firefox.nix
    ./ghostty.nix
    ./vicinae.nix
    ./vscode.nix
  ];
}