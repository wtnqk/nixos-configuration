_: {
  # The interactive shell on the Mac. The login shell is set for the host's
  # user in nix-darwin (nixos/config/macos-user.nix), and its path is added to
  # /etc/shells there.
  programs.fish.enable = true;

  # Moved from ~/.config/fish/config.fish so Home Manager owns the file.
  # The old file is backed up on activation (home-manager.backupFileExtension).
  programs.fish.shellInit = ''
    # User tool directories (not from Homebrew except the brew bin itself).
    for d in /opt/homebrew/bin $HOME/.local/bin $HOME/.ghcup/bin $HOME/.cabal/bin
      if test -d $d
        fish_add_path --global --path $d
      end
    end
    set -gx PNPM_HOME "$HOME/Library/pnpm"
    set -gx BUN_INSTALL "$HOME/.bun"
    set -gx ZELLIJ_CONFIG_DIR ~/.config/zellij
    set -gx STARSHIP_CONFIG "$HOME/.config/starship/starship.toml"
    for d in $PNPM_HOME $BUN_INSTALL/bin $HOME/.local/opt/zig $HOME/.cargo/bin
      if test -d $d
        fish_add_path --global --path $d
      end
    end

    # OrbStack integration and opam, when installed.
    if test -r ~/.orbstack/shell/init2.fish
      source ~/.orbstack/shell/init2.fish
    end
    if test -d $HOME/.antigravity/antigravity/bin
      fish_add_path --global --path $HOME/.antigravity/antigravity/bin
    end
    if test -r $HOME/.opam/opam-init/init.fish
      source $HOME/.opam/opam-init/init.fish 2>/dev/null
    end
  '';
}
