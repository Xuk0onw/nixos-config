# Workarounds

Non-obvious fixes and traps in this flake. `AGENTS.md` has the full operating
rules; this is the short list of why things are the way they are.

## Pins and inputs

- `tack update <name>` rewrites every other pin to upstream HEAD and destroys
  uncommitted `pins.lock.json` edits. Add new pins with
  `tack add <name> <url> [--follows ...]` instead, and keep a copy of the lock
  before any update.
- Edit `.tack/pins.toml`; Nix reads the generated `.tack/pins.lock.json`. Keep
  both changes together. Do not hand-edit `.tack/default.nix`.
- `modules/flake-parts.nix` must keep
  `perSystem._module.args.pkgs = inputs.nixpkgs.legacyPackages.${system}`:
  tack supplies inputs outside `self.inputs`, so without it `nix develop` and
  `nix fmt` fail.
- The pinned nixpkgs has no `pkgs.composer`; use `pkgs.php.packages.composer`.

## Module wiring

- Configuration files are flake-parts modules exporting aspects
  (`flake.modules.nixos.<aspect>` / `flake.modules.homeManager.<aspect>`).
  Discovery does not enable an aspect; follow
  `modules/hosts/<host>/default.nix` -> `modules/hosts/<host>/system.nix` ->
  `modules/nixos/common.nix`.
- Import exported aspect names, not filenames.
- Stage new module files with `git add <path>` before evaluation: Git-backed
  flakes exclude untracked files.

## Caches and packages

- Binary caches must use `nix.settings.extra-substituters` /
  `extra-trusted-public-keys`. Plain `substituters` replaces the defaults and
  drops `https://cache.nixos.org`.
- `inputs.nix-index-database.nixosModules.default` replaces the `nix-index`
  wrapper; do not also add `nix-index` to `environment.systemPackages` or
  `home.packages`, or the wrappers conflict.
- Only one `formatter` may win: treefmt owns `nix fmt` here. The git-hooks
  flake module yields to treefmt's `mkDefault`, so do not set `formatter`
  manually in both places.

## Host specifics

- Thinkpad: `swapDevices = lib.mkForce [ ];` in `modules/hosts/thinkpad/system.nix`
  works around the generated `devices/*.nix` empty swap device. Do not edit
  generated `devices/*.nix`.
- VirtualBox (`modules/nixos/services/vm.nix`) sets neither `enableKvm` nor
  `addNetworkInterface`: with the current pinned nixpkgs the defaults
  (`false`/`true`) evaluate fine (explicit settings were removed 2026-12-08).
  Runtime behavior is unverified — recheck before re-adding explicit values.
- `virtualisation.vmVariant` (in `settings`) makes `nixos-rebuild build-vm`
  possible, but the VM inherits hardware aspects (NVIDIA, CachyOS kernel), so
  boot-in-VM is hinted, not guaranteed.
- NVIDIA container integration (`docker-nvidia`) is desktop-only; the toolkit
  module asserts NVIDIA drivers are present. Shared Docker has
  `enableOnBoot = false` on both hosts.

## Session and theming

- iNiR's `qs-rs` prebuilt lists `libva` in `appendRunpaths` but not
  `buildInputs`, so `autoPatchelf` fails on `libva.so.2`/`libva-drm.so.2`.
  `modules/home/session/inir.nix` wraps `pkgs.stdenv.mkDerivation` passed to
  the iNiR package to add `libva` for `qs-rs*` only; drop when upstream fixes
  `nix/prebuilt.nix`.
- iNiR binds to `umbriel.service`, not upstream `niri.service`, and its
  Quickshell override avoids a `bin/qs` collision. Keep the exact
  `# iNiR environment` Bash block in `modules/home/session/inir.nix`, or
  iNiR's doctor replaces the Home Manager `.bashrc` symlink.
- Terminal palettes come from `~/.cache/skwd-wall-v2/scheme.json`, not iNiR.
  Preserve existing `.backup` collisions instead of forcing overwrites;
  GTK2's exception is `gtk.gtk2.force`, not `home.file.".gtkrc-2.0".force`.
- Plasma is the forced default login session; Niri/Umbriel variants come from
  `modules/home/session/{niri,umbriel}.nix`. Only Umbriel's base config and
  `90-user-extra.toml` are declarative.

## Services

- Hand-rolled `mysql8` must use `Type = "simple"`: nixpkgs mysql84 never sends
  `READY=1`, so `Type = "notify"` hangs the unit. Its postStart creates
  `xjle@localhost` with socket auth.
- Passwordless `pm.min_spare_servers`/`pm.max_spare_servers` in the PHP-FPM
  pool are required (1/5); without them php-fpm exits 78.
- MariaDB 11.4 enables TLS by default. ERROR 2026 "certificate is not yet
  valid" after a clock jump (Asia/Jakarta dual boot) is fixed by restarting
  mysql once the clock is correct. Do not disable TLS
  (`ssl = "0"` breaks the module postStart).
- `nix develop` installs the treefmt pre-commit hook via
  `config.pre-commit.shellHook` wired into the devshell's `bash.interactive`.
