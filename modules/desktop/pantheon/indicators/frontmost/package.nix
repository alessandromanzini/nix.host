# frontmost/package.nix

# The Wingpanel indicator that shows the focused app's name and menu. Built
# with Pantheon's callPackage, so `wingpanel` is the panel this system runs.

{
  lib,
  stdenv,
  meson,
  ninja,
  pkg-config,
  vala,
  glib,
  gtk3,
  libgee,
  wingpanel,
}:
stdenv.mkDerivation {
  pname = "wingpanel-indicator-frontmost";
  version = "0.1.0";

  # Only the sources, so editing this file or the Gala patch doesn't rebuild it.
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./meson.build
      ./Indicator.vala
    ];
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
  ];

  buildInputs = [
    glib
    gtk3
    libgee # wingpanel.pc requires it
    wingpanel
  ];
}