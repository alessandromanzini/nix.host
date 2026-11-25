# apps/vicinae.nix

# Spotlight-style application launcher.

{ config, pkgs, ... }:
{ 
  environment.systemPackages = [ pkgs.vicinae ];

  # Set a background daemon the launcher can start from.
  systemd.user.services.vicinae-daemon = {
    description = "vicinae-daemon";
    path = [ config.system.path ];
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.vicinae}/bin/vicinae server";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}