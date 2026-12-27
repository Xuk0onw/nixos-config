{ inputs, lib, ... }:

{
  flake.modules.homeManager.inir =
    {
      config,
      options,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.inir.homeModules.default ];

      programs.inir = {
        enable = true;
        niriConfig.seed = false;

        # Use the already-installed btop in iNiR's runtime dependencies instead of Mission Center.
        # Upstream bug: qs-rs lists libva in appendRunpaths but not buildInputs, so autoPatchelf
        # cannot find libva.so.2/libva-drm.so.2 at build time; add it for qs-rs only.
        package = options.programs.inir.package.default.override {
          pkgs = pkgs // {
            mission-center = config.programs.btop.package;
            stdenv = pkgs.stdenv // {
              mkDerivation =
                args:
                pkgs.stdenv.mkDerivation (
                  args
                  // {
                    buildInputs =
                      (args.buildInputs or [ ])
                      ++ lib.optional (lib.hasPrefix "qs-rs" (args.pname or "")) (lib.getLib pkgs.libva);
                  }
                );
            };
          };
        };
      };

      # Keep iNiR's doctor from replacing Home Manager's .bashrc symlink.
      programs.bash.initExtra = ''
        # iNiR environment
        # Terminal colors (Material You from the wallpaper) and the prompt only where someone types: ssh commands, scp and
        # scripts that read this file get clean output
        case $- in *i*)
          if [ -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt ]; then
            cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
          fi
          # Starship prompt (fish is wired via config.fish; bash needs its own init)
          if command -v starship >/dev/null 2>&1; then
            eval "$(starship init bash)"
          fi
          ;;
        esac
        # end iNiR
      '';

      # DMS also pulls upstream quickshell; share iNiR's patched build so bin/qs does not collide
      programs.quickshell.package = lib.mkForce config.programs.inir.package.passthru.quickshell;

      # upstream home module hardcodes niri.service; iNiR belongs to the Umbriel session here
      systemd.user.services.inir = {
        Unit.PartOf = lib.mkForce [ "umbriel.service" ];
        Unit.After = lib.mkForce [ "umbriel.service" ];
        Install.WantedBy = lib.mkForce [ "umbriel.service" ];
      };
    };
}
