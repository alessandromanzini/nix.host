# modules/default.nix

{ lib, setup, ... }:
{
  imports = [ 
    ./desktop
    ./games
    ./audio.nix
    ./base.nix
    ./containers.nix
    ./ddns.nix
    ./legacy.nix
    ./power.nix
    ./ssh.nix 
  ];
  games = lib.genAttrs setup.games (_: { enable = true; });
}