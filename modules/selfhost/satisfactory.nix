# modules/selfhost/satisfactory.nix

{ config, lib, ... }:
let
  cfg = config.host.selfhost.satisfactory;
in
{
  options.host.selfhost.satisfactory.enable = lib.mkEnableOption "the Satisfactory dedicated server";

  config = lib.mkIf cfg.enable {
    # A game server runs as a container, so it brings the runtime along.
    host.containers.enable = true;

    virtualisation.oci-containers.containers.satisfactory = {
      image = "wolveix/satisfactory-server:<version>";
      ports = [ "7777:7777/udp" "7777:7777/tcp" "8888:8888/tcp" ];
      environment = { MAXPLAYERS = "4"; PUID = "1000"; PGID = "1000"; };
      volumes = [ "/srv/satisfactory:/config" ];
    };

    networking.firewall = {
      allowedTCPPorts = [ 7777 8888 ];
      allowedUDPPorts = [ 7777 ];
    };

    systemd.tmpfiles.rules = [ "d /srv/satisfactory 0755 1000 1000 -" ];
  };
}