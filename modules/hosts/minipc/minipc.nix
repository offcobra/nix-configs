# Host `minipc`: Mini PC.
#
# - the shared features this host gets are listed below
# - its own settings live in flake.modules.nixos.minipc (+ the `_`-prefixed
#   files next to this one, which are plain NixOS modules)
{ config, mkHost, ... }:
{
  flake.nixosConfigurations.minipc = mkHost {
    host = "minipc";
    features = with config.flake.modules.nixos; [
      system-packages
      nix-settings
      fonts
      thunar
      steam
      hyprland
      polkit
      security
      locales
      sddm
      protonvpn
      flatpak
      pipewire
      brave-homepage
    ];
  };

  flake.modules.nixos.minipc =
    # System Configuration for my MiniPC
    { config, pkgs, ... }:

    {
      imports =
        [ # Include the results of the hardware scan.
          ./_hardware-configuration.nix
        ];

      # Per-host value (git author name, ...); defaults live in modules/settings.nix
      settings.user.name = "Wally Minipc";

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Use latest kernel.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      # Configure network connections interactively with nmcli or nmtui.
      networking.networkmanager.enable = true;
      networking.hostName = "minipc"; # Define your hostname.
      # Open ports in the firewall.
      networking.firewall.allowedTCPPorts = [ 22 ];

      # Select internationalisation properties.
      # i18n.defaultLocale = "en_US.UTF-8";
       console = {
         font = "Lat2-Terminus16";
         keyMap = "de";
       };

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

      # Base packages: see modules/nixos/system-packages.nix

      # List services that you want to enable:
      # Enable the OpenSSH daemon.
      services.openssh.enable = true;

      # Dont delete..
      system.stateVersion = "25.11"; # Did you read the comment?
    };
}
