# Skills for the agents (dsh and pi), from the ai-prompts generated branch.
# The dsh and pi skill directories hold the same skills, so one source serves
# both targets. dsh reads $DSH_HOME/skills (~/.dsh/skills) and pi reads
# $PI_CODING_AGENT_DIR/skills (~/.pi/agent/skills).
{
  ai-prompts,
  ...
}:
{
  programs.agent-skills.enable = true;

  programs.agent-skills.sources.custom = {
    path = ai-prompts;
    subdir = "dsh/skills";
    filter.maxDepth = 1;
  };

  programs.agent-skills.skills.enableAll = [ "custom" ];

  # dsh reads ~/.dsh/skills; pi's built-in target uses ~/.pi/agent/skills.
  programs.agent-skills.targets.dsh = {
    enable = true;
    dest = "$HOME/.dsh/skills";
  };
  programs.agent-skills.targets.pi = {
    enable = true;
  };
}
