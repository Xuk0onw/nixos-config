{ config, inputs, ... }:

{
  flake.modules.homeManager.desktop = { pkgs, ... }: {
    imports = with config.flake.modules.homeManager; [
      niri-desktop
      umbriel-desktop
      kitty
      rofi
      opencode
      # inir # disabled: qs-rs build fails on missing libva (upstream packaging bug)
      yazi-desktop
    ];

    # Steam uses the default cursor theme even when XCURSOR_THEME is set.
    home.file.".icons/default/index.theme".text = ''
      [Icon Theme]
      Inherits=Bibata-Modern-Classic
    '';

    home.packages = [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2-desktop
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.hermes-desktop
      inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.skwd-wall.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.wineWow64Packages.stable
      pkgs.wdisplays
      pkgs.winetricks
      pkgs.lutris
      pkgs.kitty
      pkgs.discord
      pkgs.winboat
    ];

    programs.fish.shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake .#desktop";
      opencode = "opencode2";
    };
  };
}
