# Development area, basic set.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gcc
    gnumake
    nixfmt
    nil
  ];
}
