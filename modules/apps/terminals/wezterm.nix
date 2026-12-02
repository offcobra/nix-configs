# Feature `wezterm` (home-manager). Not enabled anywhere yet: add hmModules.wezterm
# to a user or feature module to turn it on.
{
  flake.modules.homeManager.wezterm =
    { ... }:

    {
      # Wezterm Terminal
      config.programs.wezterm = {
        enable = true;
        enableBashIntegration = true;
      };
    };
}
