# profiles/server.nix

# An always-on machine that hosts things for others.

{ config, lib, ... }:
{
  options.host.profiles.server.enable = lib.mkEnableOption "the server profile";

  config = lib.mkIf config.host.profiles.server.enable {
    host = lib.mapAttrsRecursive (_: lib.mkDefault) {
      ssh.enable = true;
      containers.enable = true;
      power.alwaysOn = true;
      desktop.conky.enable = true; # Shows only if the machine also has a desktop.
    };
  };
}