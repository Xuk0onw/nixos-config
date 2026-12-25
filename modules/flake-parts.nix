{ config, inputs, ... }:

{
  debug = true;

  systems = [ "x86_64-linux" ];

  flake.schemas = inputs.flake-schemas.exportedSchemas;

  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
  ];

  perSystem =
    perSystemArgs@{ pkgs, system, ... }:
    {
      _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};

      checks = builtins.mapAttrs (
        name: host: pkgs.writeText "eval-${name}" host.config.system.build.toplevel.drvPath
      ) config.flake.nixosConfigurations;

      treefmt = {
        flakeCheck = true;
        flakeFormatter = true;
        projectRootFile = "flake.nix";
        settings.excludes = [
          "devices/*.nix"
          # mdformat rewrites the YAML metadata OpenCode uses to load this skill.
          "modules/home/config/opencode/skills/git-workflow/SKILL.md"
        ];
        programs.nixfmt.enable = true;
        programs.jsonfmt.enable = true;
        programs.mdformat.enable = true;
        programs.taplo.enable = true;
      };

      pre-commit.settings.hooks.treefmt.enable = true;

      devshells.default = {
        bash.interactive = perSystemArgs.config.pre-commit.shellHook;
        packages = [
          pkgs.php
          pkgs.php.packages.composer
          pkgs.nodejs
          pkgs.laravel
        ]
        ++ perSystemArgs.config.pre-commit.settings.enabledPackages;
      };
    };
}
