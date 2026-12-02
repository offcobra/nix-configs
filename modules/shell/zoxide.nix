# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{
  flake.modules.homeManager.shell =
    { ... }:

    {
      # zoxide Configs
      programs.zoxide = {
        enable = true;
        enableBashIntegration = true;
        enableFishIntegration = true;
        options = [
          "--cmd j"
        ];
      };
    };
}
