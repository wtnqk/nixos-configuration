# Operations

## Checks and what each one establishes

| Check | Command | Establishes | Does not establish |
|---|---|---|---|
| Format and lint | `nix fmt`, `checks.treefmt` | nixfmt formatting; no deadnix or statix findings; actionlint passes on workflows | Correct behavior |
| Home paths | `checks.home-paths` | No literal `/home/<name>` or `/Users/<name>` in tracked files | Absence of organization names or other identifying text |
| Home path checker test | `checks.home-paths-script` | The checker rejects named home paths, accepts interpolated ones, and fails on an unreadable root | — |
| Secret scan | `checks.gitleaks` | No match for gitleaks' default rules | Absence of secrets those rules do not recognize |
| Fixture host | `checks.fixture-host` | Every exported NixOS module evaluates and the fixture host's system closure builds | That a real host evaluates or builds; that activation succeeds on a machine |
| Activation | `sudo nixos-rebuild switch --flake <flake>#<host>` on the machine | The configuration activates | — |

The fixture host (`tests/fixture-host.nix`) combines every exported module
with placeholder identity values. A host defined in another flake is checked
only by that flake.

`nix flake check` reads the Git tree, so a new file is invisible to it until
Git sees the file. In this colocated jj repository, commit the change
(`jj commit <paths>`) before running checks.

Identifying names, such as organization or internal host names, are not
scanned for, because the search terms would themselves be published. Review
each change for them.

## CI

`.github/workflows/check.yml` runs the flake checks on pull requests and on
pushes to `main`. `.github/workflows/update.yml` runs weekly:
it opens or updates a pull request that refreshes `flake.lock`, then runs
`check.yml` against that branch. Pull requests opened with `GITHUB_TOKEN` do
not trigger other workflows, so the results appear on the update run rather
than on the pull request.

There is no binary cache for this repository; CI fetches from
`cache.nixos.org` and builds the rest.

## Updating dependencies

All inputs other than `nixpkgs` follow `nixpkgs`, so `flake.lock` holds one
nixpkgs revision. Keep it that way when adding an input, and record the reason
next to any input that cannot follow.

To update by hand, run `nix flake update` and `nix flake check`. Flakes that
define hosts from these modules pick up the change when they update their
lock of this repository.

## Adding a personal machine

A personal machine is defined in this repository under `hosts/<host>/`. A
machine whose configuration must not be published is not; see
[Using the modules from another flake](#using-the-modules-from-another-flake).
Everything under `hosts/<host>/` is published, including the username and SSH
public keys.

1. Create `hosts/<host>/default.nix`:

   ```nix
   { inputs }:
   let
     identity = import ./identity.nix;
   in
   inputs.nixpkgs.lib.nixosSystem {
     modules = [
       inputs.self.nixosModules.default
       inputs.self.nixosModules.home-manager
       # inputs.self.nixosModules.wsl on a NixOS-WSL machine
       ./hardware-configuration.nix # from nixos-generate-config; omit on WSL
       {
         _module.args = { inherit identity; };
         nixpkgs.hostPlatform = "x86_64-linux";
         home-manager = {
           extraSpecialArgs = { inherit identity; };
           users.${identity.username} = import ./home.nix;
         };
         # The NixOS release of the installer image; do not bump on upgrades.
         system.stateVersion = "<release>";
       }
     ];
   }
   ```

   On WSL, `nixosModules.wsl` creates the user and needs no boot loader. On
   any other machine, add to the inline module what WSL would provide: the
   user (`users.users.${identity.username} = { isNormalUser = true;
   extraGroups = [ "wheel" ]; };`), a boot loader (`boot.loader.*`), and
   `networking.hostName`.
2. Create `hosts/<host>/identity.nix` with `username` and
   `sshAuthorizedKeys`, and `hosts/<host>/home.nix`, a Home Manager module
   that takes `{ identity, ... }` and sets at least `home.stateVersion`.
   Write the home directory as `/home/${identity.username}`; the home-path
   check rejects a literal name.
3. Register the host inside `flake = { ... }` in `flake.nix`:

   ```nix
   nixosConfigurations.<host> = import ./hosts/<host> { inherit inputs; };
   ```

4. If the host uses secrets, first install and switch it without them (steps
   5 to 7): the host key below exists only on an installed machine. Then
   create `.sops.yaml` at the repository root with two recipients: a personal
   editing age key (`age-keygen -o ~/.config/sops/age/keys.txt` on a personal
   machine), and the host key printed by
   `nix run nixpkgs#ssh-to-age -- -i /etc/ssh/ssh_host_ed25519_key.pub` on the
   machine. Encrypted files go in `secrets/<host>.yaml`;
   `nixos/config/secrets.nix` already makes the host decrypt with its SSH
   host key.
5. Make CI build the host. `nix flake check` only evaluates
   `nixosConfigurations`, so add the host's closure to `checks` in
   `tests/default.nix`:

   ```nix
   <host> = inputs.self.nixosConfigurations.<host>.config.system.build.toplevel;
   ```

   Keep `checks.fixture-host` while it covers a module that no host uses, such
   as `nixosModules.wsl` when no host runs on WSL; remove it once every
   exported module is used by a host here.
6. Update the README: replace the sentence saying that no personal machine is
   defined with a list of hosts, and add `docs/<host>.md` with that machine's
   installation steps (`nixos-install --flake .#<host>` on a new machine).
7. Run `nix fmt`, commit the new files (`jj commit <paths>`), and run
   `nix flake check`. On an installed machine with a clone of this
   repository, switch with `sudo nixos-rebuild switch --flake .#<host>`.

A macOS or Android machine also needs its framework as an input (nix-darwin,
nix-on-droid), its system (`aarch64-darwin`, `aarch64-linux`) in `systems`,
and its own output (`darwinConfigurations.<host>`,
`nixOnDroidConfigurations.<host>`). The checks in `tests/default.nix` are then
defined for every system, but `checks.fixture-host` builds an
`x86_64-linux` system; define it for `x86_64-linux` only. `nix flake check`
does not build `darwinConfigurations`, so add a check that evaluates the
host's `system.drvPath`.

## Using the modules from another flake

A machine whose configuration must not be published is defined in another
flake that takes this repository as an input. Each exported
module imports the upstream modules it needs (NixOS-WSL, Home Manager,
sops-nix), so the host needs no `specialArgs`. The host provides the rest:

- the `identity` module argument: `username` and `sshAuthorizedKeys`;
- `nixpkgs.hostPlatform` and `system.stateVersion`;
- `home-manager.users.<name>`.

Build the host with this repository's nixpkgs (`base.inputs.nixpkgs`).
`nixosModules.default` points the `nixpkgs` registry entry and `NIX_PATH` at
this repository's nixpkgs input, so a host built from another nixpkgs gets a
registry entry that differs from its own system.

```nix
{
  inputs.base.url = "github:<owner>/nixos-configuration";

  outputs =
    { base, ... }:
    {
      nixosConfigurations.wsl = base.inputs.nixpkgs.lib.nixosSystem {
        modules = [
          base.nixosModules.default
          base.nixosModules.wsl
          base.nixosModules.home-manager
          {
            _module.args.identity = {
              username = "nixos";
              sshAuthorizedKeys = [ "ssh-ed25519 ..." ];
            };
            nixpkgs.hostPlatform = "x86_64-linux";
            system.stateVersion = "26.11";
            home-manager.users.nixos.home.stateVersion = "26.11";
          }
        ];
      };
    };
}
```

Renaming an exported module, or making one depend on `specialArgs` or on a new
module argument, breaks such flakes.
