# apps/default.nix

{
  imports = [ 
    ./firefox.nix 
    ./ghostty.nix
    ./vicinae.nix 
    ./vscode.nix
  ];
}