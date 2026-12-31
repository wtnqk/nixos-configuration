# VCS area, basic set.
{ pkgs, ... }:
{
  programs.git = {
    enable = true;
    settings.user = {
      name = "wtnqk";
      email = "wtnqk@example.com";
    };
  };

  home.packages = with pkgs; [
    gh
    ghq
    jujutsu
  ];
}
