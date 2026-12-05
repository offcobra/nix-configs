# Part of feature `nvim` (home-manager). Every file defining
# flake.modules.homeManager.nvim is merged into that one feature.
{
  flake.modules.homeManager.nvim =
    { ... }:

    {
      # Auto-reload for changes made outside nvim (other terminal, git CLI,
      # AI agents, ...). Neogit only watches .git and refreshes on writes
      # done *inside* nvim; buffers only reload when nvim runs :checktime.
      programs.nixvim.opts.autoread = true;
      programs.nixvim.autoGroups.git_autoreload.clear = true;
      programs.nixvim.autoCmd = [
        {
          # Reload changed files (also updates gitsigns)
          event = [ "FocusGained" "BufEnter" "CursorHold" "CursorHoldI" "TermLeave" ];
          group = "git_autoreload";
          callback.__raw = ''
            function()
              if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
                vim.cmd("checktime")
              end
            end
          '';
        }
        {
          # Refresh an open Neogit status buffer
          event = [ "FocusGained" "BufEnter" "FileChangedShellPost" ];
          group = "git_autoreload";
          callback.__raw = ''
            function()
              local ok, status = pcall(require, "neogit.buffers.status")
              if ok and status.is_open() then
                status.instance():dispatch_refresh(nil, "git_autoreload")
              end
            end
          '';
        }
      ];

      programs.nixvim.plugins = {

        # git client
        neogit = {
          enable = true;
          settings = {
            kind = "replace";
            commit_editor = {
              kind = "auto";
            };
            disable_commit_confirmation = true;
            diffview = true;
          };
        };

        # git diff view
        diffview.enable = true;

        # fugitive
        fugitive.enable = true;

        # git blame tool
        gitsigns = {
          enable = true;
          settings = {
            current_line_blame = true;
            trouble = true;
            signs = {
              add = {
                text = "│";
              };
              change = {
                text = "│";
              };
              delete = {
                text = "_";
              };
              topdelete = {
                text = "‾";
              };
              changedelete = {
                text = "~";
              };
              untracked = {
                text = "│";
              };
            };
          };
        };
      };
    };
}
