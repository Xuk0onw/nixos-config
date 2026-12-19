{ inputs, ... }:

{
  flake.modules.homeManager.nix-auth = { pkgs, ... }: {
    home.packages = [
      inputs.nix-auth.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
