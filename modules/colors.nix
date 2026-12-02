# Feature `colors` (home-manager): nix-colors palette used by terminals, kubecolor, ...
{ inputs, ... }:
{
  flake.modules.homeManager.colors =
    { config, ... }:
    {
      imports = [ inputs.nix-colors.homeManagerModules.default ];
      colorScheme = inputs.nix-colors.colorSchemes.${config.settings.user.colorTheme};
    };
}
