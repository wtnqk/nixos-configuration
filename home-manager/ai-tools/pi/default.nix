{ ai-prompts, ... }:
{
  # Pi comes from Home Manager's program module (nixpkgs' pi-coding-agent).
  # `context` writes $configDir/AGENTS.md, so it takes takeokunn's generated
  # pi instructions and is the one place that file is declared.
  programs.pi-coding-agent = {
    enable = true;
    context = "${ai-prompts}/pi/AGENTS.md";
  };
}
