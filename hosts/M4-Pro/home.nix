# Home Manager module for a macOS host. It takes the user and the home
# directory from the system user, which the host sets from its identity.
{ identity, ... }:
{
  home = {
    inherit (identity) username;
    # The Home Manager release of the first installation; do not bump.
    stateVersion = "26.11";
  };

  # Home Manager's own nixpkgs, unless the host sets `useGlobalPkgs = true`.
  # This repository's nixpkgs is a different release from nix-darwin's, so
  # the version warning would appear otherwise.
  home.enableNixpkgsReleaseCheck = false;
}
