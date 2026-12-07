# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{
  flake.modules.homeManager.shell =
    { ... }:

    {
      # Ported from the hand-maintained ~/.config/herdr/config.toml. Only the
      # keys that were actually uncommented there are declared here -- the rest
      # of that file was herdr's stock template of commented-out defaults, and
      # declaring a key makes home-manager pin it, so leaving one out keeps
      # herdr's own default instead of freezing today's value.
      programs.herdr = {
        enable = true;
        settings = {
          onboarding = false;

          theme = {
            name = "catppuccin";
            auto_switch = true;
            dark_name = "catppuccin-mocha";
          };

          keys = {
            prefix = "alt+f";

            help = "prefix+?";
            settings = "prefix+s";
            detach = "prefix+q";
            reload_config = "prefix+shift+r";

            # Workspaces
            workspace_picker = "prefix+w";
            goto = "prefix+g";
            new_workspace = "prefix+c";
            rename_workspace = "prefix+shift+w";
            close_workspace = "prefix+shift+d";
            previous_workspace = "prefix+p";
            next_workspace = "prefix+n";

            # Agents
            previous_agent = "prefix+shift+i";
            next_agent = "prefix+i";

            # Tabs
            new_tab = "prefix+t";
            previous_tab = "prefix+shift+p";
            next_tab = "prefix+shift+n";

            # Panes. These shadow nvim's tmux-navigator bindings: inside a herdr
            # pane ctrl+hjkl moves between herdr panes and never reaches nvim.
            focus_pane_left = "ctrl+h";
            focus_pane_down = "ctrl+j";
            focus_pane_up = "ctrl+k";
            focus_pane_right = "ctrl+l";
            split_vertical = "prefix+v";
            split_horizontal = "prefix+shift+h";
            close_pane = "prefix+x";
            zoom = "prefix+z";
            resize_mode = "prefix+r";
            toggle_sidebar = "prefix+b";
          };

          ui = {
            mouse_capture = true;
            copy_on_select = true;
            # The live config.toml has the boolean `true` here, not the
            # "always" string this module declared before.
            pane_borders = true;
            pane_gaps = false;
            hide_tab_bar_when_single_tab = true;
            # Not set in config.toml; carried over from the previous module.
            accent = "blue";
          };

          experimental.pane_history = false;
        };
      };
    };
}
