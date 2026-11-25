# modules/containers.nix

# Container runtime. The game servers ship as ready-made images, so you don't
# install and maintain them by hand.

{ config, lib, ... }:
{
  options.host.containers.enable = lib.mkEnableOption "the Docker container runtime";

  config = lib.mkIf config.host.containers.enable {
    virtualisation.docker.enable = true;

    # `oci-containers` (used by the game modules) defaults to Podman since
    # NixOS 22.05. Pin it to the Docker daemon above, so `docker ps` and the
    # Conky panel see the game containers.
    virtualisation.oci-containers.backend = "docker";

    # Sudo-free `docker`. The group is root-equivalent: fine on a single-user box.
    users.users.${config.host.user}.extraGroups = [ "docker" ];
  };
}