# local/setup.nix

# What this machine is. The committed copy is a template: each clone edits it in
# place, and `skip-worktree` keeps those edits out of git. Restore the template
# with `nix run .#reset -- local/setup.nix`.
#
# This file is a NixOS module: set `host.*` options (this repo's own) and any
# NixOS option. Browse the `host.*` ones with:
# 1. nix repl
# 2. :lf .
# 3. nixosConfigurations.local.options.host

{
  host = {
    # user = "your-username";             # Required: evaluation stops until it's set.

    # Profiles only set defaults; anything set below overrides them. Combine freely.
    # profiles.server.enable = true;       # SSH, containers, never sleeps, Conky panel.
    # profiles.workstation.enable = true;  # Desktop, sound.

    # desktop = {
    #   enable = true;                     # Also on a server that keeps a screen.
    #   autoLogin = true;
    #   conky.netInterface = "wlp4s0";     # Needed when Conky shows. See `ip -br link`.
    # };

    # ssh.authorizedKeys = [ "ssh-ed25519 AAAA... you@laptop" ];
    # ddns.domain = "play.example.com";
    # ddns.enable = true;                  # Keep the record on this machine's IP.
    # selfhost.satisfactory.enable = true;
  };

  # networking.hostName = "gamebox";

  # Boot loader. BIOS:
  # boot.loader.grub = { enable = true; device = "/dev/sda"; useOSProber = true; };
  # UEFI:
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # The NixOS release this machine was first installed with. Set it once, never
  # change it afterwards (see `man configuration.nix`).
  # system.stateVersion = "26.05";
}