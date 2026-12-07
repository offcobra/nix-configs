# Part of feature `nvim` (home-manager). Every file defining
# flake.modules.homeManager.nvim is merged into that one feature.
{
  flake.modules.homeManager.nvim =
    { config, ... }:

    let
      term_size = if (config.settings.system.hostname == "thinkpad") then "120" else "160";
    in
    {
      # nvim Keybindings
      programs.nixvim = {

       # Keymaps
       globals.mapleader = " ";
       keymaps = [
         # Helpers
         {
           action = "<cmd>WhichKey<CR>";
           key = "<leader>ß";
         }

         # Maggit
         {
           mode = "n";
           action = "<cmd>Neogit<CR>";
           key = "<leader>gg";
           options = {
             silent = true;
           };
         }
        {
          mode = "n";
          key = "<leader>gr";
          action = ":Gitsigns reset_buffer<CR>";
          options = {
            silent = true;
            desc = "Reset Buffer";
          };
        }
        {
          mode = "n";
          key = "<leader>gs";
          action = ":Gitsigns stage_buffer<CR>";
          options = {
            silent = true;
            desc = "Stage Buffer";
          };
        }
        {
          mode = "n";
          key = "<leader>gp";
          action = ":Git pull<CR>";
          options = {
            silent = true;
            desc = "Git Pull";
          };
        }

         # Dashboard
         {
           mode = "n";
           action = "<cmd>Alpha<CR>";
           key = "<leader>od";
           options = {
             silent = true;
           };
         }

         # LSP Keymaps
         {
           mode = "n";
           action = "<cmd>LspInfo<CR>";
           key = "<leader>li";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>LspStop<CR>";
           key = "<leader>ls";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>LspStart<CR>";
           key = "<leader>lS";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>LspRestart<CR>";
           key = "<leader>lr";
           options = {
             silent = true;
           };
         }


         # Neotree
         {
           mode = "n";
           action = "<cmd>Neotree toggle<CR>";
           key = "<leader>tn";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>ZenMode<CR>";
           key = "<leader>tz";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>Markview<CR>";
           key = "<leader>tm";
           options = {
             silent = true;
           };
         }

         # ToggleTerm Keys
         {
           mode = "n";
           action = "<cmd>lua ProjectTerm(1, \"horizontal\", 15)<CR>";
           key = "<leader>tv";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>lua ProjectTerm(2, \"vertical\", ${term_size})<CR>";
           key = "<leader>th";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>lua ProjectTerm(3, \"float\")<CR>";
           key = "<leader>tf";
           options = {
             silent = true;
           };
         }
         {
           mode = "n";
           action = "<cmd>lua ProjectTerm(4, \"tab\")<CR>";
           key = "<leader>tt";
           options = {
             silent = true;
           };
         }
         {
           mode = "t";
           action = "<C-\\><C-n>";
           key = "<esc><esc>";
           options = {
             silent = true;
           };
         }

         # Send highlighted text to a terminal. Terminal ids match the
         # ProjectTerm() calls above: 1 horizontal, 2 vertical, 3 float, 4 tab.
         # From inside another terminal, press <esc><esc> first, then select.
         # <leader>s* drops the text at the target prompt for review;
         # <leader>S* sends it with a carriage return and runs it.
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(1, false)<CR>";
           key = "<leader>s1";
           options = {
             silent = true;
             desc = "Send selection to horizontal term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(2, false)<CR>";
           key = "<leader>s2";
           options = {
             silent = true;
             desc = "Send selection to vertical term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(3, false)<CR>";
           key = "<leader>s3";
           options = {
             silent = true;
             desc = "Send selection to float term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(4, false)<CR>";
           key = "<leader>s4";
           options = {
             silent = true;
             desc = "Send selection to tab term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(1, true)<CR>";
           key = "<leader>S1";
           options = {
             silent = true;
             desc = "Send + run selection in horizontal term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(2, true)<CR>";
           key = "<leader>S2";
           options = {
             silent = true;
             desc = "Send + run selection in vertical term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(3, true)<CR>";
           key = "<leader>S3";
           options = {
             silent = true;
             desc = "Send + run selection in float term";
           };
         }
         {
           mode = [ "n" "v" ];
           action = "<cmd>lua SendToTerm(4, true)<CR>";
           key = "<leader>S4";
           options = {
             silent = true;
             desc = "Send + run selection in tab term";
           };
         }

         # Telescope find stuff
         {
           action = "<cmd>Telescope live_grep hidden=true<CR>";
           key = "<leader>fg";
         }
         {
           action = "<cmd>Telescope find_files hidden=true<CR>";
           key = "<leader>ff";
         }
         {
           action = "<cmd>Telescope buffers<CR>";
           key = "<leader>bi";
         }
         {
           action = "<cmd>Telescope file_browser<CR>";
           key = "<leader>fb";
         }
         {
           action = "<cmd>Telescope projects<CR>";
           key = "<leader>fp";
         }
         {
           action = "<cmd>Telescope git_branches<CR>";
           key = "<leader>gb";
         }
         {
           action = "<cmd>Telescope yank_history<CR>";
           key = "<leader>fv";
         }

         # Obsidian
         {
           action = "<cmd>Obsidian new<CR>";
           key = "<leader>on";
         }
         {
           action = "<cmd>Obsidian search<CR>";
           key = "<leader>os";
         }
         {
           action = "<cmd>Obsidian link<CR>";
           key = "<leader>oL";
         }
         {
           action = "<cmd>Obsidian links<CR>";
           key = "<leader>ol";
         }
         {
           action = "<cmd>Obsidian backlinks<CR>";
           key = "<leader>ob";
         }
         {
           action = "<cmd>Obsidian tags<CR>";
           key = "<leader>ot";
         }
         {
           action = "<cmd>Obsidian rename<CR>";
           key = "<leader>or";
         }

         # Oil dired
         {
           action = "<cmd>Oil --float<CR>";
           key = "<leader>dd";
         }
         {
           action = "<cmd>Oil --float /home/${config.settings.user.username}/<CR>";
           key = "<leader>dh";
         }
         {
           action = "<cmd>Oil --float /home/${config.settings.user.username}/.config/nixos/<CR>";
           key = "<leader>dn";
         }
         {
           action = "<cmd>Oil --float /home/${config.settings.user.username}/.local/bin/<CR>";
           key = "<leader>db";
         }
         {
           action = "<cmd>Oil --float /home/${config.settings.user.username}/projects/<CR>";
           key = "<leader>dp";
         }
         {
           action = "<cmd>Oil --float /home/.config/<CR>";
           key = "<leader>dc";
         }

         # Buffers
         {
           action = "<cmd>BufferLineCycleNext<CR>";
           key = "<leader>bn";
         }
         {
           action = "<cmd>BufferLineCycleNext<CR>";
           key = "gt";
         }
         {
           action = "<cmd>BufferLineCyclePrev<CR>";
           key = "gT";
         }
         {
           action = "<cmd>BufferLineCyclePrev<CR>";
           key = "<leader>bp";
         }
         {
           action = "<cmd>BufferLinePickClose<CR>";
           key = "<leader>bk";
         }
         {
           action = "<cmd>BufferLinePick<CR>";
           key = "<leader>bs";
         }

         # Navigation cammands
         # Ctrl+h/j/k/l between splits (used to come from tmux-navigator)
         { mode = "n"; action = "<C-w>h"; key = "<C-h>"; options.desc = "Window left"; }
         { mode = "n"; action = "<C-w>j"; key = "<C-j>"; options.desc = "Window down"; }
         { mode = "n"; action = "<C-w>k"; key = "<C-k>"; options.desc = "Window up"; }
         { mode = "n"; action = "<C-w>l"; key = "<C-l>"; options.desc = "Window right"; }
         {
           mode = "n";
           action = "<cmd>:wincmd h<CR>";
           key = "<leader>wh";
         }
         {
           mode = "n";
           action = "<cmd>:wincmd j<CR>";
           key = "<leader>wj";
         }
         {
           mode = "n";
           action = "<cmd>:wincmd k<CR>";
           key = "<leader>wk";
         }
         {
           mode = "n";
           action = "<cmd>:wincmd l<CR>";
           key = "<leader>wl";
         }
         {
           action = "<cmd>:wincmd c<CR>";
           key = "<leader>wc";
         }
         {
           action = "<cmd>:wincmd v<CR>";
           key = "<leader>wv";
         }
         {
           action = "<cmd>:wincmd n<CR>";
           key = "<leader>wn";
         }

         # Todo work file
         {
           action = "<cmd>edit ~/obsidian/notes/work.md<CR>";
           key = "<leader>tw";
         }

         # Quit nvim
         {
           mode = "n";
           action = "<cmd>quit<CR>";
           key = "<leader>q";
         }];
      };
    };
}
