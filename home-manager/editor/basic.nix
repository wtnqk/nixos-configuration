# Editor area, basic set.
{ pkgs, ... }:
{
  programs.vim.enable = true;

  home.packages = with pkgs; [
    neovim
  ];
}
