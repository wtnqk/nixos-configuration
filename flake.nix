{
  description = "NixOS modules and personal machine configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # A release branch, not master. A release-branch nix-darwin asserts that
    # its release matches the nixpkgs release, and its nixpkgs deliberately
    # does not follow `nixpkgs`: nixpkgs-unstable is 27.05, and master, which
    # accepts 27.05 and later, rejects it until 27.05 is released. A host
    # built with 27.05 moves both to their 27.05 branches together. The
    # `nixpkgs` in the lock stays one revision for the NixOS hosts.
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    # Pinned to a release too. Home Manager warns when its release differs
    # from nixpkgs, and the macOS hosts build with nix-darwin's nixpkgs 26.11.
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    # The Shiguredo fork of DeepSeek Harness, packaged for Nix. Its nixpkgs is
    # deliberately not made to follow this flake's: the package pins nixpkgs
    # 26.05, the official Node and a pnpm store for one fork commit, and a
    # different nixpkgs would break the build. `llm-agents` packages the
    # upstream dsh, not this fork.
    dsh-shiguredo.url = "github:wtnqk/dsh-shiguredo-nixpkgs";
    # Source of the AGENTS.md and skills the agents read: the wtnqk rules
    # with takeokunn's generated dsh/pi skills copied in. A separate
    # wtnqk/ai-prompts repository can replace this path input.
    ai-prompts.url = "path:./home-manager/ai-tools/ai-prompts";
    ai-prompts.flake = false;
    # Runs the Bash rules of the hooks' rules.toml in the hook test suite.
    guard-and-guide.url = "github:kawarimidoll/guard-and-guide";
    guard-and-guide.inputs.nixpkgs.follows = "nixpkgs";
    # MCP server definitions for the agents (context7, playwright, ...).
    mcp-servers-nix.url = "github:natsukium/mcp-servers-nix";
    mcp-servers-nix.inputs.nixpkgs.follows = "nixpkgs";
    # Installs skills for the agents from the ai-prompts input.
    agent-skills.url = "github:Kyure-A/agent-skills-nix";
    agent-skills.inputs.nixpkgs.follows = "nixpkgs";
    # Packages takeokunn publishes for the agents (ast-grep-mcp, ...).
    nur-packages.url = "github:takeokunn/nur-packages";
    nur-packages.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.treefmt-nix.flakeModule
        ./tests
      ];

      flake = {
        # A host sets home-manager.users itself, so it imports this module
        # list like nixosModules.default. The Darwin-specific modules it
        # cannot import arrive through nix-darwin itself.
        darwinModules.default = ./nix-darwin;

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

        darwinConfigurations.M4-Pro = import ./hosts/M4-Pro { inherit inputs; };
      };

      perSystem =
        { config, pkgs, ... }:
        {
          treefmt = {
            projectRootFile = "flake.nix";
            # actionlint is left out on Darwin. It checks the GitHub Actions
            # workflows, which run on Linux, so a Mac only needs formatting.
            programs = {
              nixfmt.enable = true;
              deadnix.enable = true;
              statix.enable = true;
            };
          };

          devShells.default = pkgs.mkShell {
            packages = [
              config.treefmt.build.wrapper
              pkgs.sops
              pkgs.age
              pkgs.ssh-to-age
              pkgs.gitleaks
            ]
            ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.actionlint;
          };
        };
    };
}
