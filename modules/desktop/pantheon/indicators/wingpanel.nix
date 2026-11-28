# pantheon/wingpanel.nix

# The top panel: which indicators it shows.

{ config, lib, pkgs, ... }:
let
  # What indicators to remove from the wingpanel. 
  # `wingpanel-applications-menu` is taken over from Vicinae.
  # `elementary-monitor` gets replaced by the Conky panel.
  # `wingpanel-indicator-sound` optionally if the sound is disabled.
  dropped =
    [ "wingpanel-applications-menu" "elementary-monitor" ]
    ++ lib.optional (!config.host.audio.enable) "wingpanel-indicator-sound";
in
{
  # Pantheon builds its package set in its own scope, so the override has to
  # happen there and not on the plain packages.
  nixpkgs.overlays = [
    (_: prev: {
      pantheon = prev.pantheon.overrideScope (_: pprev: {
        wingpanelIndicators = builtins.filter
          (p: !builtins.elem (lib.getName p) dropped)
          pprev.wingpanelIndicators;

        # TODO: remove if PR gets accepted.
        gala = pprev.gala.overrideAttrs (old: { patches = (old.patches or [ ]) ++ [ ./frontmost/gala.patch ]; });
      });
    })
  ];

  services.desktopManager.pantheon.extraWingpanelIndicators = [
    pkgs.wingpanel-indicator-namarupa # Namarupa shows apps' tray icons (Steam, VPNs…).
    (pkgs.pantheon.callPackage ./frontmost/package.nix { }) # Frontmost puts the focused app's name and menu at the left edge, like the macOS menu bar.
  ];

  # Namarupa draws what the indicator-application service collects, so that service has to run too.
  systemd.packages = [ pkgs.indicator-application-gtk3 ];
  systemd.user.services.indicator-application.wantedBy = [ "graphical-session.target" ];
}