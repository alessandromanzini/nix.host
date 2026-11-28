# home/default.nix

# Home Manager entry point: this user's own settings. NixOS options are
# readable here as `osConfig`, for example `osConfig.host.desktop.enable`.

{
  imports = [ ./desktop ./helix.nix ];

  # Hands `~/.profile` and `~/.bashrc` to Home Manager. Its `~/.profile` 
  # loads the session variables (EDITOR and friends), which NixOS never 
  # sources itself.
  programs.bash.enable = true;
}