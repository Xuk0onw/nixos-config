{ ... }:

{
  flake.modules.homeManager.btop = { pkgs, ... }: {

    programs.btop = {
      enable = true;
      settings = {
        vim_keys = true;
        color_theme = "skwd-wall";
        theme_background = false;
      };
    };

    systemd.user.paths.btop-theme = {
      Unit.Description = "Watch the skwd-wall palette for btop";
      Path.PathChanged = "%h/.cache/skwd-wall-v2/scheme.json";
      Install.WantedBy = [ "default.target" ];
    };

    systemd.user.services.btop-theme = {
      Unit.Description = "Apply the skwd-wall palette to btop";
      Install.WantedBy = [ "default.target" ];
      Service = {
        Type = "oneshot";
        ExecStart = toString (
          pkgs.writeShellScript "btop-theme" ''
            set -eu
            PATH=${pkgs.coreutils}/bin
            scheme="$HOME/.cache/skwd-wall-v2/scheme.json"
            theme="''${XDG_CONFIG_HOME:-$HOME/.config}/btop/themes/skwd-wall.theme"
            fallback=${../config/btop/catppuccin_mocha.theme}
            mkdir -p "$(dirname "$theme")"
            tmp=$(mktemp "$theme.XXXXXX")
            trap 'rm -f "$tmp"' EXIT

            if [ ! -r "$scheme" ] || ! ${pkgs.jq}/bin/jq -er -f ${../config/btop/skwd-wall.jq} "$scheme" > "$tmp"; then
              cat "$fallback" > "$tmp"
            fi
            mv -f "$tmp" "$theme"
            ${pkgs.procps}/bin/pkill -USR2 -u "$UID" -x btop || [ "$?" = 1 ]
          ''
        );
      };
    };
  };

}
