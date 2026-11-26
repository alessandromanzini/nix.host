# profiles/default.nix

# A profile is a bundle of defaults: it turns features on with `mkDefault`, so
# `local/setup.nix` can still switch any single one back off. Profiles hold no
# config of their own, and each feature gets its default from one profile
# only, so enabling several profiles can never conflict.

{
  imports = [ ./server.nix ./workstation.nix ];
}