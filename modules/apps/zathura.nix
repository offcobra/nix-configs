# Part of feature `apps` (home-manager). Every file defining
# flake.modules.homeManager.apps is merged into that one feature.
{
  flake.modules.homeManager.apps =
    { config, ... }:

    {
      # Zathura PDF Config
      programs.zathura = {
        enable = true;
        options = {
          default-bg = "#${config.colorScheme.palette.base00}";
          default-fg = "#${config.colorScheme.palette.base05}";
        };
      };
    };
}
