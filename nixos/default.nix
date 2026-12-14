# Settings every NixOS host shares. Platform modules such as config/wsl.nix are
# exported separately as nixosModules.<platform>.
{ inputs }:
{
  imports = [
    inputs.sops-nix.nixosModules.sops
    (import ./config/nix.nix { inherit inputs; })
    ./config/ssh.nix
    ./config/users.nix
    ./config/secrets.nix
  ];
}
