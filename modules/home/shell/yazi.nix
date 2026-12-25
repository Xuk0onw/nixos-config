{ ... }:

{
  flake.modules.homeManager.yazi = { pkgs, ... }: {
    programs.yazi = {
      enable = true;
      extraPackages = with pkgs; [
        ouch
        wl-clipboard
        ripdrag
        allmytoes
        imagemagick
      ];
      settings = {
        mgr = {
          ratio = [
            1
            4
            3
          ];
          sort_by = "natural";
          sort_dir_first = true;
          show_hidden = true;
          linemode = "size";
        };
        plugin = {
          prepend_fetchers = [
            {
              url = "*";
              run = "git";
              group = "git";
            }
            {
              url = "*/";
              run = "git";
              group = "git";
            }
          ];
          prepend_previewers = [
            {
              mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}";
              run = "ouch";
            }
            {
              mime = "image/svg+xml";
              run = "magick";
            }
            {
              mime = "image/heic";
              run = "magick";
            }
            {
              mime = "image/jxl";
              run = "magick";
            }
            {
              mime = "image/*";
              run = "allmytoes";
            }
          ];
          prepend_preloaders = [
            {
              mime = "image/svg+xml";
              run = "magick";
            }
            {
              mime = "image/heic";
              run = "magick";
            }
            {
              mime = "image/jxl";
              run = "magick";
            }
            {
              mime = "image/*";
              run = "allmytoes";
            }
          ];
        };
      };
      # skwd-walld regenerates the noctalia flavor from scheme.json on
      # wallpaper change; this pointer is what makes yazi load it.
      theme.flavor = {
        dark = "noctalia";
        light = "noctalia";
      };
      initLua = ''
        -- Recolor Yatline bars from the Noctalia/skwd-wall palette (same scheme.json as Neovim).
        -- Re-applied on the core "theme" event (dark/light flip). Yazi does
        -- not reload the flavor when skwd-walld rewrites it, so a wallpaper
        -- change still needs a restart to recolor the panes.
        local function apply_yatline()
          local f = io.open((os.getenv("HOME") or "") .. "/.cache/skwd-wall-v2/scheme.json", "r")
          local p = nil
          if f then
            local content = f:read("*a")
            f:close()
            if content and content:find('"is_dark_mode"%s*:%s*true') then
              p = {}
              for k, v in content:gmatch('"base(%x%x)"%s*:%s*"(#[0-9a-fA-F]+)"') do
                p["base" .. k] = v
              end
              if p.base0D == nil then p = nil end
            end
          end
          if p and Yatline and Yatline.config then
            local cfg = Yatline.config
            cfg.style_a = {
              bg = p.base0D,
              fg = p.base00,
              bg_mode = { normal = p.base0D, select = p.base0D, un_set = p.base08 },
            }
            cfg.style_b = { bg = p.base02, fg = p.base05 }
            cfg.style_c = { bg = p.base01, fg = p.base04 }
            cfg.permissions_t_fg = p.base0D
            cfg.permissions_r_fg = p.base0B
            cfg.permissions_w_fg = p.base09
            cfg.permissions_x_fg = p.base0C
            cfg.permissions_s_fg = p.base04
            cfg.selected.fg = p.base09
            cfg.copied.fg = p.base0B
            cfg.cut.fg = p.base08
            cfg.files.fg = p.base0D
            cfg.filtereds.fg = p.base0E
            cfg.total.fg = p.base09
            cfg.success.fg = p.base0B
            cfg.failed.fg = p.base08
          end
        end
        apply_yatline()
        pcall(function() ps.sub("theme", apply_yatline) end)
      '';
      plugins = {
        git = {
          package = pkgs.yaziPlugins.git;
          setup = true;
          settings.order = 1500;
        };
        full-border = {
          package = pkgs.yaziPlugins.full-border;
          setup = true;
        };
        mime-ext = {
          package = pkgs.yaziPlugins.mime-ext;
          setup = true;
        };
        yatline = {
          package = pkgs.yaziPlugins.yatline;
          setup = true;
        };
        contextmenu = {
          package = "${
            pkgs.fetchFromGitHub {
              owner = "lostofctrl";
              repo = "yazi-contextmenu";
              rev = "751e13800c434439f235d1de27dd666e5d44e767";
              hash = "sha256-G4Oj3S8dT9KUQcROuK3c1pkjIwhPzUJLIU7NJYOSgi0=";
            }
          }/contextmenu.yazi";
          setup = true;
        };
        smart-filter = pkgs.yaziPlugins.smart-filter;
        jump-to-char = pkgs.yaziPlugins.jump-to-char;
        toggle-pane = pkgs.yaziPlugins.toggle-pane;
        ouch = pkgs.yaziPlugins.ouch;
        wl-clipboard = pkgs.yaziPlugins.wl-clipboard;
        bypass = pkgs.yaziPlugins.bypass;
        smart-paste = pkgs.yaziPlugins.smart-paste;
        vcs-files = pkgs.yaziPlugins.vcs-files;
        chmod = pkgs.yaziPlugins.chmod;
        keep-preferences = {
          package = pkgs.yaziPlugins.keep-preferences;
          setup = true;
        };
        bookmarks = pkgs.yaziPlugins.bookmarks;
        easyjump = {
          package = pkgs.yaziPlugins.easyjump;
          setup = true;
        };
        mount = pkgs.yaziPlugins.mount;
        drag = pkgs.yaziPlugins.drag;
        allmytoes = {
          package = pkgs.yaziPlugins.allmytoes;
          setup = true;
        };
      };
      keymap.mgr.prepend_keymap = [
        {
          on = [
            "g"
            "d"
          ];
          run = "cd ~/Downloads";
          desc = "Go to Downloads";
        }
        {
          on = "f";
          run = "plugin smart-filter";
          desc = "Smart filter";
        }
        {
          on = "F";
          run = "plugin jump-to-char";
          desc = "Jump to char";
        }
        {
          on = "T";
          run = "plugin toggle-pane max-preview";
          desc = "Maximize or restore preview";
        }
        {
          on = "C";
          run = "plugin ouch";
          desc = "Compress with ouch";
        }
        {
          on = [
            "c"
            "w"
          ];
          run = "plugin wl-clipboard";
          desc = "Copy paths to Wayland clipboard";
        }
        {
          on = "<A-h>";
          run = "plugin bypass reverse";
          desc = "Skip up through single-subdir parents";
        }
        {
          on = "<A-l>";
          run = "plugin bypass";
          desc = "Skip down through single-subdir children";
        }
        {
          on = "p";
          run = "plugin smart-paste";
          desc = "Paste into hovered directory or CWD";
        }
        {
          on = [
            "g"
            "v"
          ];
          run = "plugin vcs-files";
          desc = "Show Git file changes";
        }
        {
          on = [
            "c"
            "m"
          ];
          run = "plugin chmod";
          desc = "Chmod selected files";
        }
        {
          on = [
            "b"
            "m"
          ];
          run = "plugin bookmarks save";
          desc = "Save bookmark";
        }
        {
          on = "'";
          run = "plugin bookmarks jump";
          desc = "Jump to bookmark";
        }
        {
          on = [
            "b"
            "d"
          ];
          run = "plugin bookmarks delete";
          desc = "Delete bookmark";
        }
        {
          on = [
            "b"
            "D"
          ];
          run = "plugin bookmarks delete_all";
          desc = "Delete all bookmarks";
        }
        {
          on = "i";
          run = "plugin easyjump";
          desc = "Jump to a visible file";
        }
        {
          on = "M";
          run = "plugin mount";
          desc = "Mount manager";
        }
        {
          on = "<A-d>";
          run = "plugin drag";
          desc = "Drag selected files";
        }
      ];
    };
  };

  flake.modules.homeManager.yazi-desktop = {
    xdg = {
      enable = true;
      mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = "yazi.desktop";
          "x-scheme-handler/file" = "yazi.desktop";
        };
      };
      desktopEntries.yazi = {
        name = "Yazi";
        genericName = "File Manager";
        comment = "Terminal file manager";
        exec = "kitty -e yazi %f";
        mimeType = [
          "inode/directory"
          "x-scheme-handler/file"
        ];
        categories = [
          "System"
          "FileManager"
        ];
        terminal = false;
      };
    };
  };
}
