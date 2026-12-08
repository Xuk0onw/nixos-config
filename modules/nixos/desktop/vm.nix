{
  flake.modules.nixos.vm = { ... }: {
    virtualisation.virtualbox.host.enable = true;
    # shortcut: KVM mode avoids an unsupported virtualbox.override arg in the pinned nixpkgs; drop once fixed upstream
    virtualisation.virtualbox.host.enableKvm = false;
    virtualisation.virtualbox.host.addNetworkInterface = true;
    users.extraGroups.vboxusers.members = [ "xjle" ];
  };
}
