{ config, ... }:

{
  flake.modules.homeManager.common = {
    imports = with config.flake.modules.homeManager; [
      user
      fish
      tmux
      btop
      nix-auth
      nixvim
      bash
      cava
      fastfetch
      yazi
      home-programs
      home-services
      gtk-qt
      kde
      noctalia
      dms
      mango
    ];
  };
}
