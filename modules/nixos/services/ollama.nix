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
        "qwen2.5-coder:3b"
        "ornith-1.5:9b"
        "hf.co/bartowski/granite-4.2-8b-GGUF:Q4_K_M"
      ];
    };
  };
}
