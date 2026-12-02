# Host `studiopc`: Studio PC (GNOME), also home of lisa.
#
# - the shared features this host gets are listed below
# - its own settings live in flake.modules.nixos.studiopc (+ the `_`-prefixed
#   files next to this one, which are plain NixOS modules)
{ config, mkHost, ... }:
{
  flake.nixosConfigurations.studiopc = mkHost {
    host = "studiopc";
    users = { inherit (config.flake.modules.homeManager) wally lisa; };
    features = with config.flake.modules.nixos; [
      system-packages
      locales
      gnome
      nix-settings
      pipewire
      flatpak
    ];
  };

  flake.modules.nixos.studiopc =
    # StudioPc Configurations
    { config, pkgs, ... }:

    {
      imports =
        [ # Include the results of the hardware scan.
          ./_hardware-configuration.nix
        ];

      # Per-host value (git author name, ...); defaults live in modules/settings.nix
      settings.user.name = "Wally Studiopc";

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Use latest kernel.
      boot.kernelPackages = pkgs.${config.settings.system.kernel};

      networking.hostName = "studiopc"; # Define your hostname.

      # Configure network connections interactively with nmcli or nmtui.
      networking.networkmanager.enable = true;

      # Define a user account. Don't forget to set a password with ‘passwd’.
      users.users.${config.settings.user.username} = {
        isNormalUser = true;
        extraGroups = [ "wheel" "networkmanager" "storage" "libvirtd" "qemu-libvirtd" "podman" "docker" "input" "disk" "kvm" ];
        packages = with pkgs; [
            libnotify
            lm_sensors
            alsa-utils
            # android fs
            usbutils
            glib
        ];
      };

      users.users.lisa = {
        isNormalUser = true;
        createHome = true;
        extraGroups = [ "wheel" "audio" "networkmanager" "storage" ];
        packages = with pkgs; [
          tree
        ];
      };

      # Base packages: see modules/nixos/system-packages.nix

      environment.variables = rec {
        XDG_CACHE_HOME = "$HOME/.cache";
        XDG_MUSIC_HOME = "$HOME/Music";
        XDG_CONFIG_HOME = "$HOME/.config";
      };

      # Enable the OpenSSH daemon.
      services.openssh.enable = true;

      # Dont Change...
      system.stateVersion = "25.11"; # Did you read the comment?
    };
}
