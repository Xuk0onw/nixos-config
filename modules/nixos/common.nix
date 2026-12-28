{ config, inputs, ... }:

{
  flake.modules.nixos.common = {
    imports =
      (with config.flake.modules.nixos; [
        boot
        variables
        programs
        services
        kde
        users
        docker
        bluetooth
        font
        network
        optimisation
        audio
        binary-caches
        git
        settings
        home-manager
      ])
      ++ [
        inputs.qylock.nixosModules.default
        inputs.nix-index-database.nixosModules.default
      ];
  };
}
