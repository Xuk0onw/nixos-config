{ config, inputs, ... }:

{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    imports =
      (with config.flake.modules.nixos; [
        common
        hardware-desktop
        edgepad
        nvidia
        docker-nvidia
        games
        tablet
        cachykernel
        binary-caches-desktop
        obs
        ollama
        wallpaperengine
        # lamp # disabled
        vm
        # winbox # disabled
      ])
      ++ [
        inputs.umbriel.nixosModules.default
        inputs.mangowm.nixosModules.mango
      ];

    networking.hostName = "nixos";
    boot.kernelPackages = pkgs.linuxPackages_zen;
    boot.kernelParams = [ "amdgpu.dcdebugmask=0x10" ];

    # The internal panel is connected to AMD on this hybrid laptop.
    programs.steam.gamescopeSession.args = [
      "--prefer-vk-device"
      "1002:1114"
    ];

    environment.systemPackages = with pkgs; [
      opentabletdriver
      mangohud
      efibootmgr
      rofi
      alsa-utils
    ];

    home-manager.users.xjle.imports = [ config.flake.modules.homeManager.desktop ];
  };
}
