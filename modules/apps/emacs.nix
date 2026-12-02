# Feature `emacs` (home-manager). Not enabled anywhere yet: add hmModules.emacs
# to a user or feature module to turn it on.
{
  flake.modules.homeManager.emacs =
    { ... }:

    {
      # Configure Emacs
      programs.emacs = {
        enable = true;
        extraPackages = epkgs: [ 
          epkgs.vterm 
          epkgs.nerd-icons-dired
          epkgs.catppuccin-theme
        ];
      };
    };
}
