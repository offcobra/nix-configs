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
}
