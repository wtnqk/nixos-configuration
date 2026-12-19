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
      # `inputs` carries dsh-shiguredo and ai-prompts to the ai-tools modules;
      # a NixOS host using them needs the same arguments (hosts/home-manager.nix).
      home-manager.extraSpecialArgs = {
        inherit identity;
        inherit (inputs)
          dsh-shiguredo
          ai-prompts
          mcp-servers-nix
          nur-packages
          ;
      };
      home-manager.sharedModules = [
        inputs.agent-skills.homeManagerModules.default
      ];
      home-manager.users.${identity.username}.imports = [
        ../../home-manager/advanced.nix
        ./home.nix
      ];
      # The nix-darwin release of the first installation; do not bump.
      system.stateVersion = 7;
    }
  ];
}
