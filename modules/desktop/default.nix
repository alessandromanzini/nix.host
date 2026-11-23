# desktop/default.nix

{ lib, setup, ... }:
{
  imports = lib.optionals (setup.desktop.enabled or false) (
    [ ./pantheon ]
    ++ lib.optional (setup.desktop.conky.enabled or false) ./conky
  );
}