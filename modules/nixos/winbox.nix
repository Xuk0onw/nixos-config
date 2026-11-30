{ ... }:

{
  flake.modules.nixos.winbox = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.winbox ];
  };
}
