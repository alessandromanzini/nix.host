# modules/default.nix

# Every module is imported on every machine. Each one switches itself on from
# its own `host.*` options, which `local/setup.nix` and the profiles set.

{
  imports = [
    ./desktop
    ./selfhost
    ./audio.nix
    ./base.nix
    ./containers.nix
    ./ddns.nix
    ./home.nix
    ./power.nix
    ./remote.nix
    ./ssh.nix
  ];
}