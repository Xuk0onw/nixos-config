{ ... }:

{
  flake.modules.homeManager.fastfetch = { pkgs, ... }:
  let
    rule = "───────────────────────────────";
  in {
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
        top = 2;
        left = 1;
        right = 2;
      };
    };

    display = {
      separator = "  ";
    };

    modules = [
      {
        type = "title";
        format = "{#title}╭${rule} {#}{user-name-colored}";
      }
      {
        type = "custom";
        format = "{#title}│ {#}System Information";
      }
      {
        type = "os";
        key = "{#title}│  {#keys}󰍹 OS";
      }
      {
        type = "command";
        key = "{#title}│  {#keys}󱦟 OS Age";
        text = ''
          birth_install=$(stat -c %W /)
          current=$(date +%s)
          echo "$(( (current - birth_install) / 86400 )) days"
        '';
      }
      {
        type = "kernel";
        key = "{#title}│  {#keys}󰒋 Kernel";
      }
      {
        type = "uptime";
        key = "{#title}│  {#keys}󰅐 Uptime";
      }
      {
        type = "packages";
        key = "{#title}│  {#keys}󰏖 Packages";
        format = "{all}";
      }
      {
        type = "custom";
        format = "{#title}│{#}";
      }
      {
        type = "custom";
        format = "{#title}│ {#}Desktop Environment";
      }
      {
        type = "de";
        key = "{#title}│  {#keys}󰧨 DE";
      }
      {
        type = "wm";
        key = "{#title}│  {#keys}󱂬 WM";
      }
      {
        type = "wmtheme";
        key = "{#title}│  {#keys}󰉼 Theme";
      }
      {
        type = "display";
        key = "{#title}│  {#keys}󰹑 Resolution";
      }
      {
        type = "shell";
        key = "{#title}│  {#keys}󰞷 Shell";
      }
      {
        type = "terminalfont";
        key = "{#title}│  {#keys}󰛖 Font";
      }
      {
        type = "custom";
        format = "{#title}│{#}";
      }
      {
        type = "custom";
        format = "{#title}│ {#}Hardware Information";
      }
      {
        type = "cpu";
        key = "{#title}│  {#keys}󰻠 CPU";
      }
      {
        type = "gpu";
        key = "{#title}│  {#keys}󰢮 GPU";
      }
      {
        type = "memory";
        key = "{#title}│  {#keys}󰍛 Memory";
      }
      {
        type = "disk";
        key = "{#title}│  {#keys}󰋊 Disk (/)";
        folders = "/";
      }
      {
        type = "custom";
        format = "{#title}│{#}";
      }
      {
        type = "colors";
        key = "{#title}│{#}";
        symbol = "circle";
      }
      {
        type = "custom";
        format = "{#title}╰${rule}╯{#}";
      }
    ];
  };

  };
  };
}
