# The user of a macOS host. nix-darwin leaves `users.users.<name>.home` null
# for a user it did not create, and Home Manager takes its home directory from
# that option, so the host sets it from its identity.
{ identity, pkgs, ... }:
{
  system.primaryUser = identity.username;

  # The login shell is Nix fish; /etc/shells gets it so chsh accepts it.
  environment.shells = [ pkgs.fish ];
  programs.fish.enable = true;

  # nix-darwin updates the login shell only for users in knownUsers, and the
  # UID it records for a known user must match the account's. The primary user
  # already exists with UID 501; setting uid makes nix-darwin manage it.
  users.knownUsers = [ identity.username ];
  users.users.${identity.username} = {
    uid = 501;
    shell = pkgs.fish;
    home = identity.homeDirectory;
  };
}
