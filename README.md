# nixos-configuration

NixOS modules, and the configurations of personal machines built from them, as
a flake. Machines whose configuration must not be published use the modules
from another flake (see
[docs/operations.md](docs/operations.md#using-the-modules-from-another-flake)).

## Layout

| Path | Responsibility |
|---|---|
| `flake.nix` | Pins inputs and exposes modules, checks, formatter, and dev shell |
| `nixos/` | NixOS modules: `default.nix` gathers the shared settings, `config/` holds one feature per file |
| `hosts/<host>/` | Selects the modules a personal machine uses |
| `hosts/home-manager.nix` | Home Manager wiring shared by the hosts |
| `tests/` | Repository checks, the fixture host, and tests of the scripts they use |
| `secrets/` | sops-encrypted files only (created with the first secret) |
| `docs/` | Operations procedures |

## Outputs

- `nixosModules.default`: settings every NixOS host shares (Nix, SSH, users,
  sops-nix).
- `nixosModules.wsl`: NixOS-WSL and the fixes WSL needs.
- `nixosModules.home-manager`: Home Manager and its shared wiring.
- `checks.x86_64-linux.*`, `formatter.x86_64-linux`, `devShells.x86_64-linux.default`.

No personal machine is defined yet, so there is no `nixosConfigurations`
output. To add one, see
[docs/operations.md](docs/operations.md#adding-a-personal-machine).

## Common commands

```sh
nix fmt           # format and lint
nix flake check   # all checks, including a build of the fixture host
```
