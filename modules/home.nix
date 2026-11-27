# modules/home.nix

# Home Manager as part of the system: one rebuild updates both. The user's own
# settings live in `/home`; this module only wires them in.

{ config, inputs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true; # Without it, HM evaluates a nixpkgs of its own.
    useUserPackages = true; # Packages land in `/etc/profiles/per-user`, not `~/.nix-profile`.
    backupFileExtension = "bak"; # Move a clashing file aside instead of failing.
    extraSpecialArgs = { inherit inputs; }; # Same as NixOS modules get.

    users.${config.host.user} = {
      imports = [ ../home ];

      # The release this user's settings were first written against. Like the
      # system's own, it never changes, so it simply follows `system.stateVersion`
      # from `local/setup.nix`.
      home.stateVersion = config.system.stateVersion;
    };
  };
}