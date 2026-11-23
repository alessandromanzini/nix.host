# nix.host
 
A declarative NixOS setup for a private game-server PC (Satisfactory now, Factorio and others later).
One flake, one shared system config, and two small machine-local files, so the same repo works on any PC.
 
## How it works
 
- **`configuration.nix`** is the one shared system config. It reads machine-specific values from `local/setup.nix`.
- **`modules/`** holds one file per concern (SSH, dynamic DNS, desktop, each game).
- **`local/`** holds the two files that differ per machine. They are committed once as placeholders and then
  marked `skip-worktree`, so real content never reaches the git history.
  - `local/setup.nix`: who this machine is and what it runs.
  - `local/hardware.nix`: the generated hardware config.
- **`flake.nix`** exposes a single system, `server`, plus two helper apps: `rebuild` and `reset`.

## Layout
 
```
nix.host/
├── README.md
├── flake.nix
├── flake.lock
├── configuration.nix
├── local/                      # machine-local, skip-worktree'd
│   ├── setup.nix
│   └── hardware.nix
└── modules/
    ├── default.nix             # imports the modules below
    ├── ssh.nix
    ├── ddns.nix                # optional dynamic DNS
    ├── desktop/                # only loaded when setup.desktop = true
    │   ├── default.nix
    │   ├── pantheon.nix
    │   └── debloat.nix
    └── games/
        ├── default.nix         # imports every game module
        ├── satisfactory.nix
        └── factorio.nix
```
 
## Commands
 
Run everything from the repo root (the git commands and `.#` are relative).
 
| Command | What it does |
| --- | --- |
| `nix run .#rebuild` | Set the git flags, generate the hardware config if missing, then `nixos-rebuild switch`. |
| `nix run .#rebuild -- test` | Same, but activate without making it the boot default. Use this first on a new machine. |
| `nix run .#reset` | Restore both `local/` files to their committed placeholders. |
| `nix run .#reset -- local/hardware.nix` | Restore only one file (for example after a hardware change). |
| `nix fmt` | Format the repo (once the formatter output is added). |
 
The part after `#` selects an output of the flake. It is not a flake name or a tag.
 
## Fresh machine
 
1. Install NixOS. Create your user and enable SSH during install.
2. Get git for the first run: `nix-shell -p git`.
3. Clone this repo to `~/nix.host`.
4. Edit `local/setup.nix` (see below).
5. Make sure `configuration.nix` has what the installer set up that matters to you: a real SSH public key in
   `users.users.<name>.openssh.authorizedKeys.keys`, and the right bootloader for this machine.
6. Run `nix run --extra-experimental-features 'nix-command flakes' .#rebuild -- test`.
   This generates `local/hardware.nix` for the real hardware and activates the system without changing the boot default.
7. If it works, run `nix run .#rebuild` to switch for good, then reboot once to confirm.
## `local/setup.nix`
 
A plain attribute set. Machine-specific values live here, and modules read them through `setup`.
 
```nix
{
  user     = "your-username";
  hostName = "gamebox";
 
  games     = [ "satisfactory" ];   # names of the game modules to enable
  desktop   = true;                 # load modules/desktop (false = headless)
  autoLogin = true;
 
  # ddnsDomain = "play.example.com";  # optional, see "Dynamic DNS"
 
  bootLoader = {
    grub = { enable = true; device = "/dev/sda"; useOSProber = true; };
    # UEFI machines: systemd-boot.enable = true; efi.canTouchEfiVariables = true;
  };
 
  regionalSettings = {
    timeZone = "Europe/Rome";
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = { LC_TIME = "it_IT.UTF-8"; };
  };
 
  keymap = { layout = "us"; variant = ""; };
 
  stateVersion = "26.05";           # never change after the first install
}
```
 
A typo in `games` fails at evaluation with "option does not exist", before anything is deployed.
 
## Games
 
Each game is its own module with an `enable` option, so a disabled game deploys nothing (no container, no unit,
no open ports).
 
- **Swap games:** edit `games` in `local/setup.nix`, then `nix run .#rebuild`. Git stays quiet.
- **Add a new game:** create `modules/games/<name>.nix` (container, ports, firewall rules, data directory), add it to
  `modules/games/default.nix`, then add its name to `games`. Commit the new module.
- **Ports to forward on the router:** Satisfactory 7777 (TCP + UDP) and 8888 (TCP); Factorio 34197 (UDP).
  Do not forward SSH.
- **Data** lives in `/srv/<game>/`, outside the repo, and needs its own backup.
- Docker-published ports bypass the host firewall, so the firewall lines are mostly documentation.
  Using Podman as the container backend makes them apply.
- Pin container images to a version tag, not `latest`.
## Desktop
 
`desktop = true` loads `modules/desktop/` (Pantheon on Wayland, trimmed of unused apps). Leave it `false` for a
headless server. Edit the exclude lists in `desktop/debloat.nix` to add or remove apps.
 
## Dynamic DNS (optional)
 
Set `ddnsDomain = "play.<yourdomain>";` in `local/setup.nix` to keep a Cloudflare record pointed at your home IP.
 
1. Put the domain on Cloudflare and create an API token limited to editing DNS for that zone.
2. Save it on the server at `/var/lib/secrets/cloudflare-dyndns-token`, readable by root only.
3. Rebuild.
One name serves every game, since each game has its own port. Keep the record "DNS only": Cloudflare's proxy does
not carry game traffic.
 
## Things to know
 
- **Flakes only see git-tracked files.** New files need `git add` before a rebuild. That is why the local files are
  committed placeholders and not gitignored files.
- **`skip-worktree` is per clone.** `rebuild` and `reset` set it for you. Forgetting it is mild: the files just show as
  modified in `git status`.
- **Never commit secrets** (API tokens, WireGuard keys, passwords).
- **`sudo nixos-rebuild` reads a repo owned by your user.** If git reports "dubious ownership", run
  `sudo git config --global --add safe.directory /home/<user>/nix.host`.
- **`test` does not exercise the bootloader.** A bootloader change only takes effect at `switch` or after a reboot.
  Check the disk with `lsblk` on a new machine.
## Rollback and recovery
 
- A bad change: pick the previous generation in the boot menu, or run `sudo nixos-rebuild switch --rollback`.
- Hardware changed (new disk, new motherboard): `nix run .#reset -- local/hardware.nix`, then
  `nix run .#rebuild -- test`.
## Upgrading NixOS
 
Change the `nixpkgs` branch in `flake.nix` to the new release (for example `nixos-26.11`), run
`nix flake update`, then `nix run .#rebuild -- test` and `nix run .#rebuild`. Do not change `stateVersion`.
 