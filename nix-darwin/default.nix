{ ... }:
{
  imports = [
    ../nixos/config/nix.nix
    ../nixos/config/macos-user.nix
    ./config/applications.nix
    ./config/homebrew.nix
    ./config/system.nix
    ./config/networking.nix
  ];
}
