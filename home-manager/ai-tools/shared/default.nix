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

  # MCP servers the agents get, on top of mcp-servers-nix (context7, ...).
  # ast-grep comes from takeokunn's nur-packages.
  mcpServers =
    { nurPkgs, isDarwin }:
    {
      ast-grep = {
        command = "${nurPkgs.ast-grep-mcp}/bin/ast-grep-server";
      };
    }
    // (
      if isDarwin then
        {
          open-design = {
            command = "${nurPkgs.open-design}/bin/od";
            args = [
              "mcp"
              "--daemon-url"
              "http://127.0.0.1:7456"
            ];
          };
        }
      else
        { }
    );
}
