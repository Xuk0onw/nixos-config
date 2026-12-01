{
  flake.modules.nixos.vm = { pkgs, ... }: {
    # KVM backend: no VirtualBox kernel modules (the pinned nixpkgs' module
    # derivation no longer accepts the `virtualbox` override the NixOS module passes).
    environment.systemPackages = [ (pkgs.virtualbox.override { enableKvm = true; }) ];
  };
}
