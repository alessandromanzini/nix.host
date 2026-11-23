# conky/index.nix

# Conky system overlay in the top-left corner.
#
# `.conf`, `conky-panel.lua` and `conky-containers.sh` are templates: @name@
# placeholders are filled in below from the machine-local values in
# `local/setup.nix`. `probes.nix` adds the background services that feed the
# SSH and DDNS rows.

{ pkgs, setup, ... }:
let
  cfg = setup.desktop.conky or { };
  accent = cfg.accent or "8ab4f8";
  font = cfg.font.default or "sans";
  monoFont = cfg.font.mono or "JetBrains Mono";

  ddnsHost = (setup.ddnsDomain or "");

  docker = "${pkgs.docker}/bin/docker";
  conkyEntry = "conky-server.conf";

  containersScript = pkgs.replaceVars ./conky-containers.sh {
    inherit docker font;
  };

  conkyLua = pkgs.replaceVars ./conky-panel.lua { inherit accent; };
  conkyConf = pkgs.replaceVars ./${conkyEntry} {
    inherit accent font monoFont ddnsHost;
    luaScript = conkyLua;
    containersScript = "${containersScript}";
    cpuTempScript = "${./conky-cputemp.sh}";
    netInterface = setup.netInterface;
    gapX = toString (cfg.gapX or 48);
    gapY = toString (cfg.gapY or 48);
  };
in
{
  imports = [ (import ./conky-probes.nix { inherit ddnsHost; }) ];

  environment.systemPackages = [ pkgs.conky ];
  fonts.packages = [ pkgs.jetbrains-mono ];

  environment.etc."conky/${conkyEntry}".source = conkyConf;

  # Start with the desktop session; XDG autostart inherits its display and PATH.
  environment.etc."xdg/autostart/conky.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Conky
    Exec=${pkgs.bash}/bin/bash -c 'for i in $(seq 60); do ${pkgs.xorg.xset}/bin/xset q >/dev/null 2>&1 && break; sleep 0.5; done; exec ${pkgs.conky}/bin/conky -c /etc/conky/${conkyEntry}'
  '';
}