# modules/default.nix

# Every module is imported on every machine. Each one switches itself on from
# its own `host.*` options, which `local/setup.nix` and the profiles set.

{
  imports = [
    ./desktop
    ./selfhost
    ./legacy.nix
    ./base.nix
    ./power.nix
    ./containers.nix
    ./audio.nix
    ./ssh.nix
    ./ddns.nix
  ];
}