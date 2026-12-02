# Part of feature `nvim` (home-manager). Every file defining
# flake.modules.homeManager.nvim is merged into that one feature.
{
  flake.modules.homeManager.nvim =
    { config, ... }:

    {

      # ToggleTerm helper used by the <leader>t* keymaps.
      # - Directory: git root of the current buffer's file (or oil dir), falling
      #   back to the file's dir, then nvim's cwd. Doesn't rely on nvim's cwd,
      #   which stays at wherever nvim was launched from (e.g. ~).
      #   Reused terminals get a `cd` when the target dir changed since last open.
      # - Layout: toggleterm splits an already-open terminal window when opening
      #   another split terminal (vertical ends up crammed inside the horizontal
      #   one). Force the "new" path instead: botright split / botright vsplit.
      programs.nixvim.extraConfigLua = ''
        local function project_term_dir()
          local buf = vim.api.nvim_get_current_buf()
          local name = vim.api.nvim_buf_get_name(buf)
          local path
          if vim.bo[buf].filetype == "oil" then
            local ok, oil = pcall(require, "oil")
            if ok then path = oil.get_current_dir(buf) end
          elseif vim.bo[buf].buftype == "" and name ~= "" then
            path = vim.fs.dirname(name)
          end
          if not path or vim.fn.isdirectory(path) == 0 then
            return vim.fn.getcwd()
          end
          local git = vim.fs.find(".git", { upward = true, path = path })[1]
          return vim.fs.normalize(git and vim.fs.dirname(git) or path)
        end

        function _G.ProjectTerm(id, direction, size)
          local terms = require("toggleterm.terminal")
          local ui = require("toggleterm.ui")
          local dir = project_term_dir()
          local term = terms.get_or_create_term(id, dir, direction, "term-" .. direction)

          if term:is_open() then
            term:close()
            return
          end

          local find = ui.find_open_windows
          if direction == "horizontal" or direction == "vertical" then
            ui.find_open_windows = function() return false, {} end
          end
          local ok, err = pcall(term.open, term, size, direction)
          ui.find_open_windows = find
          if not ok then
            vim.notify(tostring(err), vim.log.levels.ERROR)
            return
          end

          if term._project_dir and term._project_dir ~= dir then
            term:send({ "cd " .. vim.fn.shellescape(dir), "clear" })
          end
          term._project_dir = dir
        end
      '';

      # Plugins
      programs.nixvim.plugins = {

        # auto-save Buffer
        auto-save.enable = true;

        # Shows open Tabs
        bufferline.enable = true;

        # Highlights for markdown / org files
        #headlines.enable = true;

        # smart indent on Blankline
        indent-blankline = {
          enable = true;
          settings = {
            indent = {
              smart_indent_cap = true;
              char = " ";
            };
            scope = {
              char = "|";
            };
          };
        };

        # nvim StatusLine
        lualine.enable = true;

        # markdown viewer
        #markview.enable = true;
        render-markdown.enable = true;
        #markdown-preview.enable = true;

        # Build diagramms
        #diagram.enable = true;

        # nix Support
        nix.enable = true;

        # better command prompt
        noice.enable = true;

        # notify daemon
        notify = {
          enable = true;
          settings.top_down = true;
        };

        # autopair for coding
        nvim-autopairs.enable = true;

        # Colorizer
        colorizer.enable = true;

        # Obsidian
        obsidian = {
          enable = true;
          settings = {
            legacy_commands = false;
            completion = {
              min_chars = 2;
              nvim_comp = true;
            };
            dir = "/home/${config.settings.user.username}/obsidian";
            notes_subdir = "notes";
            new_notes_location = "notes_subdir";
            workspaces = [{
              name = "work";
              path = "~/obsidian/notes";
            }];
          };
        };

        # Ollama Ai
        #ollama = {
        #  enable = true;
        #  settings = {
        #    url = "http://127.0.0.1:11434";
        #  };
        #};

        # find project from .git files
        project-nvim = {
          enable = true;
          enableTelescope = true;
          settings = {
            scope_chdir = "global";
            patterns = [ ".git" ];
          };
        };

        # Surround
        vim-surround.enable = true;

        # Tmux-Navigator
        tmux-navigator.enable = true;

        # Todo-Comments
        todo-comments.enable = true;

        # nvim terminals
        toggleterm = {
          enable = true;
          settings = {
            hide_numbers = true;
            shell = "bash";
            # Directory handling is done by ProjectTerm() below (see extraConfigLua).
            autochdir = false;
            # Match the float term to the shaded split terms
            # (catppuccin macchiato base #24273a shaded by -30%).
            highlights = {
              NormalFloat.guibg = "#191b28";
            };
          };
        };

        # clears empty lines and widespaces
        trim = {
          enable = true;
          settings.highlight = false;
        };

        # treesitter config
        treesitter = {
          enable = true;
          settings = {
            highlight.enable = true;
          };
        };

        # nvim debugger
        trouble.enable = true;

        # yanky Clipboard
        yanky = {
          enable = true;
          enableTelescope = true;
        };

        # Web-devicons
        web-devicons.enable = true;

        # PopUp to show keybindings
        which-key.enable = true;

        # Zen mode
        zen-mode.enable = true;
      };
    };
}
