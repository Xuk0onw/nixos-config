{
  flake.modules.nixos.vm = {
    virtualisation.virtualbox.host = {
      enable = true;
      # nixpkgs' virtualbox kernel-module override is broken on this pin;
      # KVM mode skips it (and host-only networking, which KVM does not support).
      enableKvm = true;
      addNetworkInterface = false;
    };
    users.users.xjle.extraGroups = [ "vboxusers" ];
  };
}
