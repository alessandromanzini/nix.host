# profiles/workstation.nix

# A user controlled workstation, like a laptop.

{ config, lib, ... }:
{
  options.host.profiles.workstation.enable = lib.mkEnableOption "the workstation profile";

  config = lib.mkIf config.host.profiles.workstation.enable {
    host = lib.mapAttrsRecursive (_: lib.mkDefault) {
      desktop.enable = true;
      audio.enable = true;
    };
  };
}