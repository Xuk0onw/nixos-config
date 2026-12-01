{
  flake.modules.nixos.vm = {
    virtualisation.virtualbox.host = {
      enable = true;
      addNetworkInterface = true;
    };
    users.users.xjle.extraGroups = [ "vboxusers" ];
  };
}
