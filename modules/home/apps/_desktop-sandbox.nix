{
  pkgs,
  lib,
  opencode2,
  desktop,
}:
let
  # A fresh profile can stall fetching global plugins. Keep the same permission rules.
  settings = builtins.fromJSON (
    lib.concatStringsSep "\n" (
      builtins.filter (line: builtins.match "[[:space:]]*//.*" line == null) (
        lib.splitString "\n" (builtins.readFile ../config/opencode/opencode.jsonc)
      )
    )
  );
  config = pkgs.writeText "sandbox-opencode.json" (
    builtins.toJSON (
      removeAttrs settings [
        "plugins"
        "compaction"
      ]
    )
  );
  # The downloaded Chromium engine runs through nix-ld.
  browserLibs = lib.makeLibraryPath (
    with pkgs;
    [
      glib
      nspr
      nss
      at-spi2-core
      dbus
      cups
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libgbm
      expat
      libxcb
      libxkbcommon
      cairo
      pango
      udev
      alsa-lib
    ]
  );
  start = pkgs.writeShellScript "start-sandbox-desktop" ''
    set -eu
    chmod 700 "$XDG_RUNTIME_DIR"
    # Use a private service registration and fail before opening Desktop on a port conflict.
    ${opencode2}/bin/opencode2 service set port "$((50000 + RANDOM % 10000))"
    ${opencode2}/bin/opencode2 service start
    exec ${desktop}/bin/opencode2-desktop --directory "$PWD"
  '';
in
pkgs.writeShellScriptBin "opencode-sandbox-desktop" ''
  set -eu
  project=$(pwd -P)
  case "$project/" in
    /|/home/|"$HOME/"|"$HOME/.ssh/"*|"$HOME/.config/"*|"$HOME/.local/"|/etc/|/tmp/)
      echo "Launch from a project directory." >&2
      exit 1 ;;
  esac
  socket="$XDG_RUNTIME_DIR/''${WAYLAND_DISPLAY:?Requires Wayland}"
  engine="$HOME/.local/state/co.anomaly.opencode/browser-engine"
  mounts=()
  # Keep the engine lock and the browser profile private.
  for path in "$engine"/[0-9]* "$engine/cef" "$HOME/.config/opencode"/{AGENTS.md,skills,commands}; do
    if [[ -e "$path" ]]; then mounts+=(--ro-bind "$path" "$path"); fi
  done
  exec ${pkgs.bubblewrap}/bin/bwrap \
    --unshare-pid --new-session --die-with-parent --clearenv \
    --ro-bind /nix/store /nix/store --ro-bind /run/current-system/sw /run/current-system/sw \
    --ro-bind /usr /usr --symlink usr/bin /bin --ro-bind /run/systemd/resolve /run/systemd/resolve \
    --ro-bind /lib64 /lib64 --setenv NIX_LD "$NIX_LD" \
    --setenv NIX_LD_LIBRARY_PATH "$NIX_LD_LIBRARY_PATH:${browserLibs}" \
    --ro-bind /run/opengl-driver /run/opengl-driver \
    --setenv VK_DRIVER_FILES /run/opengl-driver/share/vulkan/icd.d/lvp_icd.x86_64.json \
    --ro-bind /etc /etc --tmpfs /etc/nixos --proc /proc --dev /dev --tmpfs /tmp --tmpfs /dev/shm \
    --tmpfs "$HOME" --dir "$XDG_RUNTIME_DIR" --ro-bind "$socket" "$socket" \
    --ro-bind ${config} "$HOME/.config/opencode/opencode.json" \
    --setenv XDG_RUNTIME_DIR "$XDG_RUNTIME_DIR" --setenv WAYLAND_DISPLAY "$WAYLAND_DISPLAY" \
    --setenv HOME "$HOME" --setenv USER "$USER" --setenv PATH "$PATH" --setenv LANG en_US.UTF-8 \
    "''${mounts[@]}" --bind "$project" "$project" --chdir "$project" ${start}
''
