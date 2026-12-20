{ config, inputs, ... }:

{
  systems = [ "x86_64-linux" ];

  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, system, ... }:
    {
      _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};

      checks = builtins.mapAttrs (
        name: host: pkgs.writeText "eval-${name}" host.config.system.build.toplevel.drvPath
      ) config.flake.nixosConfigurations;

      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
        programs.jsonfmt.enable = true;
        programs.mdformat.enable = true;
        programs.taplo.enable = true;
      };

      devshells.default = {
        packages = [
          pkgs.php
          pkgs.php.packages.composer
          pkgs.nodejs
          pkgs.laravel
        ];
      };
    };
}
