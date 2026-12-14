{
  description = "NixOS modules and personal machine configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [
        inputs.treefmt-nix.flakeModule
        ./tests
      ];

      flake = {
        # Building blocks for hosts defined in this repository or in other
        # flakes. Each module imports the upstream modules it needs, so a host
        # passes no specialArgs; the host provides the `identity` module
        # argument (see docs/operations.md).
        nixosModules = {
          default = import ./nixos { inherit inputs; };

          wsl.imports = [
            inputs.nixos-wsl.nixosModules.default
            ./nixos/config/wsl.nix
          ];

          home-manager.imports = [
            inputs.home-manager.nixosModules.home-manager
            ./hosts/home-manager.nix
          ];
        };
      };

      perSystem =
        { config, pkgs, ... }:
        {
          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
              deadnix.enable = true;
              statix.enable = true;
              actionlint.enable = true;
            };
          };

          devShells.default = pkgs.mkShell {
            packages = [
              config.treefmt.build.wrapper
              pkgs.sops
              pkgs.age
              pkgs.ssh-to-age
              pkgs.gitleaks
            ];
          };
        };
    };
}
