# Evaluates the macOS modules, which `nix flake check` does not evaluate.
#
# Like the Linux fixture host, this takes placeholder identity values and
# stands in for the parts a host provides.
{ inputs, ... }:
let
  nixDarwin = inputs.self.inputs.nix-darwin;
  lib = nixDarwin.inputs.nixpkgs.lib;
in
nixDarwin.lib.evalConfig {
  inherit lib;
  modules = [
    ../nix-darwin
    {
      _module.args.identity = {
        username = "fixture";
        hostName = "fixture";
        # A placeholder the home-path check does not see: it only rejects
        # /home/<name>, and this is not a real account.
        homeDirectory = "/var/empty";
        sshAuthorizedKeys = [ ];
      };
      # nix-darwin names the nixpkgs it builds with in this option, and
      # `darwinSystem` sets both of these from its flake input.
      nixpkgs.source = nixDarwin.inputs.nixpkgs;
      nixpkgs.hostPlatform = lib.systems.elaborate "aarch64-darwin";
      # The modules include an unfree GUI app (google-chrome); a host allows
      # unfree, and so does this fixture.
      nixpkgs.config.allowUnfree = true;
      # The release nix-darwin 26.11 was made for; see flake.nix.
      system.stateVersion = 7;
    }
  ];
}
