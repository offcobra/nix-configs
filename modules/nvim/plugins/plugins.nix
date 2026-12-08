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

        -- Send the visual selection (or, outside visual mode, the current line)
        -- to a toggleterm terminal. Works from any buffer, including another
        -- terminal: hit <C-\><C-n> there first so the terminal buffer behaves
        -- like a normal one, then select.
        --
        -- `exec` false leaves the text sitting at the target prompt so it can be
        -- reviewed before <CR>. Deliberately not the default: toggleterm's own
        -- :ToggleTermSendVisualSelection appends a carriage return (see
        -- Terminal:send -> with_cr), so highlighting a stray bit of log output
        -- runs it as a shell command with no way to take it back.
        --
        -- Uses getregion() over the live selection rather than the '< / '> marks,
        -- and sends the block in one chansend, so multi-line selections stay one
        -- command and keep their indentation. toggleterm's send_lines_to_terminal
        -- hardcodes trim_spaces = true and sends line-by-line, which mangles
        -- anything indentation-sensitive (Python, heredocs, YAML).
        function _G.SendToTerm(id, exec)
          local terms = require("toggleterm.terminal")
          local term = terms.get(id)
          if not term or not term.job_id then
            vim.notify(("toggleterm %d is not running"):format(id), vim.log.levels.WARN)
            return
          end

          local mode = vim.fn.mode()
          local lines
          if mode == "v" or mode == "V" or mode == "\22" then
            lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
            vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
          else
            lines = { vim.api.nvim_get_current_line() }
          end

          local text = vim.trim(table.concat(lines, "\n"))
          if text == "" then
            return
          end

          -- A bare newline in the middle of a chansend is Enter to the shell, so
          -- an unwrapped multi-line send runs every line but the last, and the
          -- "review before you run it" guarantee of exec = false evaporates.
          -- Bracketed paste makes readline buffer the whole block as literal
          -- text -- newlines and indentation intact -- until a single <CR>.
          -- Only wrap when there is actually a newline: a target that does not
          -- enable bracketed paste (a REPL, a TUI) would echo a literal [200~,
          -- and single-line sends are the common case and need no protection.
          if text:find("\n") then
            text = "\27[200~" .. text .. "\27[201~"
          end

          if not term:is_open() then
            term:open()
          end
          vim.fn.chansend(term.job_id, text .. (exec and "\r" or ""))
          term:scroll_bottom()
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
        render-markdown = {
          enable = true;
          settings = {
            # Default is { "n", "c", "t" }, and the check uses the *global*
            # mode (vim.fn.mode()), not the markdown window's own mode -- see
            # core/ui.lua Updater:run(). So any update of the markdown buffer
            # that lands while nvim is in some other mode (i, v, nt, ...) drops
            # the window back to raw text and resets conceallevel to 1.
            # `true` = render in every mode, so the rendered view never depends
            # on where the cursor happens to be. The plugin's own `obsidian`
            # preset sets exactly this.
            render_modes = true;
            # Show raw markup on the cursor line in normal/visual for editing,
            # but keep it rendered while typing in insert mode.
            anti_conceal = {
              enabled = true;
              disabled_modes = [ "i" ];
            };
            # Plugin default '' reveals Neovim's own concealed chars (**, [] ...)
            # on the cursor line in every mode; keep them hidden in insert.
            win_options.concealcursor.rendered = "i";
          };
        };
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
            # obsidian.nvim ships its own extmark UI that wants conceallevel
            # 1-2, while render-markdown forces 3 while rendering. Running both
            # makes them fight over concealment. render-markdown wins here.
            ui.enable = false;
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
          # Don't read the system clipboard on every FocusGained (pane switch).
          settings.system_clipboard.sync_with_ring = false;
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
