# Repository instructions

Personal NixOS flake for `xjle`, with integrated Home Manager. Flake target
`desktop` has hostname **`nixos`**, not `desktop`; the other target is `thinkpad`.

## Verification and activation

- Delegate all `nix eval` / `iets eval` commands to `nix-eval`, passing hosts,
  attributes, and expected results. It defaults to `iets eval` with a reported
  `nix eval` fallback. If unavailable or permission-denied, report incomplete
  validation; do not bypass it. `nix-eval` runs checks without delegating again.
- Audit delegation (hierarchy defined in
  `modules/home/config/opencode/opencode.jsonc`): for routine changes,
  Build launches only the relevant read-only reviewer directly —
  `nix-audit-system` for NixOS system options (`modules/nixos/**` plus
  `modules/hosts/*/system.nix` and `modules/hosts/*/hardware.nix`: boot,
  kernel, hardware, drivers, networking, services, security),
  `nix-audit-home` for Home Manager (`modules/home/**` plus
  `modules/hosts/*/home.nix`: dotfiles, shells, sessions, application
  configs), or `nix-audit-flake` for structure (module wiring, host
  boundaries, dependency pins, CI, duplication). For full, shared, or
  cross-cutting audits, Build delegates to `lead-nixos`, which launches all
  three reviewers in parallel alongside `nix-eval` and deduplicates their
  findings. Reviewers report only concrete in-scope problems; option
  correctness inside an aspect belongs to the system/home reviewer, not the
  flake reviewer. Mandatory evaluation requirements above are unchanged.
- Full module evaluation without building or activating:
  `nix eval --raw /etc/nixos#checks.x86_64-linux.desktop.drvPath`.
  Substitute `thinkpad` for the other host; check both for shared changes.
  These checks force each host's `system.build.toplevel.drvPath` evaluation.
- Focused checks use `nixosConfigurations.<host>.config.<changed option>`;
  use `--json` for non-strings. A hostname-only check is not full validation.
- Known gotchas are collected in `WORKAROUNDS.md`.
- Activation (including Home Manager changes) is user-run:
  `sudo nixos-rebuild switch --flake /etc/nixos#desktop` (or `#thinkpad`).
  Agent `sudo` is denied; do not start a long rebuild. Fish alias `nrs` uses
  `.#<host>` and requires the repository working directory.
- CI runs `nix flake check` (`.github/workflows/check.yml`); there is no runtime
  test suite. `modules/flake-parts.nix` provides per-host eval checks, treefmt
  (`nix fmt`, also checked by flake check), pre-commit hooks installed by
  `nix develop`, and a devshell for PHP/Composer/Node.js/Laravel.
  Preserve `perSystem._module.args.pkgs = inputs.nixpkgs.legacyPackages.${system}`:
  tack supplies inputs outside `self.inputs`; losing this wiring breaks both.

## Module wiring

- `flake.nix` resolves inputs through `.tack/`, then imports `modules/` with
  `import-tree`. Configuration files are **flake-parts modules**, not direct
  NixOS/Home Manager modules: export `flake.modules.nixos.<aspect>` or
  `flake.modules.homeManager.<aspect>`.
- Discovery does not enable an aspect. Follow the import chain:
  `modules/hosts/<host>/default.nix` → `modules/hosts/<host>/system.nix` →
  `modules/nixos/common.nix`; Home Manager combines `modules/home/common.nix`
  and `modules/hosts/<host>/home.nix`.
  Add new aspects to the appropriate aggregator.
- Import exported aspect names, not filenames (`services/ollama.nix` exports
  `ollama`); one file can export multiple aspects.
- Capture `inputs` and the flake-level `config` in the outer module function;
  host differences use named aspects, not `device`/`hw_file` special arguments.
- Stage new module/source files with `git add <path>` before flake evaluation:
  Git-backed flakes exclude untracked files. `import-tree` skips underscore-prefixed
  directories, and only scans `modules/` here.
- `modules/home/config/` contains dotfile sources, not live configuration.
  Store-backed Home Manager files need the NixOS rebuild, not standalone
  `home-manager switch`. Nested app/shell/session modules use `../config/...`.
- Do not edit generated `devices/*.nix`. Preserve the Thinkpad's
  `swapDevices = lib.mkForce [ ];` workaround in `modules/hosts/thinkpad/system.nix`.
- Both system and Home Manager state versions are `26.11`; do not downgrade them.

## Dependency pins

- Edit `.tack/pins.toml`; Nix reads generated `.tack/pins.lock.json`.
  Keep both changes together. `.tack/default.nix` is tack-managed: do not hand-edit.
  Inputs are not declared in `flake.nix`; use tack, not `nix flake update`.
- Prefer `tack add` for new pins; `tack update <name>` is for existing pins,
  and `tack update` refreshes all. Preserve the current lock, including
  uncommitted changes, before pin operations: named updates have refreshed
  unrelated pins here. Review both diffs and retain unrelated lock entries.
- Read each pin's `follows`; do not assume all inputs share the top-level nixpkgs.

## Non-obvious ownership and gotchas

- Intentional, do not flag in audits: firewall port `53317` stays open for the
  owner's KDE Connect setup; CI actions and OpenCode plugins (`@main`,
  `@latest`, unversioned) use moving references because the owner prefers
  automatic updates; CPU boost stays disabled on both laptops for temperature
  control (enabled boost idled at ~70°C under Steam), while battery/TLP
  policy itself applies to both machines.
- Keep NVIDIA container integration (`docker-nvidia`) desktop-only; shared Docker
  is enabled but has `enableOnBoot = false`. Do not move GPU settings into `common`.
- All extra caches live in `modules/nixos/core/binary-caches.nix`, including numtide.
  Use `extra-substituters` / `extra-trusted-public-keys`, not replacements that
  remove the default NixOS cache.
- Niri/Umbriel host variants come from `modules/home/session/{niri,umbriel}.nix`;
  edit their templates, not live files. Only Umbriel's base config and
  `90-user-extra.toml` are declarative; `10-80` drop-ins and `noctalia.toml` are mutable.
- iNiR is desktop-only and bound to **`umbriel.service`**, not upstream's
  `niri.service`. Preserve its Quickshell package override to avoid a `bin/qs`
  collision and its exact `# iNiR environment` Bash block in
  `modules/home/session/inir.nix` to stop doctor replacing HM's `.bashrc` symlink.
- Home Manager uses the `.backup` suffix; preserve existing backup collisions
  rather than globally forcing overwrites. GTK2's exception is `gtk.gtk2.force`,
  not `home.file.".gtkrc-2.0".force` (which creates a conflicting managed target).
- Terminal palettes use `~/.cache/skwd-wall-v2/scheme.json`, not iNiR.
  `modules/home/shell/btop.nix` generates a mutable theme; keep that output writable.
- Mango/DMS remain wired but disabled; DMS is gated by the HM Mango flag.
  Plasma is the forced default login session, regardless of compositor configs.
- `modules/home/apps/opencode.nix` installs the desktop's global OpenCode config
  from `modules/home/config/opencode/opencode.jsonc`; it is not repo-local config.
  The executable is `opencode2` from `llm-agents`, with a Fish `opencode` alias.
  Update the pinned Impeccable engine version/hash together with its tack pin.
  EGM needs its whole bundle (`agents/` and `resources/`), not just `skills/`.
- Reuse the Playwright wrapper/environment in `modules/home/user.nix` instead of
  downloading browsers. Keep `playwright-driver.browsers`.
- LAMP (`modules/nixos/services/lamp.nix`) is currently disabled in the desktop
  host system module. MariaDB uses 3306; `mysql8` uses 3307 and `/run/mysqld8/mysqld.sock`.
  Preserve `mysql8`'s `Type = "simple"`/socket auth and PHP-FPM's
  `pm.min_spare_servers` / `pm.max_spare_servers`.
  Laravel scaffolds at boot as `xjle` with network access, not at build time;
  `/var/www/laravel/artisan` suppresses it.
