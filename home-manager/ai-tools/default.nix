# AI tools for the user environment: dsh (the Shiguredo fork of DeepSeek
# Harness), pi, and their supporting modules.
{ ... }:
{
  imports = [
    ./dsh
    ./pi
    ./cpuslot
    ./qa-tools
    ./agent-skills
  ];
}
