# Host `workstation`: Main workstation (Ryzen 9, GPU passthrough).
#
# - the shared features this host gets are listed below
# - its own settings live in flake.modules.nixos.workstation (+ the `_`-prefixed
#   files next to this one, which are plain NixOS modules)
{ config, mkHost, inputs, ... }:
{
  flake.nixosConfigurations.workstation = mkHost {
    host = "workstation";
    extraModules = [ inputs.hermes-agent.nixosModules.default ];
    features = with config.flake.modules.nixos; [
      system-packages
      nix-settings
      fonts
      thunar
      steam
      virtualization
      hyprland
      ollama
      # monitoring # Grafana + VictoriaMetrics + VictoriaLogs
      polkit
      security
      locales
      # tuigreet
      sddm
      flatpak
      pipewire
    ];
  };

  flake.modules.nixos.workstation =
    # System Configuration for my Main Workstation
    { config, pkgs, ... }:

    {
      imports =
        [ # Include the results of the hardware scan.
          ./_hardware-configuration.nix
          # Boot Stuff
          ./_boot.nix
        ];

      # Per-host value (git author name, ...); defaults live in modules/settings.nix
      settings.user.name = "Wally Workstation";

      # Localsend
      programs.localsend = {
        enable = true;
        openFirewall = true;
      };

      # Pick networking options.
      networking = {
        #bridges.br-lan.interfaces = [ "enp14s0" ];
        hostName = "workstation"; # Define your hostname.
        networkmanager = {
          enable = true;
        };
        enableIPv6 = false;


        # DNS Servers
        nameservers = [
          "208.67.222.222"
          "208.67.220.220"
          "8.8.8.8"
          "8.8.4.4"
        ];

        # Local DNS
        #resolvconf.useLocalResolver = true;
        hosts = {
          "192.168.122.2" = [ "homelab.local" ];
        };

        # Firewall
        firewall = {
          enable = true;
          allowedUDPPorts = [ 53 67 ];
        };
      };

      # Services
      services.gvfs.enable = true;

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

      # Define Test User
      users.users.test = {
        isNormalUser = true;
        createHome = true;
      };

      # Base packages: see modules/nixos/system-packages.nix

      services.dbus.enable = true;

      systemd.tmpfiles.rules = [
        "f /dev/shm/looking-glass 0660 ${config.settings.user.username} kvm -"
      ];

      # Some programs need SUID wrappers, can be configured further or are
      # started in user sessions.
      programs.gnupg.agent = {
        enable = true;
      #   enableSSHSupport = true;
      };

      # Dont Change...
      system.stateVersion = "23.05"; # Did you read the comment?
    };
}
