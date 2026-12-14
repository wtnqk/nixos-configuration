# This repository holds no host that uses every exported module, so the checks
# build this one, with placeholder identity values, to evaluate and build them.
{ inputs }:
inputs.nixpkgs.lib.nixosSystem {
  modules = [
    inputs.self.nixosModules.default
    inputs.self.nixosModules.wsl
    inputs.self.nixosModules.home-manager
    {
      _module.args.identity = {
        username = "nixos";
        sshAuthorizedKeys = [ ];
      };
      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = "26.11";
      home-manager.users.nixos.home.stateVersion = "26.11";
    }
  ];
}
