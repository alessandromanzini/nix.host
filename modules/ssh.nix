# modules/ssh.nix

# Remote login, keys only.

{ config, lib, ... }:
let
  cfg = config.host.ssh;
in
{
  options.host.ssh = {
    enable = lib.mkEnableOption "remote login over SSH, keys only";

    authorizedKeys = lib.mkOption {
      type = with lib.types; listOf singleLineStr;
      default = [ ];
      example = [ "ssh-ed25519 AAAAC3Nza... user@macbook" ];
      description = "Public keys allowed to log in as `host.user`.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    users.users.${config.host.user}.openssh.authorizedKeys.keys = cfg.authorizedKeys;

    warnings = lib.optional (cfg.authorizedKeys == [ ]) ''
      `host.ssh` is enabled but `host.ssh.authorizedKeys` is empty: 
      with passwords off, nobody can log in over SSH.'';
  };
}