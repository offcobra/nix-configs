# Part of feature `nvim` (home-manager). Every file defining
# flake.modules.homeManager.nvim is merged into that one feature.
{ inputs, ... }:
{
  flake.modules.homeManager.nvim =
    { ... }:

    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      # NeoVim Configs
      programs.nixvim = {
        enable = true;
        defaultEditor = true;

        # Aliases for vim
        viAlias = true;
        #vimAlias = true;
        vimdiffAlias = true;

        # Options
        opts = {
          number = true;
          #relativnumber = true;

          mouse = "r";

          conceallevel = 1;

          ignorecase = true;
          smartcase = true;

          tabstop = 4;
          shiftwidth = 4;
          softtabstop = 4;
          expandtab = true;

          cursorline = true;
          ruler = true;

          swapfile = false;
        };
      };
    };
}
