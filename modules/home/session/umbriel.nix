{ inputs, ... }:

let
  mkUmbriel =
    {
      terminal,
      scale,
      desktopBinds,
    }:
    { ... }:

    {
      imports = [
        inputs.umbriel.homeModules.default
      ];

      programs.umbriel = {
        enable = true;
        settings = ../config/umbriel/config.toml;
      };

      # iNiR's user-owned settings file; the 10-80 files and noctalia.toml stay runtime-managed
      xdg.configFile."umbriel/config.d/90-user-extra.toml".text =
        builtins.replaceStrings
          [
            "@TERMINAL@"
            "1.0 #@SCALE@"
            "#@QUICKSHELL_BIND@"
            "#@ROFI_BIND@"
            "#@DESKTOP_APP_BINDS@"
            "#@SCREENSHOT_BIND@"
          ]
          [
            terminal
            (toString scale)
            (if desktopBinds then ''"Ctrl+Space" = "spawn qs ipc call launcher open"'' else "")
            (
              if desktopBinds then
                ''"Mod+D" = "spawn sh -c 'pkill -x rofi || ~/.config/rofi/launchers/type-6/launcher.sh'"''
              else
                ""
            )
            (
              if desktopBinds then
                ''
                  "Mod+Shift+W" = "spawn helium"
                  "Mod+S" = "spawn steam"''
              else
                ""
            )
            (
              if desktopBinds then
                ''"Mod+Shift+S" = "spawn inir region screenshot"''
              else
                ''"Mod+Shift+S" = "spawn sh -c 'mkdir -p ~/Pictures/Screenshots; grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png'"''
            )
          ]
          (builtins.readFile ../config/umbriel/90-user-extra.toml);
    };
in
{
  flake.modules.homeManager.umbriel-desktop = mkUmbriel {
    terminal = "kitty";
    scale = 1.25;
    desktopBinds = true;
  };

  flake.modules.homeManager.umbriel-thinkpad = mkUmbriel {
    terminal = "foot";
    scale = 1.0;
    desktopBinds = false;
  };
}
