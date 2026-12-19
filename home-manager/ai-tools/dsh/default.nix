{
  dsh-shiguredo,
  pkgs,
  lib,
  ...
}:
let
  shared = import ../shared { inherit lib; };

  # dsh comes from the Shiguredo fork's Nix packaging, not from nixpkgs or
  # llm-agents, which package the upstream npm release.
  dsh = dsh-shiguredo.packages.${pkgs.stdenv.hostPlatform.system}.dsh;

  # The session telemetry switch belongs to the process, so it sits in the
  # wrapper, and --set-default keeps an explicit caller value. The variables
  # that carry tokens are removed from the tool processes dsh spawns.
  dshWrapped = pkgs.symlinkJoin {
    name = "dsh-${dsh.version}";
    paths = [ dsh ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/dsh
      makeWrapper ${dsh}/bin/dsh $out/bin/dsh \
        --set-default DSH_TELEMETRY_DISABLED 1 \
        ${lib.concatMapStringsSep " " (
          name: "--unset ${lib.escapeShellArg name}"
        ) shared.agentScrubbedEnvNames}
    '';
  };
in
{
  home.packages = [ dshWrapped ];

  # dsh reads the user-global instructions from $DSH_HOME/AGENTS.md (the
  # default home is ~/.dsh).
  home.file.".dsh/AGENTS.md".source = ../ai-prompts/dsh/AGENTS.md;
}
