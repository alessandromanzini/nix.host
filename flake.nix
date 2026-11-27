# flake.nix

{
  description = "nix.host: one repo for every machine you run.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs"; # `follows` makes it use the same nixpkgs.
    };
  };
  
  outputs = inputs@{ nixpkgs, ... }:
    let
      # nixpkgs' lib plus this repo's helpers under `lib.host`. Every module
      # receives this as its `lib` argument.
      lib = nixpkgs.lib.extend (final: _: { host = import ./lib { lib = final; }; });

      # Build one attribute per supported architecture, handing each its `pkgs`.
      forAllSystems = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
    in {
      # The system of whichever machine this clone lives on. What that machine
      # is (user, profiles, boot loader) comes from `local/setup.nix`.
      nixosConfigurations.local = lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./local/hardware.nix ./local/setup.nix ./modules ./profiles ];
      };

      # `nix fmt`: format every .nix file in the repo.
      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      # Tools for editing this repo. direnv loads them on `cd` (see `.envrc`),
      # so Helix finds nixd without a system-wide install.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [ nixd nixfmt statix deadnix ];
        };
      });

      apps = forAllSystems (pkgs: {
        # .#rebuild
        #
        # Rebuilds `.#local`, making sure the environment is ad hoc before the
        # main config executes. This is mainly important on first boot and after
        # `.#reset`.
        #
        rebuild = {
          type = "app";
          meta.description = "Prepare `local/` and run nixos-rebuild on `.#local`.";
          program = "${pkgs.writeShellScript "rebuild" ''
            set -euo pipefail
            export PATH=${lib.makeBinPath [ pkgs.git pkgs.gnugrep ]}:$PATH

            # 1. Exclude local settings from git tracking.
            git update-index --skip-worktree local/setup.nix local/hardware.nix

            # 2. Copy auto-generated `hardware_configuration.nix` to keep the flake pure.
            if grep -q PLACEHOLDER local/hardware.nix; then
              nixos-generate-config --show-hardware-config > local/hardware.nix
            fi

            # 3. Capture potential arguments.
            action="''${1:-switch}"
            if [ "$#" -gt 0 ]; then shift; fi

            # 4. Evaluate and build as you; only activation runs through sudo.
            #    Nix keys its evaluation cache on the commit, and `skip-worktree`
            #    hides edits to `local/` from git, so a cached result could be
            #    an old `setup.nix`. Always evaluate fresh.
            exec nixos-rebuild "$action" --sudo --flake .#local \
              --option eval-cache false "$@"
          ''}";
        };

        # .#reset
        #
        # Resets local settings in order to force a re-fetch. Can be isolated to
        # specific files by passing relative paths as arguments.
        #
        reset = {
          type = "app";
          meta.description = "Restore `local/` files to their committed templates.";
          program = "${pkgs.writeShellScript "reset" ''
            set -euo pipefail
            export PATH=${lib.makeBinPath [ pkgs.git ]}:$PATH

            # 1. Decode arguments.
            if [ "$#" -eq 0 ]; then
              set -- local/setup.nix local/hardware.nix
            fi

            # 2. Re-enable git tracking on `local/`, restore, and disable once again.
            git update-index --no-skip-worktree "$@"
            git checkout -- "$@"
            git update-index --skip-worktree "$@"
          ''}";
        };
      });
    };
}
