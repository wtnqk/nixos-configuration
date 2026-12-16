# Holds nothing NixOS-specific, so the hosts of every system import it.
#
# It takes `pkgs` as a module argument rather than this flake's inputs
# directly, so a host evaluated with another nixpkgs, such as the Darwin check
# below, still resolves nixpkgs to the revision it builds with.
{ pkgs, ... }:
{
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Resolve <nixpkgs> to the revision the system is built with, so ad hoc
    # commands use the same revision as the system.
    nixPath = [ "nixpkgs=${pkgs.path}" ];
  };
}
