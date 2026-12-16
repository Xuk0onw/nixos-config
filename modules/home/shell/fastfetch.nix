{ ... }:

{
  flake.modules.homeManager.fastfetch = { pkgs, ... }:


  {
  programs.fastfetch = {
  enable = true;
  package = pkgs.writeShellScriptBin "fastfetch" ''
    scheme="$HOME/.cache/skwd-wall-v2/scheme.json"
    if [ -r "$scheme" ] && ${pkgs.jq}/bin/jq -e '.base16 and (.is_dark_mode != false)' "$scheme" >/dev/null 2>&1; then
      keys="$(${pkgs.jq}/bin/jq -r '.base16.base0D' "$scheme")"
      title="$(${pkgs.jq}/bin/jq -r '.base16.base0E' "$scheme")"
      separator="$(${pkgs.jq}/bin/jq -r '.base16.base03' "$scheme")"
      output="$(${pkgs.jq}/bin/jq -r '.base16.base05' "$scheme")"
      exec ${pkgs.fastfetch}/bin/fastfetch \
        --color-keys "$keys" \
        --color-title "$title" \
        --color-separator "$separator" \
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
        source = "";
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
        format = "{#title}╭───────────── {#}{user-name-colored}";
      }
      {
        type = "custom";
        format = "{#title}│ {#}System Information";
      }
      {
        type = "os";
        key = "{#separator}│  {#keys}󰍹 OS";
      }
      {
        type = "command";
        key = "{#separator}│  {#keys}󱦟 OS Age";
        text = ''
          birth_install=$(stat -c %W /)
          current=$(date +%s)
          echo "$(( (current - birth_install) / 86400 )) days"
        '';
      }
      {
        type = "kernel";
        key = "{#separator}│  {#keys}󰒋 Kernel";
      }
      {
        type = "uptime";
        key = "{#separator}│  {#keys}󰅐 Uptime";
      }
      {
        type = "packages";
        key = "{#separator}│  {#keys}󰏖 Packages";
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
        key = "{#separator}│  {#keys}󰧨 DE";
      }
      {
        type = "wm";
        key = "{#separator}│  {#keys}󱂬 WM";
      }
      {
        type = "wmtheme";
        key = "{#separator}│  {#keys}󰉼 Theme";
      }
      {
        type = "display";
        key = "{#separator}│  {#keys}󰹑 Resolution";
      }
      {
        type = "shell";
        key = "{#separator}│  {#keys}󰞷 Shell";
      }
      {
        type = "terminalfont";
        key = "{#separator}│  {#keys}󰛖 Font";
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
        key = "{#separator}│  {#keys}󰻠 CPU";
      }
      {
        type = "gpu";
        key = "{#separator}│  {#keys}󰢮 GPU";
      }
      {
        type = "memory";
        key = "{#separator}│  {#keys}󰍛 Memory";
      }
      {
        type = "disk";
        key = "{#separator}│  {#keys}󰋊 Disk (/)";
        folders = "/";
      }
      {
        type = "custom";
        format = "{#title}│{#}";
      }
      {
        type = "colors";
        key = "{#separator}│{#}";
        symbol = "circle";
      }
      {
        type = "custom";
        format = "{#title}╰───────────────────────────────╯{#}";
      }
    ];
  };

  };
  };
}
