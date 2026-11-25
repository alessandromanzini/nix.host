# modules/power.nix

# Power management for every machine, plus the always-on switch for servers.

{ config, lib, ... }:
{
  options.host.power.alwaysOn =
    lib.mkEnableOption "never sleep: suspend and hibernate are switched off.";

  config = lib.mkMerge [
    {
      # Power profiles (balanced / power-saver / performance) on every machine.
      services.power-profiles-daemon.enable = lib.mkDefault true;
    }

    (lib.mkIf config.host.power.alwaysOn {
      systemd.targets = lib.genAttrs [ "sleep" "suspend" "hibernate" "hybrid-sleep" ]
        (_: { enable = false; });
    })
  ];
}