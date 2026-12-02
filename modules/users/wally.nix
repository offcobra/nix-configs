# User `wally`: the features wally gets on every NixOS host (and the standalone
# homeConfigurations.wally fallback).
{ config, inputs, ... }:
let
  hmModules = config.flake.modules.homeManager;
in
{
  # Standalone fallback (`home-manager switch --flake .#wally`); uses the
  # defaults from modules/settings.nix. On NixOS, wally is built into the host.
  flake.homeConfigurations.wally = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.${config.settings.system.system};
    modules = [ hmModules.settings hmModules.wally ];
  };

  flake.modules.homeManager.wally =
    { config, ... }:

    {
      imports = [ hmModules.colors hmModules.hyprland hmModules.shell hmModules."dev-tools" hmModules.theme hmModules.apps ];


      # Home Manager
      home.username = config.settings.user.username;
      home.homeDirectory = "/home/"+config.settings.user.username;
      home.stateVersion = "23.11"; # Please dont change

      # Sessionvariables
      home.sessionVariables = {
            EDITOR = "nvim";
            NIXOS_OZONE_WL = "1";
            XKB_DEFAULT_LAYOUT = "de";
            VISUAL = "nvim";
            PAGER = "bat --pager 'less'";
            LIBVIRT_DEFAULT_URI = "qemu:///system";
            NH_FLAKE = "/home/${config.settings.user.username}/.config/nixos";
            SDL_VIDEO_MINIMIZE_ON_FOCUS_LOSS = "0";
            ELECTRON_OZONE_PLATFORM_HINT = "auto";
            _ZO_DOCTOR="0";
          };

      # SessionPath
      home.sessionPath = [
        "$HOME/.local/bin"
      ];

      # Let Home Manager install and manage itself.
      programs = {
        home-manager.enable = true;
      };
    };
}
