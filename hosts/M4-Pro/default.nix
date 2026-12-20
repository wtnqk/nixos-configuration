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
      # google-chrome (nix-darwin/config/applications.nix) is unfree.
      nixpkgs.config.allowUnfree = true;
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
      # Existing files that Home Manager takes over (the fish config moved
      # into the fish module) are moved aside instead of failing activation.
      home-manager.backupFileExtension = "hm-bak";
      home-manager.users.${identity.username}.imports = [
        ../../home-manager/advanced.nix
        ./home.nix
      ];
      # The nix-darwin release of the first installation; do not bump.
      system.stateVersion = 7;
    }
  ];
}
