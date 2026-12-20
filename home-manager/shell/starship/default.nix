_: {
  # The prompt. Home Manager adds the fish integration to fish's conf.d, so a
  # config.fish without the starship line still gets it.
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };
}
