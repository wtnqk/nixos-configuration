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
    in
    {
      checks = {
        # The exported NixOS modules evaluate and build together as one host.
        # Activation on a machine is not covered.
        fixture-host = fixtureHost.config.system.build.toplevel;

        # No literal /home/<name> or /Users/<name> in tracked files.
        home-paths = pkgs.runCommand "check-home-paths" { } ''
          ${pkgs.lib.getExe checkHomePaths} ${src}
          touch $out
        '';

        # The checker itself: it must reject a named home path, accept an
        # interpolated one, and fail on an unreadable root instead of passing.
        # Fixtures are generated here so that no literal path enters the tree.
        home-paths-script = pkgs.runCommand "test-check-home-paths" { } ''
          check=${pkgs.lib.getExe checkHomePaths}

          mkdir bad good
          printf 'dir = "%s/%s/src";\n' /home alice > bad/a.nix
          printf 'dir = "%s/%s/src";\n' /Users alice > bad/b.nix
          printf 'dir = "/home/''${user}";\nx = "/homes";\n' > good/a.nix

          for f in bad/a.nix bad/b.nix; do
            mkdir one && cp "$f" one/
            if "$check" one > out 2>&1; then
              echo "expected failure for $f"; cat out; exit 1
            fi
            grep -q alice out || { echo "match not reported for $f"; cat out; exit 1; }
            rm -r one out
          done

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
