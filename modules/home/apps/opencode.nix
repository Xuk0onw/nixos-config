{ inputs, ... }:

{
  flake.modules.homeManager.opencode =
    { pkgs, ... }:

    let
      engine = pkgs.stdenv.mkDerivation {
        pname = "impeccable-engine";
        version = "0.1.51";
        src = pkgs.fetchurl {
          url = "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.51/impeccable-linux-x64";
          sha256 = "0354725e3ddf16801514decb27d0a21d41c2451b524608065f07689cfa57c3d8";
        };
        dontUnpack = true;
        installPhase = "install -Dm755 $src $out/bin/impeccable";
      };

      opencode2 = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2;

      # shortcut: ~/.config/opencode is read-only inside, so OpenCode's own credentials stay readable there; restrict to per-file mounts when OpenCode supports it.
      opencodeSandbox = pkgs.writeShellScriptBin "opencode-sandbox" ''
        project=$(pwd -P)
        case "$project/" in
          "/"|"$HOME/"|"$HOME/.ssh/"*|"$HOME/.config/"*|"$HOME/.local/"*|"/etc/"*|"/tmp/"*)
            echo "Refusing to sandbox from $project; launch from a project directory." >&2; exit 1 ;;
        esac
        args=(
          --ro-bind /nix/store /nix/store
          --ro-bind /etc /etc
          --ro-bind /run/systemd/resolve /run/systemd/resolve
          --ro-bind /usr /usr
          --symlink usr/bin /bin
          --dev /dev
          --proc /proc
          --tmpfs /tmp
          --tmpfs /dev/shm
          --tmpfs "$HOME"
          --bind "$HOME/.local/share/opencode" "$HOME/.local/share/opencode"
          --bind "$HOME/.cache" "$HOME/.cache"
          --ro-bind "$HOME/.config/opencode" "$HOME/.config/opencode"
          --bind "$project" "$project"
          --chdir "$project"
        )
        if [ -e "$HOME/.gitconfig" ]; then
          args+=(--ro-bind "$HOME/.gitconfig" "$HOME/.gitconfig")
        fi
        exec ${pkgs.bubblewrap}/bin/bwrap "''${args[@]}" ${opencode2}/bin/opencode2 --standalone "$@"
      '';
    in
    {
      programs.nixvim = {
        extraPlugins = [ pkgs.vimPlugins.opencode-nvim ];
        plugins.snacks.settings.input.enabled = true;
        extraConfigLua = ''
          local opencode_cmd = "opencode2"
          local opencode_terminal_opts = { win = { position = "right", enter = false } }
          vim.g.opencode_opts = {
            server = {
              start = function()
                require("snacks.terminal").open(opencode_cmd, opencode_terminal_opts)
              end,
            },
          }
          for _, key in ipairs({ "<leader>Ot", "<M-o>" }) do
            vim.keymap.set("n", key, function()
              require("snacks.terminal").toggle(opencode_cmd, opencode_terminal_opts)
            end, { desc = "Toggle OpenCode" })
          end
          vim.keymap.set("t", "<M-o>", "<C-\\><C-n><M-o>", { remap = true, desc = "Toggle OpenCode" })
          vim.keymap.set({ "n", "x" }, "<leader>Oa", function()
            require("opencode").ask("@this: ")
          end, { desc = "Ask OpenCode about code" })
          vim.keymap.set({ "n", "x" }, "<leader>Os", function()
            require("opencode").select()
          end, { desc = "OpenCode actions" })
          vim.keymap.set("n", "<leader>Ob", function()
            require("opencode").ask("@buffer: ")
          end, { desc = "Ask OpenCode about buffer" })
        '';
      };

      xdg.configFile."opencode/opencode.jsonc".source = ../config/opencode/opencode.jsonc;
      xdg.configFile."opencode/AGENTS.md".source = ../config/opencode/AGENTS.md;
      xdg.configFile."opencode/skills/git-workflow".source = ../config/opencode/skills/git-workflow;
      xdg.configFile."opencode/skills/impeccable".source =
        "${inputs.impeccable}/.opencode/skills/impeccable";
      xdg.configFile."opencode/commands/impeccable.md".source =
        "${inputs.impeccable}/.opencode/commands/impeccable.md";
      xdg.configFile."opencode/skills/grilling".source =
        "${inputs.mattpocock-skills}/skills/productivity/grilling";
      xdg.configFile."opencode/skills/diagnosing-bugs".source =
        "${inputs.mattpocock-skills}/skills/engineering/diagnosing-bugs";
      xdg.configFile."opencode/skills/codebase-design".source =
        "${inputs.mattpocock-skills}/skills/engineering/codebase-design";
      # EGM: whole bundle (skills + agents/ personas + resources/). Skills-only
      # copies break it — skills read agents/ and resources/ at run time.
      xdg.configFile."opencode/egm-bundle".source = "${inputs.egm}";
      xdg.configFile."opencode/skills/design-taste-frontend".source =
        "${inputs.taste-skill}/skills/taste-skill";
      xdg.configFile."opencode/skills/web-design-guidelines".source =
        "${inputs.web-agent-skills}/skills/web-design-guidelines";
      xdg.configFile."opencode/skills/playwright-cli".source =
        "${inputs.playwright-cli-skills}/skills/playwright-cli";
      xdg.configFile."opencode/skills/animate".source = "${inputs.emil-skills}/skills/animate";
      xdg.configFile."opencode/skills/review-animations".source =
        "${inputs.emil-skills}/skills/review-animations";
      xdg.configFile."opencode/skills/animation-performance".source =
        "${inputs.emil-skills}/skills/animation-performance";
      xdg.configFile."opencode/skills/gestures".source = "${inputs.emil-skills}/skills/gestures";
      xdg.configFile."opencode/skills/learn-taste".source = "${inputs.emil-skills}/skills/learn-taste";
      # Required sibling references from the animation skills.
      xdg.configFile."opencode/skills/pick-ui-library".source =
        "${inputs.emil-skills}/skills/pick-ui-library";
      xdg.configFile."opencode/skills/choreograph".source = "${inputs.emil-skills}/skills/choreograph";
      xdg.configFile."opencode/imagegen-bundle".source = "${inputs.imagegen-skills}";
      xdg.configFile."opencode/design-md".source = "${inputs.awesome-design-md}/design-md";
      home.file.".impeccable/bin/impeccable".source = "${engine}/bin/impeccable";

      home.sessionVariables.CHROME_PATH = "${
        inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
      }/bin/helium";

      home.packages = with pkgs; [
        uv
        nodejs
        opencodeSandbox
        (pkgs.callPackage ./_desktop-sandbox.nix {
          inherit opencode2;
          desktop = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2-desktop;
        })
        # The shared playwright wrapper already provides `playwright cli`.
        (writeShellScriptBin "playwright-cli" ''
          export PLAYWRIGHT_MCP_BROWSER=chromium
          exec playwright cli "$@"
        '')
      ];
    };
}
