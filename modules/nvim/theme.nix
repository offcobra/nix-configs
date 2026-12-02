# Part of feature `nvim` (home-manager). Every file defining
# flake.modules.homeManager.nvim is merged into that one feature.
{
  flake.modules.homeManager.nvim =
    { ... }:

    {
      # Theme
      programs.nixvim.colorschemes.catppuccin = {
        enable = true;
        settings = {
          flavour = "macchiato";
          no_bold = false;
          no_italic = false;
          no_underline = false;
          integrations = {
            cmp = true;
            noice = true;
            notify = true;
            neogit = true;
            neotree = true;
            which_key = true;
            treesitter = true;
            telescope.enable = true;
          };
        };
      };
    };
}
