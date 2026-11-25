# debloat/elementary.nix

# Remove unused elementary packages shipped with Pantheon.

{ pkgs, ... }:
{
  environment.pantheon.excludePackages = with pkgs; [
    pantheon.elementary-camera      # Camera
    pantheon.elementary-code        # Code (Text Editor)
    pantheon.elementary-mail        # Mail
    pantheon.elementary-maps        # Maps
    pantheon.elementary-music       # Music
    pantheon.elementary-tasks       # Tasks
    pantheon.elementary-videos      # Videos
    pantheon.elementary-calendar    # Calendar
    pantheon.elementary-feedback    # Feedback

    # Replaced by Vicinae & 3rd party browser.
    pantheon.elementary-calculator  # Replaced by Vicinae built-in math
    evince                          # Document Viewer (PDF)
    epiphany                        # Web (Browser)

    # Replaced by Ghostty.
    pantheon.elementary-terminal    # Terminal

    # Useless on NixOS
    pantheon.appcenter              # AppCenter
    pantheon.sideload               # Sideload

    # Kept installed:
    # - pantheon.elementary-screenshot (for bug captures)
    # - pantheon.elementary-photos (for viewing images)
  ];

  services.xserver.excludePackages = [ pkgs.xterm ];  # XTerm
  services.malcontent.enable = false;                 # Parental Controls

  # Pantheon pulls CUPS in as a dependency, so we also need to hide its launcher 
  # entry.
  services.printing.enable = false;           
  systemd.user.tmpfiles.rules =
    let
      hideCups = pkgs.writeText "cups.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=Manage Printing
        NoDisplay=true
      '';
    in [
      "d %h/.local/share/applications 0755 - - -"
      "L+ %h/.local/share/applications/cups.desktop - - - - ${hideCups}"
    ];

  # Remove the Applications menu (Pantheon's launcher) from Wingpanel.
  # Vicinae replaces it. Pantheon builds its package set in its own scope,
  # so the override has to happen there and not on the plain package.
  nixpkgs.overlays = [
    (final: prev: {
      pantheon = prev.pantheon.overrideScope (pfinal: pprev: {
        wingpanelIndicators = builtins.filter
          (p: prev.lib.getName p != "wingpanel-applications-menu")
          pprev.wingpanelIndicators;
      });
    })
  ];
}