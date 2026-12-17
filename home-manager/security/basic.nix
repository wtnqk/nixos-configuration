# Security area, basic set.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gnupg
    pinentry-curses
  ];
}
