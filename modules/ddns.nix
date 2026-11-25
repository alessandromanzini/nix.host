# modules/ddns.nix

# Dynamic DNS: keep a public name pointed at this machine's home IP.

{ config, lib, ... }:
let
  cfg = config.host.ddns;
in
{
  options.host.ddns = {
    enable = lib.mkEnableOption "updating `host.ddns.domain` to this machine's current IP";

    domain = lib.mkOption {
      type = with lib.types; nullOr str;
      default = null;
      example = "play.example.com";
      description = ''
        Public name of this machine. Set without `enable`, the record keeps
        its last IP and the Conky panel still checks it.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = cfg.domain != null;
      message = "`host.ddns.enable` needs a non-null `host.ddns.domain`.";
    }];

    # The Cloudflare updater arrives in the DDNS step of the plan.
  };
}