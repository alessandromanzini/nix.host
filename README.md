# nix.host

Declarative NixOS for every machine I run: the home game server (Satisfactory now, Factorio and others later) and
the next personal computer. One flake, one set of modules, and two small machine-local files, so the same repo
works on any PC.

## How it works

- **`modules/`** holds one module per feature (base, audio, power, containers, SSH, dynamic DNS, desktop, each game).
  Every module is imported on every machine and declares its own `host.*` options; it adds nothing unless those
  options turn it on.
- **`profiles/`** holds `server` and `workstation`. A profile only switches features on with `mkDefault`, so
  a machine can combine both, and can still turn any single feature back off.
- **`local/`** holds the two files that differ per machine. They are committed once as templates and then marked
  `skip-worktree`, so real content never reaches the git history.
  - `local/setup.nix`: a NixOS module saying what this machine is (user, profiles, overrides, boot loader).
  - `local/hardware.nix`: the generated hardware config.
- **`flake.nix`** exposes one system, `local` (the machine this clone is on), a devShell, a formatter, and two helper
  apps: `rebuild` and `reset`.

## Layout

```
nix.host/
├── README.md
├── flake.nix
├── flake.lock
├── .envrc                      # direnv: loads the devShell on `cd`
├── lib/                        # this repo's helpers, as `lib.host.*`
├── profiles/                   # server.nix, workstation.nix: bundles of feature defaults
├── local/                      # machine-local, skip-worktree'd
│   ├── setup.nix
│   └── hardware.nix
└── modules/
    ├── default.nix             # imports everything below
    ├── base.nix                # nix, user, networking, editor, regional defaults
    ├── audio.nix               # host.audio
    ├── power.nix               # host.power
    ├── containers.nix          # host.containers
    ├── ssh.nix                 # host.ssh
    ├── ddns.nix                # host.ddns
    ├── desktop/                # host.desktop: apps/, pantheon/, conky/
    └── selfhost/               # host.selfhost.<name>: game servers and anything else it hosts
```

## Profiles

| Feature | `server` | `workstation` |
| --- | --- | --- |
| `ssh.enable` | on | |
| `containers.enable` | on | |
| `power.alwaysOn` | on | |
| `desktop.conky.enable` | on (shows only with a desktop) | |
| `desktop.enable` | | on |
| `audio.enable` | | on |

Each feature gets its default from one profile only, so enabling both never conflicts. To see every option with its
description: `nix repl`, then `:lf .`, then `nixosConfigurations.local.options.host`.

## Commands

Run everything from the repo root (the git commands and `.#` are relative).

| Command | What it does |
| --- | --- |
| `nix run .#rebuild` | Set the git flags, generate the hardware config if missing, then `nixos-rebuild switch`. |
| `nix run .#rebuild -- test` | Same, but activate without making it the boot default. Use this first on a new machine. |
| `nix run .#rebuild -- build` | Only build, into `./result`. Compare with `nix store diff-closures /run/current-system ./result`. |
| `nix run .#reset` | Restore both `local/` files to their committed templates. |
| `nix run .#reset -- local/hardware.nix` | Restore only one file (for example after a hardware change). |
| `nix fmt` | Format every `.nix` file. |
| `nix develop` | Shell with nixd, nixfmt, statix, deadnix (direnv does this automatically). |

The part after `#` selects an output of the flake. It is not a flake name or a tag.

## Fresh machine

1. Install NixOS. Create your user during install.
2. Get git for the first run: `nix-shell -p git`.
3. Clone this repo to `~/nix.host`.
4. Edit `local/setup.nix` (see below). Evaluation stops with "`host.user` ... has no value" until you do.
5. Run `nix run --extra-experimental-features 'nix-command flakes' .#rebuild -- test`.
   This generates `local/hardware.nix` for the real hardware and activates the system without changing the boot
   default.
6. If it works, run `nix run .#rebuild` to switch for good, then reboot once to confirm.
7. In the repo, run `direnv allow` once.

## `local/setup.nix`

A NixOS module. Set `host.*` options and any NixOS option this machine needs.

```nix
{
  host = {
    user = "your-username";
    profiles.server.enable = true;

    desktop = {
      enable = true;                    # a server can keep a screen
      autoLogin = true;
      conky.netInterface = "wlp4s0";    # see `ip -br link`
    };

    ssh.authorizedKeys = [ "ssh-ed25519 AAAA... you@laptop" ];
    ddns.domain = "play.example.com";   # optional, see "Dynamic DNS"
    ddns.enable = true;                 # keep the record on this machine's IP
    selfhost.satisfactory.enable = true;
  };

  networking.hostName = "gamebox";
  boot.loader.grub = { enable = true; device = "/dev/sda"; useOSProber = true; };
  # UEFI: boot.loader.systemd-boot.enable = true; boot.loader.efi.canTouchEfiVariables = true;
  system.stateVersion = "26.05";        # never change after the first install
}
```

A typo in an option name fails at evaluation with "option does not exist", before anything is deployed.

## Modules and fragments

- **A module is a feature.** It declares `host.*` options and gates its config on its own switch with `lib.mkIf`.
- **A fragment is part of a feature.** It holds plain config with no options, imports or checks. The feature's parent
  imports its fragments through `lib.host.importFragments`, which applies them only while one condition holds:
  `imports = lib.host.importFragments (config: config.host.desktop.enable) [ ./firefox.nix ./vscode.nix ];`

Every file checks at most one thing, however deep the folders go.

## Self-hosted services

Each game is its own module with an `enable` option, so a disabled game deploys nothing (no container, no unit,
no open ports). Enabling a game also enables the container runtime.

- **Swap what runs:** set `host.selfhost.<name>.enable` in `local/setup.nix`, then `nix run .#rebuild`. Git stays quiet.
- **Add something to host:** create `modules/selfhost/<name>.nix` with an `options.host.selfhost.<name>.enable` and its config
  (container, ports, firewall rules, data directory) under `lib.mkIf`, add it to `modules/selfhost/default.nix`, then
  enable it. Commit the new module.
- **Ports to forward on the router:** Satisfactory 7777 (TCP + UDP) and 8888 (TCP); Factorio 34197 (UDP).
  Do not forward SSH.
- **Data** lives in `/srv/<game>/`, outside the repo, and needs its own backup.
- Containers run on Docker (`oci-containers` is pinned to it in `containers.nix`). Docker-published ports bypass the
  host firewall, so the firewall lines are mostly documentation.
- Pin container images to a version tag, not `latest`.

## Desktop

`host.desktop.enable` turns on the desktop: Pantheon on Wayland (`host.desktop.environment`), trimmed of unused
apps, with Vicinae as the launcher. Apps every desktop gets live in `modules/desktop/apps/`; Pantheon's own pieces
apply only while the computed `host.desktop.pantheon.active` is true. The workstation profile turns the desktop on; a server can
turn it on too. Edit the exclude lists in
`modules/desktop/pantheon/debloat/elementary.nix` to add or remove apps. The Conky panel
(`host.desktop.conky`) shows only on a machine with a desktop.

## Dynamic DNS (optional)

Set `host.ddns.domain = "play.<yourdomain>";` and `host.ddns.enable = true;` in `local/setup.nix` to keep a
Cloudflare record pointed at your home IP. Turning `enable` off keeps the domain: the record keeps its last IP
and the Conky panel still checks it.

1. Put the domain on Cloudflare and create an API token limited to editing DNS for that zone.
2. Save it on the server at `/var/lib/secrets/cloudflare-dyndns-token`, readable by root only.
3. Rebuild.

One name serves every game, since each game has its own port. Keep the record "DNS only": Cloudflare's proxy does
not carry game traffic.

## Things to know

- **Flakes only see git-tracked files.** New files need `git add` before a rebuild. That is why the local files are
  committed templates and not gitignored files.
- **`skip-worktree` is per clone.** `rebuild` and `reset` set it for you. Forgetting it is mild: the files just show as
  modified in `git status`.
- **`skip-worktree` hides edits from Nix's evaluation cache too.** With a clean tree, a plain `nix build` or
  `nix eval` of the system can return the result for the old `setup.nix`. `rebuild` always evaluates fresh; add
  `--no-eval-cache` to your own `nix build` / `nix eval` commands.
- **To change the committed `setup.nix` template:**
  `git update-index --no-skip-worktree local/setup.nix`, back up your copy, edit, commit, restore your copy, then
  `git update-index --skip-worktree local/setup.nix`.
- **Never commit secrets** (API tokens, WireGuard keys, passwords). Public SSH keys are fine.
- **`rebuild` evaluates as you and only activates through sudo** (`nixos-rebuild --sudo`), so root never touches
  the repo.
- **`test` does not exercise the bootloader.** A bootloader change only takes effect at `switch` or after a reboot.
  Check the disk with `lsblk` on a new machine.

## Rollback and recovery

- A bad change: pick the previous generation in the boot menu, or run `sudo nixos-rebuild switch --rollback`.
- Hardware changed (new disk, new motherboard): `nix run .#reset -- local/hardware.nix`, then
  `nix run .#rebuild -- test`.

## Upgrading NixOS

Change the `nixpkgs` branch in `flake.nix` to the new release (for example `nixos-26.11`), run
`nix flake update`, then `nix run .#rebuild -- test` and `nix run .#rebuild`. Do not change `stateVersion`.
