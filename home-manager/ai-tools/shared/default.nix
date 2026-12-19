# Shared settings for the AI tools (dsh, pi). The rules an agent reads come
# from one text so both tools get the same instructions.
_: rec {
  # Environment variables removed from the tool processes the agents spawn, so
  # a token in the launching shell does not reach them.
  agentScrubbedEnvNames = [
    "NIX_CONFIG"
    "GH_TOKEN"
    "GITHUB_TOKEN"
    "GH_ENTERPRISE_TOKEN"
    "GITHUB_ENTERPRISE_TOKEN"
  ];

  # The rules dsh and pi read. Based on the hard rules of takeokunn's
  # ai-prompts, with the personal repositories and jj-only workflow dropped:
  # these apply to anyone's repositories.
  agentsRules = ''
    ## environment_facts

    Bash and the Codex shell run zsh; use `bash -c` only for Bash syntax.
    Inspect overriding CLI identity variables without printing values.

    Concurrent sessions may share the working copy and the nix store: preserve
    others' edits. Stop only processes you started.

    ## hard_rules

    Ask before a release, a deploy, a force push to a shared branch, deleting
    others' work or data, or moving a shared working copy.

    Commit and push only after the change is verified, unless the task says
    otherwise. Never rewrite others' changes.

    Fix code, not checks: bypass flags, loosened checks, broad auto-fixes, and
    edits to tested artifacts hide defects.

    Omit company/client names, hostnames, and home paths from commits and
    pushes. Refer to secrets (keys, tokens, passwords, cookies, credential
    URLs/headers) only by variable or store name, redact output, and exclude
    `~/.ssh`, `~/.gnupg`, and key files from commands.

    Edit only inside the project root or the assigned workspace. Change
    configuration only when asked.
  '';
}
