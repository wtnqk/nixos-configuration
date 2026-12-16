# The user of a macOS host. nix-darwin leaves `users.users.<name>.home` null
# for a user it did not create, and Home Manager takes its home directory from
# that option, so the host sets it from its identity.
{ identity, ... }:
{
  system.primaryUser = identity.username;

  # nix-darwin sets its own default shell; pinning zsh keeps it explicit.
  users.users.${identity.username} = {
    shell = "/bin/zsh";
    home = identity.homeDirectory;
  };
}
