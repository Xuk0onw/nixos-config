{
  flake.modules.nixos.vm = { ... }: {
    virtualisation.virtualbox.host.enable = true;
    users.extraGroups.vboxusers.members = [ "xjle" ];
  };
}
