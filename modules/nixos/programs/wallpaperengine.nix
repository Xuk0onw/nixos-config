{ config, ... }:

{
  flake.modules.nixos.wallpaperengine = { pkgs, ... }: {
    imports = [ config.flake.modules.nixos.wallpaperengine-kde ];

    environment.systemPackages = with pkgs; [
      linux-wallpaperengine

      mesa
      vulkan-loader
      vulkan-tools

      mpv
      ffmpeg

      (python3.withPackages (
        ps: with ps; [
          websockets
        ]
      ))
    ];
  };
}
