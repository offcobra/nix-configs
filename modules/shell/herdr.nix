# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{
  flake.modules.homeManager.shell =
    { ... }:

    {
      programs.herdr = {
        enable = true;
        settings = {
          onboarding = false;
          theme.name = "catppuccin";
          ui = {
            # Always outline panes so the focused one stands out
            pane_borders = "always";
            accent = "blue";
          };
        };
      };
    };
}
