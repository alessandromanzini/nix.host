# home/helix.nix

# Terminal editor, and $EDITOR for this user.

{
  programs.helix = {
    enable = true;
    defaultEditor = true;

    # nixd and nixfmt come from the repo's devShell through direnv, so they are
    # on PATH inside ~/nix.host, which is the only place this config needs them.
    languages.language = [
      {
        name = "nix";
        language-servers = [ "nixd" ];
        formatter.command = "nixfmt";
      }
    ];
  };
}