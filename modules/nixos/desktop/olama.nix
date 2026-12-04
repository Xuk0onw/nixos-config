{ ... }:

{
  flake.modules.nixos.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      # 0.40.18 is cached on cache.nixos-cuda.org, so no second nixpkgs pin.
      package = pkgs.ollama-cuda;

      environmentVariables = {
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_MAX_LOADED_MODELS = "1";
        OLLAMA_FLASH_ATTENTION = "1";
        OLLAMA_KV_CACHE_TYPE = "q8_0";
        OLLAMA_CONTEXT_LENGTH = "32768";
      };

      loadModels = [
        "gemma4:e2b"
        "gemma4:12b-it-q4_K_M"
        "qwen3.5:9b-q4_K_M"
      ];
    };
  };
}
