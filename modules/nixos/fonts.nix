# Feature module: enable it on a host by adding `fonts` to its list in system/systems.nix
{
  flake.modules.nixos.fonts =
    { pkgs, ... }:

    {
      # Fonts
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.inconsolata
        nerd-fonts.sauce-code-pro
      ];
    };
}
