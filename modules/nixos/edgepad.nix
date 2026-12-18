{ inputs, ... }:

{
  flake.modules.nixos.edgepad = {
    imports = [ inputs.edgepad.nixosModules.default ];

    services.edgepad.enable = true;
  };
}
