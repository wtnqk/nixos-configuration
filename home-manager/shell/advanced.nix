# Shell area, advanced set.
{ pkgs, ... }:
{
  imports = [ ./basic.nix ];

  home.packages = with pkgs; [
    btop
    direnv
    fzf
    jq
    ripgrep
    tmux
    unzip
    wget
  ];
}
