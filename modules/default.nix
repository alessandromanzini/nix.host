# modules/default.nix

{ lib, setup, ... }:
{
  imports = [ ./desktop ./games ./ssh.nix ./ddns.nix ];
  games = lib.genAttrs setup.games (_: { enable = true; });
}
