# configuration.nix

# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, setup, ... }:
{
  boot.loader = setup.bootLoader;
 
  # Docker is in the plan because the game servers ship as ready-made images, 
  # so you don't install and maintain them by hand.
  virtualisation.docker.enable = true;
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
 
  networking.hostName = setup.hostName; 
  users.users.${setup.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ]; # sudo-free usage
    openssh.authorizedKeys.keys = [ "<public key>" ];
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    helix nixd nixfmt statix deadnix
    vscode
    git
  ];

  # Set Helix as the default terminal editor.
  environment.variables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };

  # Disable automatic suspension to keep the server always active.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  time.timeZone = setup.regionalSettings.timeZone;
  i18n.defaultLocale = setup.regionalSettings.defaultLocale;
  i18n.extraLocaleSettings = setup.regionalSettings.extraLocaleSettings;

  services.xserver.xkb = setup.keymap;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  
  # Enable networking
  # networking.networkmanager.enable = true;

  # nix.gc.automatic = true; configure GC

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  system.stateVersion = setup.stateVersion;
}