# Home Manager module for a macOS host. It takes the user and the home
# directory from the system user, which the host sets from its identity.
#
# The basic user environment is imported by the host from
# ../../home-manager/basic.nix; this file holds only what is specific to the
# host.
{ identity, ... }:
{
  home.username = identity.username;
}
