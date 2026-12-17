# Home Manager wiring shared by the hosts. Each host sets
# home-manager.users.<name> itself.
#
# `useGlobalPkgs` is left off so a host's Home Manager module can set
# `nixpkgs.*` and build with its own nixpkgs. A host that needs no such
# settings may turn it on and use the system's pkgs.
_: {
  home-manager.useUserPackages = true;
}
