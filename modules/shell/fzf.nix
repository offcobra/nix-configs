# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{
  flake.modules.homeManager.shell =
    { ... }:

    {
      # fzf Configs
      programs.fzf = {
        enable = true;
        enableBashIntegration = true;
        enableFishIntegration = true;
      };
    };
}
