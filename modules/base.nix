# modules/base.nix

# What every machine gets, whatever its role: Nix itself, the one human user,
# networking, shell tools, and regional defaults.

{ config, lib, pkgs, ... }:
{
  options.host.user = lib.mkOption {
    type = lib.types.passwdEntry lib.types.str;
    example = "alessandromanzini";
    description = "Login name of the machine's single human user.";
  };

  config = {
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nixpkgs.config.allowUnfree = true;

    users.users.${config.host.user} = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" ];
    };

    networking.networkmanager.enable = true;

    environment.systemPackages = with pkgs; [ helix git ];
    environment.variables.EDITOR = "hx";

    # Per-directory environments: entering ~/nix.host loads its devShell.
    programs.direnv.enable = true;

    # Regional defaults: English UI, European formats.
    # en_IE.UTF-8 (Ireland) gives day/month/year dates, a 24-hour clock, €, 
    # A4, metric and Monday as first weekday, with a "." decimal point.
    time.timeZone = lib.mkDefault "Europe/Rome";
    i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
    i18n.extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS" "LC_IDENTIFICATION" "LC_MEASUREMENT" "LC_MONETARY" "LC_NAME"
      "LC_NUMERIC" "LC_PAPER" "LC_TELEPHONE" "LC_TIME"
    ] (_: lib.mkDefault "en_IE.UTF-8");

    services.xserver.xkb.layout = lib.mkDefault "us";
    console.useXkbConfig = true; # The text console follows the same layout. `xkb-console-keymap`
  };
}