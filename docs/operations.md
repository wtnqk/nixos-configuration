# Operations

## Checks and what each one establishes

| Check | Command | Establishes | Does not establish |
|---|---|---|---|
| Format and lint | `nix fmt`, `checks.treefmt` | nixfmt formatting; no deadnix or statix findings; actionlint passes on workflows (Linux only) | Correct behavior |
| Home paths | `checks.home-paths` | No literal `/home/<name>` in tracked files; `/Users/<name>` is allowed for the macOS hosts | Absence of organization names or other identifying text |
| Home path checker test | `checks.home-paths-script` | The checker rejects named `/home` paths, accepts interpolated ones and `/Users` paths, and fails on an unreadable root | — |
| Secret scan | `checks.gitleaks` | No match for gitleaks' default rules | Absence of secrets those rules do not recognize |
| Fixture host | `checks.fixture-host` (Linux only) | Every exported NixOS module evaluates and the fixture host's system closure builds | That a real host evaluates or builds; that activation succeeds on a machine |
| Fixture Darwin host | `checks.fixture-darwin-host` (macOS only) | `darwinModules.default` evaluates as one Darwin system, with placeholder values | That a registered macOS host evaluates; that the system builds; that activation succeeds |
| AI hooks | `checks.ai-hooks` | The guarded commands and prose hooks of takeokunn's hooks are allowed or blocked as their fixture suites expect (git guard, evaluator guard, `rules.toml` through guard-and-guide, prose hooks through qa-tools' prose-lint) | That a running dsh behaves this way |
| macOS host build | `nix flake check` on the Mac, `darwin-rebuild build --flake .#<host>` | `darwinConfigurations.<host>` evaluates and builds | That activation succeeds |
| NixOS activation | `sudo nixos-rebuild switch --flake <flake>#<host>` on the machine | The configuration activates | — |
| macOS activation | `sudo darwin-rebuild switch --flake .#<host>` on the Mac | The configuration activates | — |

The fixture host (`tests/fixture-host.nix`) combines every exported NixOS
module with placeholder identity values. The fixture Darwin host
(`tests/darwin-host.nix`) does the same for the macOS modules. A host defined
in another flake is checked only by that flake.

The checks are defined per platform. `nix flake check` builds the checks of
every system in the flake, so a check that builds a system of the other
platform fails it with a platform mismatch: `fixture-host` is defined on
Linux only and `fixture-darwin-host` on macOS only. The scans and the formatter
run on both. `nix flake check` on a Mac checks the macOS side; CI on Linux
checks the NixOS side.

`checks.fixture-darwin-host` evaluates with nix-darwin's own nixpkgs, which is
not this repository's, so the check does not depend on the release a Darwin
host builds with. The check only evaluates the Darwin system: a Mac's
`nix flake check` covers building `darwinConfigurations` itself.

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

All Linux inputs other than `nixpkgs` follow `nixpkgs`, so `flake.lock` holds
one nixpkgs revision for the NixOS hosts. Keep it that way when adding an
input, and record the reason next to any input that cannot follow.

`nix-darwin` is the exception. A release-branch nix-darwin asserts that its
release matches the nixpkgs release, and this repository pins
`nix-darwin-26.11` and `home-manager` `release-26.11` while `nixpkgs` is
`nixpkgs-unstable` 27.05, so the macOS hosts build with nix-darwin's own
nixpkgs 26.11. `nix-darwin` master accepts 27.05 and later but rejects 27.05
until that release is cut, and Home Manager warns when its release differs from
nixpkgs. When 27.05 is released, move `nixpkgs`, `nix-darwin` and
`home-manager` to their 27.05 releases together; `nix-darwin` then keeps its
own nixpkgs.

To update by hand, run `nix flake update` and `nix flake check`. Flakes that
define hosts from these modules pick up the change when they update their
lock of this repository.

On a Mac, `nix flake check` also builds `darwinConfigurations`, so run it
there after changing a macOS module; the Linux checks in the same run fail on
a Mac with a platform mismatch.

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

An Android machine also needs its framework as an input (nix-on-droid), its
system (`aarch64-linux`) in `systems`, and its own output
(`nixOnDroidConfigurations.<host>`). A macOS machine is defined as described
under [macOS hosts](#macos-hosts).

## macOS hosts

The macOS hosts use nix-darwin and are separate from the NixOS modules. A host
imports `darwinModules.default` (`nix-darwin/`) and sets what nix-darwin and
Home Manager need. `hosts/M4-Pro/` is the only one so far:

```nix
{ inputs }:
let
  identity = import ./identity.nix;
in
inputs.nix-darwin.lib.darwinSystem {
  modules = [
    inputs.self.darwinModules.default
    inputs.home-manager.darwinModules.home-manager
    {
      _module.args = { inherit identity; };
      nixpkgs.hostPlatform = "aarch64-darwin";
      home-manager = {
        extraSpecialArgs = { inherit identity; };
        users.${identity.username} = import ./home.nix;
      };
      # The nix-darwin release of the first installation; do not bump.
      system.stateVersion = 7;
    }
  ];
}
```

`home.nix` is a Home Manager module that sets at least `home.stateVersion` and
`home.username`; it takes the home directory from the system user, as above.

`identity.nix` holds `username`, `homeDirectory` and `sshAuthorizedKeys`: it
is published with the rest of the host. `homeDirectory` is a literal `/Users/<name>`:
nix-darwin leaves `users.users.<name>.home` null for a user it did not create,
Home Manager takes its `home.homeDirectory` from that option, and activation
checks that `$HOME` is the same directory. The home-path check rejects only
literal `/home/<name>` paths, so a macOS host may write it.

The user's login shell is Nix fish (`nixos/config/macos-user.nix` sets
`users.users.<name>.shell = pkgs.fish`, `programs.fish.enable = true`, and
`environment.shells = [ pkgs.fish ]` so `/etc/shells` accepts it). Home
Manager installs fish, starship, zoxide and the shell tools
(`home-manager/shell/`). `nix-darwin/config/homebrew.nix` keeps Homebrew for
GUI apps only; its `cleanup = "uninstall"` removes brews that the file does
not list, so a tool that Homebrew used to provide needs a Nix package and a
place in the user environment instead.

1. Install Nix on the Mac with the standard multi-user installer. nix-darwin
   does not support a single-user installation or Determinate Nix without
   `nix.enable = false`.
2. Activate:

   ```sh
   sudo darwin-rebuild switch --flake .#M4-Pro
   ```

   A Mac without `darwin-rebuild` yet builds it from nix-darwin:
   `nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake
   .#M4-Pro`.
3. To check a change without activating it, run `darwin-rebuild build` with
   the same arguments. The flake reads the Git tree, so `git add` a new file
   first.

`darwin-rebuild` needs the `hosts` of this repository to be public, or the Mac
to hold credentials for it.

### Home Manager

A macOS host sets `home-manager.users.<name>` itself, as the NixOS hosts do,
and imports `inputs.home-manager.darwinModules.home-manager`. Home Manager
takes the user and the home directory from the system user, so the host sets
`users.users.<name>.home` from its `identity.nix`. `hosts/M4-Pro/` includes
Home Manager this way.

`home-manager.useGlobalPkgs` is left off, so a Home Manager module can set
`nixpkgs.config` and `nixpkgs.overlays` and build with its own nixpkgs; with
the option on, Home Manager uses the system's pkgs but those options are
disabled. A host with no such settings may turn it on instead, which saves an
evaluation and uses the system's pkgs. `hosts/M4-Pro/home.nix` sets
`home.enableNixpkgsReleaseCheck = false` because this repository's nixpkgs is
a different release from the one nix-darwin uses.

## AI tools

`home-manager/ai-tools/` installs two agents, `dsh` and `pi`, with their
supporting tools, and `home-manager/advanced.nix` imports it. `hosts/M4-Pro/`
uses `advanced.nix`, so the M4-Pro user environment includes them.

- `dsh` is the Shiguredo fork of DeepSeek Harness
  (`github:shiguredo/deepseek-harness`, `shiguredo` branch). It is built by
  `github:wtnqk/dsh-shiguredo-nixpkgs`, which pins the fork commit, its pnpm
  store, and the official Node. The upstream npm release that `nixpkgs` and
  `llm-agents` package is a different program and is not used.
- `pi` is Home Manager's `programs.pi-coding-agent` (nixpkgs'
  `pi-coding-agent`), configured with Ollama Cloud's
  `deepseek-v4.1-flash:1214` as its default model.

The instructions and skills the agents read come from wtnqk's generated
`ai-prompts` branch (`github:wtnqk/ai-prompts/generated`): a fork of
takeokunn's `ai-prompts` whose `src/` has wtnqk's GitHub owners (`wtnqk`) and
git rules instead of jj, gbrain and aitools. That repository's CI builds the
branch from `src/` with prompt-generator on every push to `develop`.
`dsh/AGENTS.md` is copied to `~/.dsh/AGENTS.md`, `pi/AGENTS.md` is pi's
`context` (`~/.pi/agent/AGENTS.md`), and the `dsh/skills` skills are
installed by `agent-skills-nix` into `~/.dsh/skills` and (pi's built-in
target) `~/.pi/agent/skills`. The hooks under
`home-manager/ai-tools/ai-prompts/hooks/` are copied into this repository
(git guard, evaluator guard, `rules.toml`, prose hooks); the long-run
templates and statusline stay there too. `shared/default.nix` lists
`trustedGithubOwners` and the token variables removed from the tools.

`dsh` mounts dsh's built-in Claude Code hook bridge through
`~/.dsh/cordis.patch.yml`, with `dsh/guard-adapter.sh` translating its events;
the git guard and evaluator guard run on dsh's tool calls. The same patch
adds the MCP servers (`context7` from `mcp-servers-nix`, `ast-grep` and
`open-design` from takeokunn's `nur-packages`) and sets the default model to
Ollama Cloud's `deepseek-v4.1-flash:1214` (the provider's key is read from
`OLLAMA_CLOUD_API_KEY`). pi's model is set the same way in
`~/.pi/agent/models.json`, with the key read from `OLLAMA_CLOUD_API_KEY`.

The supporting tools are `cpuslot` (CPU-slot limiting for parallel agent
runs) and `qa-tools` (`qa-findings`, `prose-lint`, `qa-mermaid-check`,
`pr-shot-box`), both from takeokunn. The hook suites are run by
`checks.ai-hooks`, on both platforms.

Not included: Claude Code and Codex (this environment uses only dsh and pi);
takeokunn's per-account `cordis.patch.yml` compaction and subagent routing
settings; and gbrain (needs a brain data directory and Ollama models the Mac
does not have). `dsh-shiguredo`, `ai-prompts`, `mcp-servers-nix`,
`agent-skills` and `nur-packages` are flake inputs that `hosts/M4-Pro/`
passes to the modules through `home-manager.extraSpecialArgs`. A NixOS host
that imports `nixosModules.home-manager` and uses these modules needs the same
arguments in `hosts/home-manager.nix`.

## Using the modules from another flake

A machine whose configuration must not be published is defined in another
flake that takes this repository as an input. Each exported
module imports the upstream modules it needs (NixOS-WSL, Home Manager,
sops-nix), so the host needs no `specialArgs`. The host provides the rest:

- the `identity` module argument: `username` and `sshAuthorizedKeys`;
- `nixpkgs.hostPlatform` and `system.stateVersion`;
- `home-manager.users.<name>`.

Build the host with this repository's nixpkgs (`base.inputs.nixpkgs`). The Nix
module points `NIX_PATH` at the nixpkgs of the host's own `pkgs`, so a host
built from another nixpkgs still resolves `<nixpkgs>` to its own system.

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

A macOS host is defined the same way, from `base.darwinModules.default` and
nix-darwin in the private flake, which is also where it can name the home
directory for Home Manager.

Renaming an exported module, or making one depend on `specialArgs` or on a new
module argument, breaks such flakes.
