# apps/vscode.nix

# Default GUI text editor.

{ pkgs, ... }:
{ 
  environment.systemPackages = [ pkgs.vscode ];

  xdg.mime.defaultApplications = {
    "text/plain" = "code.desktop";
  };
}