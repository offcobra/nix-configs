# User `ppuscasu`: standalone home-manager on WSL
{ config, inputs, ... }:
let
  hmModules = config.flake.modules.homeManager;
in
{
  # WSL: `home-manager switch --flake .#ppuscasu`
  flake.homeConfigurations.ppuscasu = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.${config.settings.system.system};
    modules = [ hmModules.settings hmModules.ppuscasu ];
  };

  flake.modules.homeManager.ppuscasu =
    { config, pkgs, lib, ... }:

    {
      imports = [ hmModules.colors hmModules.shell hmModules."dev-tools" hmModules.rj ];

      # Home Manager
      home.username = "${config.settings.user.username}";
      home.homeDirectory = "/home/${config.settings.user.username}/";
      home.stateVersion = "25.05"; # Please dont change

      # Linking Home Files
      home.file = {
        ".local/share/fonts".source = "${pkgs.nerd-fonts.fira-code}/share/fonts/truetype/NerdFonts";
      };

      nixpkgs.config = {
        allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) config.settings.allowedUnfree;
      };

      # Sessionvariables
      home.sessionVariables = {
        FCBAYERN_IT_AI_KEY="sk-l1b83cgmdug8FjcCAVkvog";
        EDITOR="nvim";
        XKB_DEFAULT_LAYOUT = "de";
        VISUAL="nvim";
        PAGER="bat --pager 'less'";
        NH_FLAKE="/home/${config.settings.user.username}/.config/nixos";
        SDL_VIDEO_MINIMIZE_ON_FOCUS_LOSS="0";
        LC_ALL="C.UTF-8";
        LANG="C.UTF-8";
        LANGUAGE="en_US.UTF-8";
        _ZO_DOCTOR="0";
        TMPDIR="/tmp";
      };

      # SessionPath
      home.sessionPath = [
        "$HOME/.local/bin"
      ];

      # Let Home Manager install and manage itself.
      programs = {
        home-manager.enable = true;
      };
      nix = {
        package = pkgs.nixVersions.latest;
        settings.experimental-features = [ "nix-command" "flakes" ];
      };
    };
}
