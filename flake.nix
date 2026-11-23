# flake.nix

{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { nixpkgs, ... }:
    let
      lib   = nixpkgs.lib;
      setup = import ./local/setup.nix;

      # Create a sys arch attribute list which will resolve every app config.
      forAllSystems = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
    in {
        nixosConfigurations.server = lib.nixosSystem {
        specialArgs = { inherit setup; };
        modules = [
          ./configuration.nix
          ./local/hardware.nix
          ./modules
        ];
      };

      apps = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          # .#rebuild
          #
          # Rebuilds the `.#server` flake config, making sure the environment is ad hoc
          # before the main config executes. This is mainly important on first boot and
          # after `.#reset`.
          #
          rebuild = {
            type = "app";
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

              # 4. Execute `.#server`.
              exec sudo nixos-rebuild "$action" --flake .#server "$@"
            ''}";
          };

          # .#reset
          #
          # Resets local settings in order to force a re-fetch. Can be isolated to 
          # specific files by passing relative paths as arguments.
          #
          reset = {
            type = "app";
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