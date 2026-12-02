# Part of feature `apps` (home-manager). Every file defining
# flake.modules.homeManager.apps is merged into that one feature.
{
  flake.modules.homeManager.apps =
    { ... }:

    {
      # Freetube Config
      programs.freetube = {
        enable = true;
        settings = {
          allowDashAv1Formats = true;
          checkForUpdates     = false;
          defaultQuality      = "1080";
          baseTheme           = "catppuccinMocha";
        };
      };
    };
}
