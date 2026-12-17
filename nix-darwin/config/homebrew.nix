# macOS application set. GUI apps are installed with Homebrew; a host adds its
# own casks and brews in its own Home Manager or nix-darwin module.
_: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "uninstall";
    };
    brews = [ ];
    casks = [ ];
  };
}
