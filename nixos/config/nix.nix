# Takes this flake's inputs directly rather than as a module argument, so a
# host whose own specialArgs define `inputs` cannot replace them.
{ inputs }:
{
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Resolve `nixpkgs` in the registry and in <nixpkgs> to the locked input,
    # so ad hoc commands use the same revision as the system. This holds for
    # hosts built with this flake's nixpkgs, as docs/operations.md requires.
    registry.nixpkgs.flake = inputs.nixpkgs;
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
  };
}
