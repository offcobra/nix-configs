# Feature module: enable it on a host by adding `thunar` to its list in system/systems.nix
{
  flake.modules.nixos.thunar =
    { pkgs, ... }:

    {
      # Thundar File Manager
      programs.xfconf.enable = true;
      programs.thunar = {
        enable = true;
        plugins = with pkgs; [
          thunar-archive-plugin
          thunar-vcs-plugin
          thunar-volman
        ];
      };

      # Thumpnail support
      services.tumbler.enable = true;
    };
}
