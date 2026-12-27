{ ... }:

{
  flake.modules.homeManager.fastfetch =
    { pkgs, ... }:
    let
      border = text: {
        type = "custom";
        format = "{#90}${text}{#}";
      };
      bottom = border "└──────────────────────────────────────────────────────────┘";
    in
    {
      programs.fastfetch = {
        enable = true;
        package = pkgs.writeShellScriptBin "fastfetch" ''
          scheme="$HOME/.cache/skwd-wall-v2/scheme.json"
          if [ -r "$scheme" ] && ${pkgs.jq}/bin/jq -e '.base16 and (.is_dark_mode != false)' "$scheme" >/dev/null 2>&1; then
            keys="$(${pkgs.jq}/bin/jq -r '.base16.base0D' "$scheme")"
            title="$(${pkgs.jq}/bin/jq -r '.base16.base0E' "$scheme")"
            output="$(${pkgs.jq}/bin/jq -r '.base16.base05' "$scheme")"
            exec ${pkgs.fastfetch}/bin/fastfetch \
              --color-keys "$keys" \
              --color-title "$title" \
              --color-output "$output" \
              --logo-color-1 "$title" \
              --logo-color-2 "$keys" \
              --logo-color-3 "$title" \
              --logo-color-4 "$keys" \
              --logo-color-5 "$title" \
              --logo-color-6 "$keys" \
              "$@"
          fi
          exec ${pkgs.fastfetch}/bin/fastfetch "$@"
        '';

        settings = {
          logo = {
            source = "NixOS2";
            padding = {
              top = 5;
              left = 1;
              right = 2;
            };
          };

          display = {
            separator = ": ";
          };

          modules = [
            (border "┌──────────────────────── Hardware ────────────────────────┐")
            {
              type = "host";
              key = "{#92}󰌢  PC          ";
            }
            {
              type = "cpu";
              key = "{#92}│ ├󰻠 CPU       ";
            }
            {
              type = "gpu";
              key = "{#92}│ ├󰢮 GPU       ";
            }
            {
              type = "memory";
              key = "{#92}│ ├󰍛 Memory    ";
            }
            {
              type = "disk";
              key = "{#92}└ └󰋊 Disk (/)  ";
              folders = "/";
            }
            bottom
            "break"
            (border "┌──────────────────────── Software ────────────────────────┐")
            {
              type = "os";
              key = "{#93}  OS          ";
            }
            {
              type = "kernel";
              key = "{#93}│ ├󰒋 Kernel    ";
            }
            {
              type = "packages";
              key = "{#93}│ ├󰏖 Packages  ";
              format = "{all}";
            }
            {
              type = "shell";
              key = "{#93}└ └󰞷 Shell     ";
            }
            "break"
            {
              type = "title";
              format = "{#1;94}  User        {#}: {user-name-colored}";
            }
            {
              type = "de";
              key = "{#94}│ ├󰧨 DE        ";
            }
            {
              type = "wm";
              key = "{#94}│ ├󱂬 WM        ";
            }
            {
              type = "wmtheme";
              key = "{#94}│ ├󰉼 Theme     ";
            }
            {
              type = "terminalfont";
              key = "{#94}│ ├󰛖 Font      ";
            }
            {
              type = "display";
              key = "{#94}└ └󰹑 Display   ";
            }
            bottom
            "break"
            (border "┌──────────────────── Uptime / Age / DT ───────────────────┐")
            {
              type = "uptime";
              key = "{#95}  ❯  Uptime    ";
            }
            {
              type = "command";
              key = "{#95}  ❯  OS Age    ";
              text = ''
                birth_install=$(stat -c %W /)
                current=$(date +%s)
                echo "$(( (current - birth_install) / 86400 )) days"
              '';
            }
            {
              type = "datetime";
              key = "{#95}  ❯  DateTime  ";
            }
            {
              type = "battery";
              key = "{#95}  ❯  Battery   ";
            }
            bottom
            {
              type = "command";
              key = " ";
              text = ''
                if [ -n "$NO_COLOR" ]; then
                  printf '● ● ● ● ● ● ● ●'
                  exit
                fi
                ${pkgs.jq}/bin/jq -er '
                  def byte:
                    ascii_downcase | split("") |
                    map(. as $digit | "0123456789abcdef" | index($digit)) |
                    .[0] * 16 + .[1];
                  select(.is_dark_mode != false) | .base16 |
                  [.["base0" + ("0123456789ABCDEF" | split("")[])]] |
                  select(all(.[]; test("^#[0-9a-fA-F]{6}$"))) |
                  map("\u001b[38;2;\(.[1:3]|byte);\(.[3:5]|byte);\(.[5:7]|byte)m●") |
                  join(" ") + "\u001b[0m"
                ' "$HOME/.cache/skwd-wall-v2/scheme.json" 2>/dev/null ||
                  printf '\033[30m● \033[31m● \033[32m● \033[33m● \033[34m● \033[35m● \033[36m● \033[37m●\033[0m'
              '';
            }
          ];
        };

      };
    };
}
