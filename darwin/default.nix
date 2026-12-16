# Settings every macOS host shares. Only modules that hold nothing
# NixOS-specific belong here: the OpenSSH server module, sops-nix, and the
# Home Manager wiring differ on Darwin and stay in nixos/ and hosts/.
{
  imports = [
    ../nixos/config/nix.nix
    ../nixos/config/macos-user.nix
  ];
}
