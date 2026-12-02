# Host `mediatv`: Old Asus ROG used as media TV.
#
# - the shared features this host gets are listed below
# - its own settings live in flake.modules.nixos.mediatv (+ the `_`-prefixed
#   files next to this one, which are plain NixOS modules)
{ config, mkHost, ... }:
{
  flake.nixosConfigurations.mediatv = mkHost {
    host = "mediatv";
    features = with config.flake.modules.nixos; [
      system-packages
      virtualization
      flatpak
      # hyprland
      fonts
      nix-settings
      polkit
      locales
      pipewire
    ];
  };

  flake.modules.nixos.mediatv =
    # System Configuration for MediaTv Laptop
    { pkgs, ... }:

    {
      imports =
        [ # Include the results of the hardware scan.
          ./_hardware-configuration.nix
        ];

      # Per-host value (git author name, ...); defaults live in modules/settings.nix
      settings.user.name = "Wally Mediatv";

      # Enable networking
      networking = {
        hostName = "mediatv"; # Define your hostname.
        networkmanager.enable = true;
      };

      # Autologin
      services.getty.autologinUser = "wally";

      # Services
      services.flatpak.enable = true;
      #services.emacs.enable = true;
      services.openssh.enable = true;

      # Define a user account. Don't forget to set a password with ‘passwd’.
      users.users.wally = {
        isNormalUser = true;
        description = "Wally";
        extraGroups = [ "wheel" "networkmanager" "storage" "libvirtd" "qemu-libvirtd" "docker" "input" "disk" "kvm" ];
        packages = with pkgs; [
          # Base tools
          libnotify
          lm_sensors
          alsa-utils
        ];
      };

      # Base packages: see modules/nixos/system-packages.nix

      services.dbus.enable = true;

      # Some programs need SUID wrappers, can be configured further or are
      # started in user sessions.
      programs.gnupg.agent = {
        enable = true;
      #   enableSSHSupport = true;
      };

      # Power Management
      powerManagement = {
          enable = true;
          cpuFreqGovernor = "performance";
      };

      # Dont Delete
      system.stateVersion = "23.11"; # Did you read the comment?
    };
}
