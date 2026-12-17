{ inputs }:
let
  identity = import ./identity.nix;
  system = "aarch64-darwin";
in
inputs.nix-darwin.lib.darwinSystem {
  modules = [
    inputs.self.darwinModules.default
    inputs.home-manager.darwinModules.home-manager
    (import ../home-manager.nix)
    {
      _module.args = { inherit identity; };
      nixpkgs.hostPlatform = system;
      home-manager.extraSpecialArgs = { inherit identity; };
      home-manager.users.${identity.username}.imports = [
        ../../home-manager/basic.nix
        ./home.nix
      ];
      # The nix-darwin release of the first installation; do not bump.
      system.stateVersion = 7;
    }
  ];
}
