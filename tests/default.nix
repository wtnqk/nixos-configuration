# Repository checks run by `nix flake check`. Each one guarantees only what its
# comment says; see docs/operations.md for what none of them cover.
{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      src = inputs.self;
      checkHomePaths = pkgs.writeShellApplication {
        name = "check-home-paths";
        runtimeInputs = [ pkgs.gnugrep ];
        text = builtins.readFile ./home-paths/check-home-paths.sh;
      };
      fixtureHost = import ./fixture-host.nix { inherit inputs; };
      fixtureDarwinHost = import ./darwin-host.nix {
        inputs = inputs // {
          inherit (inputs.self.inputs) nixpkgs;
        };
      };
    in
    {
      checks = {
        # The exported NixOS modules evaluate and build together as one host.
        # Activation on a machine is not covered.
        fixture-host = fixtureHost.config.system.build.toplevel;

        # The macOS modules evaluate as one fixture, with placeholder values
        # like fixture-host. The check only evaluates the Darwin system
        # rather than building it: `nix flake check` builds on the runner's
        # system, and a Mac's `nix flake check` and `darwin-rebuild` cover
        # building and activation.
        fixture-darwin-host = pkgs.runCommandLocal "check-fixture-darwin-host" { } ''
          test -n "${fixtureDarwinHost.system.drvPath}"
          touch $out
        '';

        # No literal /home/<name> in tracked files. /Users/<name> is allowed
        # for the macOS hosts; see the checker.
        home-paths = pkgs.runCommand "check-home-paths" { } ''
          ${pkgs.lib.getExe checkHomePaths} ${src}
          touch $out
        '';

        # The checker itself: it must reject a named home path, accept an
        # interpolated one and a /Users path, and fail on an unreadable root
        # instead of passing. Fixtures are generated here so that no literal
        # path enters the tree.
        home-paths-script = pkgs.runCommand "test-check-home-paths" { } ''
          check=${pkgs.lib.getExe checkHomePaths}

          mkdir bad good
          printf 'dir = "%s/%s/src";\n' /home alice > bad/a.nix
          printf 'dir = "%s/%s/src";\n' /Users alice > good/b.nix
          printf 'dir = "/home/''${user}";\nx = "/homes";\n' > good/a.nix

          mkdir one && cp bad/a.nix one/
          if "$check" one > out 2>&1; then
            echo "expected failure for bad/a.nix"; cat out; exit 1
          fi
          grep -q alice out || { echo "match not reported for bad/a.nix"; cat out; exit 1; }
          rm -r one out

          "$check" good || { echo "expected success for good fixtures"; exit 1; }

          set +e
          "$check" does-not-exist > /dev/null 2>&1
          status=$?
          set -e
          [ "$status" -eq 2 ] || { echo "expected status 2 for a missing root, got $status"; exit 1; }

          touch $out
        '';

        # No credentials or keys, by gitleaks' default rules.
        gitleaks = pkgs.runCommand "check-gitleaks" { } ''
          ${pkgs.lib.getExe pkgs.gitleaks} dir --no-banner --redact --exit-code 1 ${src}
          touch $out
        '';
      };
    };
}
