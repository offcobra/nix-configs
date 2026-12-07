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

        # Clipboard: always use wl-clipboard (WSLg/Hyprland) and never fall back
        # to OSC 52. herdr does not answer OSC 52 *read* queries, so a fallback
        # makes every clipboard read block ~10s. yanky reads the clipboard on
        # each FocusGained, which is why this showed up when switching panes.
        clipboard.providers.wl-copy.enable = true;
        globals = {
          clipboard = "wl-copy";
          termfeatures.osc52 = false;
        };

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
