{
  flake.modules.nixos.vm = { pkgs, ... }: {
    environment.systemPackages = [ (pkgs.virtualbox) ];
  };
}
