# Published, like everything else under hosts/. SSH keys are empty until they
# are added; see docs/operations.md.
#
# nix-darwin leaves `users.users.<name>.home` null for a user it did not
# create, and Home Manager takes its home directory from that option, so the
# host names it here. The home-path check allows /Users paths.
{
  username = "wtnqk";
  hostName = "M4-Pro";
  homeDirectory = "/Users/wtnqk";
  sshAuthorizedKeys = [ ];
}
