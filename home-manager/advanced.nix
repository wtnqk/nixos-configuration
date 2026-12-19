# Advanced user environment; hosts may import this instead of basic.nix.
{ ... }:
{
  imports = [
    ./basic.nix
    ./shell/advanced.nix
    ./vcs/advanced.nix
    ./editor/advanced.nix
    ./development/advanced.nix
    ./security/advanced.nix
    ./ai-tools
  ];
}
