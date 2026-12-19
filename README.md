# nixos-configuration

NixOS and macOS modules, and the configurations of personal machines built from
them, as a flake. Machines whose configuration must not be published use the
modules from another flake (see
[docs/operations.md](docs/operations.md#using-the-modules-from-another-flake)).

## Layout

| Path | Responsibility |
|---|---|
| `flake.nix` | Pins inputs and exposes modules, configurations, checks, formatter, and dev shell |
| `nixos/` | NixOS modules: `default.nix` gathers the shared settings, `config/` holds one feature per file |
| `nix-darwin/` | macOS modules the Darwin hosts share: `config/` holds one feature per file |
| `home-manager/` | User environment modules: `basic.nix` (every host) and `advanced.nix`, each area with one program per directory; `ai-tools/` holds dsh and pi |
| `hosts/<host>/` | Selects the modules a personal machine uses |
| `hosts/home-manager.nix` | Home Manager wiring shared by the NixOS hosts |
| `tests/` | Repository checks, the fixture hosts, and tests of the scripts they use |
| `secrets/` | sops-encrypted files only (created with the first secret) |
| `docs/` | Operations procedures |

## Outputs

- `nixosModules.default`: settings every NixOS host shares (Nix, SSH, users,
  sops-nix).
- `nixosModules.wsl`: NixOS-WSL and the fixes WSL needs.
- `nixosModules.home-manager`: Home Manager and its shared wiring.
- `darwinModules.default`: settings every macOS host shares (Nix, user).
- `darwinConfigurations.M4-Pro`: the macOS host in `hosts/M4-Pro/`, with Home
  Manager.
- `checks.<system>.*`, `formatter.<system>`, `devShells.<system>.default`, for
  `x86_64-linux` and `aarch64-darwin`.

No NixOS host is defined yet, so there is no `nixosConfigurations` output. To
add one, see
[docs/operations.md](docs/operations.md#adding-a-personal-machine).

## Common commands

```sh
nix fmt           # format and lint
nix flake check   # all checks, including a build of the fixture host

# On the macOS host
darwin-rebuild switch --flake .#M4-Pro
```

The macOS host sets Home Manager's home directory from its `identity.nix`; see
[docs/operations.md](docs/operations.md#macos-hosts).
