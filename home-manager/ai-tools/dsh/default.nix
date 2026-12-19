{
  dsh-shiguredo,
  pkgs,
  lib,
  ...
}:
let
  shared = import ../shared { inherit lib; };
in
{
  # dsh comes from the Shiguredo fork's Nix packaging, not from nixpkgs or
  # llm-agents, which package the upstream npm release.
  home.packages = [
    dsh-shiguredo.packages.${pkgs.stdenv.hostPlatform.system}.dsh
  ];

  # dsh reads the user-global instructions from $DSH_HOME/AGENTS.md (the
  # default home is ~/.dsh).
  home.file.".dsh/AGENTS.md".text = shared.agentsRules;
}
