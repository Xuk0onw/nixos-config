{ inputs, ... }:

{
  flake.modules.nixos.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      # Pinned to the rev whose ollama-cuda 0.40.11 is on cache.nixos-cuda.org;
      # current nixpkgs' 0.40.18 fails to build (llama.cpp needs nvml.h).
      package = (import "${inputs.nixpkgs-ollama}" {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      }).ollama-cuda;

      environmentVariables = {
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_MAX_LOADED_MODELS = "1";
        OLLAMA_FLASH_ATTENTION = "1";
        OLLAMA_KV_CACHE_TYPE = "q8_0";
        OLLAMA_CONTEXT_LENGTH = "32768";
      };

      loadModels = [
        "gemma4:e2b"
        "gemma4:12b"
        "gemma4:12b-it-q4_K_M"
        "qwen3.5:9b-q4_K_M"
      ];
    };
  };
}
