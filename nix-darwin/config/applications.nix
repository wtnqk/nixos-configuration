# GUI apps installed from Nix. nix-darwin links the apps of
# environment.systemPackages into /Applications/Nix Apps at activation.
{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.google-chrome
  ];
}
