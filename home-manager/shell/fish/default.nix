_: {
  # The interactive shell on the Mac. The login shell is set for the host's
  # user in nix-darwin (nixos/config/macos-user.nix), and its path is added to
  # /etc/shells there.
  programs.fish.enable = true;
}
