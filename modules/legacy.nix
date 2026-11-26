# modules/legacy.nix

# TEMPORARY. Translates the old `setup` attribute set into the new `host.*`
# options while the modules are converted one by one. It grows with every step;
# at the end its contents become the new `local/setup.nix` and this file goes.

{ lib, setup, ... }:
{
  host = {
    user = setup.user;
    power.alwaysOn = true;
    containers.enable = true;
    ssh.enable = true;
    ssh.authorizedKeys = [ "<public key>" ];
    ddns.domain = setup.ddnsDomain or null;
    desktop = {
      enable = setup.desktop.enabled;
      autoLogin = setup.desktop.skipLogin;
      conky.enable = setup.desktop.conky.enabled;
      conky.netInterface = setup.netInterface;
    };
    selfhost = lib.genAttrs setup.games (_: { enable = true; });
  };

  networking.hostName = setup.hostName;
  boot.loader = setup.bootLoader;
  system.stateVersion = setup.stateVersion;
}