# lib/default.nix

# This repo's own helpers, extending `lib` module. See `flake.nix`
# to find the exact extention path. (should be `lib.host.*`)

{ lib }:
{
  # Imports plain config fragments as modules that apply only while `cond config`
  # is true. A fragment is a file holding part of a feature: no options, no
  # imports, no gate of its own; the feature's parent decides once for all of them.
  #
  #   Example:
  #   imports = lib.<host>.importFragments (config: config.host.desktop.enable) [ ./a.nix ./b.nix ];
  #
  importFragments = cond: paths:
    map (path: { config, pkgs, ... }@args: {
      _file = path; # Errors point at the fragment, not at this helper.
      config = lib.mkIf (cond config) (lib.toFunction (import path) args); # `lib.toFunction` in order to convert object imports.
    }) paths;
}