# home/desktop/vicinae.nix

# Spotlight-style launcher, running as a background service.

{ config, ... }:
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;
  };

  # Apps started from the launcher inherit this service's environment. Give it
  # the same PATH the old system-level unit had, plus this user's own profile.
  systemd.user.services.vicinae.Service.Environment = [
    "PATH=/run/wrappers/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
  ];
}