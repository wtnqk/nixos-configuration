# The user of a macOS host. nix-darwin leaves `users.users.<name>.home` null
# for a user it did not create, and Home Manager takes its home directory from
# that option, so the host sets it from its identity.
{ identity, pkgs, ... }:
{
  system.primaryUser = identity.username;

  # The login shell is Nix fish; /etc/shells gets it so chsh accepts it.
  environment.shells = [ pkgs.fish ];
  programs.fish.enable = true;

  users.users.${identity.username} = {
    shell = pkgs.fish;
    home = identity.homeDirectory;
  };
}
