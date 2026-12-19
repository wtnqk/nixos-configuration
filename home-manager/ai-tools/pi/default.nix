{
  ai-prompts,
  ...
}:
{
  # Pi comes from Home Manager's program module (nixpkgs' pi-coding-agent).
  # `context` writes $configDir/AGENTS.md, so it takes the pi instructions
  # and is the one place that file is declared.
  programs.pi-coding-agent = {
    enable = true;
    context = "${ai-prompts}/pi/AGENTS.md";

    # Ollama Cloud as a compatible endpoint, for DeepSeek-V4.1-Flash 1214.
    # The key is read from OLLAMA_CLOUD_API_KEY at request time; pi does not
    # store it in the Nix store.
    models = {
      providers.ollama-cloud = {
        baseUrl = "https://ollama.com/v1";
        api = "openai-responses";
        apiKey = "$OLLAMA_CLOUD_API_KEY";
        models = [
          {
            id = "deepseek-v4.1-flash:1214";
            name = "DeepSeek-V4.1-Flash 1214";
            reasoning = true;
            input = [
              "text"
              "image"
            ];
            contextWindow = 1048576;
            maxTokens = 393216;
          }
        ];
      };
    };

    settings = {
      defaultProvider = "ollama-cloud";
      defaultModel = "deepseek-v4.1-flash:1214";
    };
  };
}
