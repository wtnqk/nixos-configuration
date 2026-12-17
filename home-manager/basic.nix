# Programs and packages every host's user environment gets. Each program has
# its own file so a host can import one without the rest of its area.
{ ... }:
{
  imports = [
    ./shell/basic.nix
    ./vcs/basic.nix
    ./editor/basic.nix
    ./development/basic.nix
    ./security/basic.nix
  ];

  home.stateVersion = "26.11";
  home.preferXdgDirectories = true;
}
