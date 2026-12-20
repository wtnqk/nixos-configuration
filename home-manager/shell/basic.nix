# Shell area, basic set. Programs are enabled one file each so a host can
# import a single one.
{ pkgs, ... }:
{
  imports = [
    ./bat
    ./direnv
    ./eza
    ./fd
    ./fzf
    ./fish
    ./jq
    ./ripgrep
    ./starship
    ./zoxide
  ];

  home.packages = with pkgs; [
    # Kept here so a fresh host has a shell toolset without enabling every
    # program module above.
    coreutils
    curl
    findutils
    gnugrep
    gnused
    less
    which
  ];
}
