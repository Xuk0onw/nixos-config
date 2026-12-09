{ inputs, ... }:

{
  systems = [ "x86_64-linux" ];

  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, ... }:
    {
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
          pkgs.composer
          pkgs.nodejs
          pkgs.laravel
        ];
      };
    };
}
