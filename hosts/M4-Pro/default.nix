{ inputs }:
let
  identity = import ./identity.nix;
in
inputs.nix-darwin.lib.darwinSystem {
  modules = [
    inputs.self.darwinModules.default
    inputs.home-manager.darwinModules.home-manager
    {
      _module.args = { inherit identity; };
      nixpkgs.hostPlatform = "aarch64-darwin";
      home-manager = {
        # `useGlobalPkgs = true` gives Home Manager the system's pkgs but
        # disables Home Manager's `nixpkgs.*` options, which a host that wants
        # its own nixpkgs or overlays needs. Leave it off to use those; see
        # docs/operations.md.
        extraSpecialArgs = { inherit identity; };
        users.${identity.username} = import ./home.nix;
      };
      # The nix-darwin release of the first installation; do not bump.
      system.stateVersion = 7;
    }
  ];
}
