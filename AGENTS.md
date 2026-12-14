# Repository instructions

Personal NixOS flake for `xjle`, with integrated Home Manager. Flake target
`desktop` has hostname **`nixos`**, not `desktop`; the other target is `thinkpad`.

## Verification and activation

- Delegate every `nix eval` command to the `nix-eval` subagent; other agents
  must not run it directly. Pass the requested attributes, hosts, and expected
  results. If the subagent is unavailable or blocked, report that instead of
  falling back to direct execution. `nix-eval` itself runs the commands without
  delegating again.
- Full module evaluation without building or activating:
  `nix eval --raw /etc/nixos#nixosConfigurations.desktop.config.system.build.toplevel.drvPath`.
  Substitute `thinkpad` for the other host; check both for shared changes.
- Focused evaluation: replace `system.build.toplevel.drvPath` with the option being
  changed, e.g. `networking.hostName`. Use `--json` for non-string values.
  A hostname-only check does not validate the full configuration.
- Activation is user-run:
  `sudo nixos-rebuild switch --flake /etc/nixos#desktop` (or `#thinkpad`).
  Agent `sudo` is denied; do not start a long rebuild. Fish alias `nrs` selects
  the host but uses `.#<host>`, so it requires the repository working directory.
- Home Manager changes use the same NixOS rebuild, not standalone `home-manager switch`.
- There is no CI or test suite. `modules/flake-parts.nix` configures treefmt
  (Nix, JSON, Markdown, TOML) and a PHP/Laravel dev shell. Currently both
  `nix fmt` and `nix develop` are blocked: evaluating their derivations reports
  `flake-parts: The flake does not have a nixpkgs input`.
  The missing wiring is `perSystem._module.args.pkgs`; do not mistake this for
  a NixOS module error.

## Module wiring

- `flake.nix` resolves inputs through `.tack/`, then imports `modules/` with
  `import-tree`. Configuration files are **flake-parts modules**, not direct
  NixOS/Home Manager modules: export `flake.modules.nixos.<aspect>` or
  `flake.modules.homeManager.<aspect>`.
- Discovery does not enable an aspect. Follow the import chain:
  `modules/hosts/<host>.nix` → `modules/nixos/<host>.nix` → `common.nix`;
  Home Manager imports shared `modules/home/base.nix` plus `modules/home/<host>.nix`.
  Add an aspect to the appropriate aggregator as well as defining it.
- Aggregators use exported aspect names, not filenames (`desktop/olama.nix`
  exports `ollama`). A file may export shared and desktop-only aspects:
  `docker.nix` and `binary-caches.nix` do this.
- Capture `inputs` and the flake-level `config` in the outer module function;
  host differences use named aspects, not `device`/`hw_file` special arguments.
- Stage new module/source files with `git add <path>` before flake evaluation:
  Git-backed flakes exclude untracked files. `import-tree` skips underscore-prefixed
  directories, and only scans `modules/` here.
- `modules/home/config/` contains dotfile sources, not live configuration.
  Files installed through `xdg.configFile` are store-backed and need a rebuild.
  Modules under `home/apps/`, `home/shell/`, or `home/session/` use `../config/...`.
- Do not edit generated `devices/*.nix`. Preserve the Thinkpad's
  `swapDevices = lib.mkForce [ ];` workaround in `modules/nixos/thinkpad.nix`.
- Both system and Home Manager state versions are `26.11`; do not downgrade them.

## Dependency pins

- Edit `.tack/pins.toml`; Nix reads generated `.tack/pins.lock.json`.
  Keep both changes together. `.tack/default.nix` is tack-managed: do not hand-edit.
  Inputs are not declared in `flake.nix`; use tack, not `nix flake update`.
- `tack update <name>` refreshes an **existing** pin; `tack update` refreshes all.
  Before adding a new pin, save the current lock, including uncommitted changes:
  adding a brand-new pin with `tack update <name>` has refreshed unrelated pins.
  Review the diff and preserve unrelated entries rather than silently upgrading them.
- Read each pin's `follows`; do not assume all inputs share the top-level nixpkgs.

## Non-obvious ownership and gotchas

- Keep NVIDIA container integration (`docker-nvidia`) desktop-only; shared Docker
  is enabled but has `enableOnBoot = false`. Do not move GPU settings into `common`.
- All extra caches live in `modules/nixos/binary-caches.nix`, including numtide.
  Use `extra-substituters` / `extra-trusted-public-keys`, not replacements that
  remove the default NixOS cache.
- Niri and Umbriel user configs have separate desktop/Thinkpad aspects generated
  in `modules/home/session/{niri,umbriel}.nix`; edit their templates, not live files.
  Umbriel's `10-80` drop-ins and `noctalia.toml` remain runtime-managed;
  only its base config and `90-user-extra.toml` are declarative here.
- iNiR is desktop-only and bound to **`umbriel.service`**, not upstream's
  `niri.service`. Preserve its Quickshell package override to avoid a `bin/qs`
  collision. Mango/DMS remain wired but disabled; DMS is gated by the HM Mango flag.
  Plasma is the forced default login session.
- `modules/home/apps/opencode.nix` installs the desktop's global OpenCode config
  from `modules/home/config/opencode/opencode.jsonc`; it is not repo-local config.
  The executable is `opencode2` from `llm-agents`, with a Fish `opencode` alias.
  Update the pinned Impeccable engine version/hash together with its tack pin.
  EGM needs its whole bundle (`agents/` and `resources/`), not just `skills/`.
- Shared `modules/home/user.nix` wraps Playwright with Nix-provided browsers and
  environment variables. Reuse it rather than downloading browsers;
  the browser set is `playwright-driver.browsers`.
- GTK2 overwrite control is `gtk.gtk2.force`, not
  `home.file.".gtkrc-2.0".force` (the latter creates a conflicting managed target).
- Desktop LAMP is in `modules/nixos/desktop/lamp.nix`: MariaDB uses 3306;
  separate `mysql8` uses 3307 and `/run/mysqld8/mysqld.sock`.
  Preserve `mysql8`'s `Type = "simple"` and socket-auth initialization, and PHP-FPM's
  `pm.min_spare_servers` / `pm.max_spare_servers`.
  Laravel scaffolding runs at boot as `xjle`, needs network access, and is skipped
  once `/var/www/laravel/artisan` exists; it is not a build-time step.
