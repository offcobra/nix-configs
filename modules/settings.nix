# Global settings: replaces the old userSettings / systemSettings /
# allowed-unfree-packages that used to be passed around as specialArgs.
#
# The option tree below is declared once and is available as `config.settings`
# in three places:
#   - flake-parts modules (e.g. modules/hosts/mk-host.nix)
#   - every NixOS host:        hostname follows networking.hostName; a host can
#                              override anything, e.g. settings.user.name
#   - every home-manager user: inside NixOS it receives the host's values;
#                              standalone (WSL / fallback) it uses the defaults
#
# Edit the defaults here to change them everywhere.
{ lib, ... }:
let
  inherit (lib) mkOption types;
  str = default: description: mkOption { type = types.str; inherit default description; };

  settingsModule = {
    options = {
      system = {
        system = str "x86_64-linux" "System architecture.";
        hostname = str "workstation" ''
          Hostname. On NixOS this follows networking.hostName; the default only
          matters for the standalone home-manager configurations.
        '';
        timezone = str "Europe/Berlin" "Time zone.";
        locale = str "en_US.UTF-8" "Default locale.";
        #kernel = str "linuxPackages_zen" "Kernel package set.";
        kernel = str "linuxPackages_latest" "Kernel package set.";
      };

      user = {
        username = str "ppuscasu" "Main user name.";
        name = str "Paul-George Puscasu" "Name/identifier (git author name). Hosts override it.";
        email = str "paul-george.puscasu@fcbayern.com" "Email (used for certain configurations ex: git).";
        dotfilesDir = str "~/.dotfiles" "Absolute path of the local repo.";
        theme = str "catppuccin-mocha-blue-standard" "GTK theme.";
        cursorTheme = str "catppuccin-mocha-dark-cursors" "Cursor theme.";
        colorTheme = str "catppuccin-mocha" "Theme from nix-colors.";
        iconTheme = str "kora" "Icon theme.";
        font = str "FiraCodeNerdFont" "Font.";
        wm = str "hyprland" "Window manager / desktop environment.";
      };

      allowedUnfree = mkOption {
        type = types.listOf types.str;
        description = "Unfree packages (by name) that home-manager may install.";
        default = [
          "claude-code"
          "openclaw"
          "boundary"
          "vault-bin"
          "terraform"
          "spotify"
          "obsidian"
          "exodus"
        ];
      };
    };
  };

  settingsOption = mkOption {
    type = types.submodule settingsModule;
    default = { };
    description = "Settings shared by every host and user of this flake.";
  };
in
{
  # flake-parts level
  options.settings = settingsOption;

  config.flake.modules = {
    # NixOS level (added to every host by modules/hosts/mk-host.nix)
    nixos.settings =
      { config, ... }:
      {
        options.settings = settingsOption;
        config.settings.system.hostname = lib.mkDefault config.networking.hostName;
      };

    # home-manager level (inside NixOS the host passes its own values on)
    homeManager.settings = {
      options.settings = settingsOption;
    };
  };
}
