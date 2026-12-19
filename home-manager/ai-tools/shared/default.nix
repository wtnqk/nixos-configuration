# Shared settings for the AI tools (dsh, pi).
_: rec {
  # GitHub owners whose repositories the agents treat as the user's own.
  trustedGithubOwners = [
    "wtnqk"
  ];

  # Environment variables removed from the tool processes the agents spawn, so
  # a token in the launching shell does not reach them.
  agentScrubbedEnvNames = [
    "NIX_CONFIG"
    "GH_TOKEN"
    "GITHUB_TOKEN"
    "GH_ENTERPRISE_TOKEN"
    "GITHUB_ENTERPRISE_TOKEN"
  ];
}
