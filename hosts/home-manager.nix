# Home Manager wiring shared by the hosts. Each host sets
# home-manager.users.<name> itself.
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };
}
