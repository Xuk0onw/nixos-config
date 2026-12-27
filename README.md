# Xjle’s NixOS configuration

This flake configures two machines and the Home Manager environment for `xjle`. Both default to KDE Plasma 6 and also have Niri and Umbriel configurations.

| Flake target | Hostname | Hardware and kernel | Host-specific tools |
| --- | --- | --- | --- |
| `desktop` | `nixos` | AMD + NVIDIA, Zen kernel | Kitty, Rofi, OpenCode, CUDA-enabled Ollama |
| `thinkpad` | `thinkpad` | Intel, XanMod kernel | Foot, Fuzzel, Firefox |

## Check and apply a change

From `/etc/nixos`, choose the flake target for the machine. The desktop’s target is `desktop` even though its hostname is `nixos`. The examples below use `desktop`; substitute `thinkpad` on the laptop.

```sh
# Evaluate the system configuration without building or activating it.
nix eval --raw .#nixosConfigurations.desktop.config.system.build.toplevel.drvPath

# Build and activate the configuration when ready.
sudo nixos-rebuild switch --flake .#desktop
```

Home Manager runs as a NixOS module, so the same rebuild applies user settings and dotfiles. From the repo root, the Fish alias `nrs` runs the switch command for the current machine.

## Where to make changes

| Path | What belongs here |
| --- | --- |
| [`flake.nix`](flake.nix) | Entry point: loads pinned inputs and imports the module tree. |
| [`modules/hosts/<host>/`](modules/hosts/) | Everything host-specific: `default.nix` (flake output), `system.nix`, `home.nix`, `hardware.nix` (generated device import). |
| [`modules/nixos/`](modules/nixos/) | Shared system aspects grouped by `core/`, `hardware/`, `services/`, `programs/`. Start with `common.nix` for both hosts. |
| [`modules/home/`](modules/home/) | Home Manager settings (`apps/`, `shell/`, `session/`, `services/`). `common.nix` collects shared settings; `modules/hosts/<host>/home.nix` selects machine-specific apps and sessions. |
| [`modules/home/config/`](modules/home/config/) | Dotfile sources installed by Home Manager. Edit them here and rebuild. |
| [`devices/`](devices/) | Generated hardware configurations for the two machines. |

The flake uses `import-tree` to discover modules. To add a system feature, define it under `flake.modules.nixos` and include its name in the shared or host-specific import list. User features follow the same pattern under `flake.modules.homeManager`. Stage new module files with `git add` so the Git-backed flake can see them.

## Update dependencies

Inputs are managed by `tack`. Edit [`.tack/pins.toml`](.tack/pins.toml) to change an input source. Run `tack update` to refresh all pins, or `tack update <name>` to refresh an existing pin. ⚠️ `tack update <name>` also rewrites **every other pin** to upstream HEAD and destroys uncommitted `pins.lock.json` edits — copy the lock first, restore it afterwards, and insert only the intended pin's entry. Prefer `tack add` for brand-new pins. Review the generated [`.tack/pins.lock.json`](.tack/pins.lock.json) diff before rebuilding, especially when adding a pin.
test
