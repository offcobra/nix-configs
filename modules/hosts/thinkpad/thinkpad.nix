# Host `thinkpad`: Thinkpad laptop.
#
# - the shared features this host gets are listed below
# - its own settings live in flake.modules.nixos.thinkpad (+ the `_`-prefixed
#   files next to this one, which are plain NixOS modules)
{ config, mkHost, ... }:
{
  flake.nixosConfigurations.thinkpad = mkHost {
    host = "thinkpad";
    features = with config.flake.modules.nixos; [
      system-packages
      hyprland
      nix-settings
      fonts
      # ollama
      polkit
      thunar
      security
      locales
      virtualization
      # tuigreet
      sddm
      protonvpn
      flatpak
      pipewire
    ];
  };

  flake.modules.nixos.thinkpad =
    # System configuration for my Thinkpad Laptop
    { config, pkgs, ... }:

    {
      imports =
        [ # Include the results of the hardware scan.
          ./_hardware-configuration.nix
        ];

      # Per-host value (git author name, ...); defaults live in modules/settings.nix
      settings.user.name = "Wally Thinkpad";

      # Env Variablen
      environment.sessionVariables.WINIT_HIDPI_FACTOR = "1";

      # Enable networking
      networking = {
        hostName = "thinkpad"; # Define your hostname.
        networkmanager.enable = true;
      };

      # Laptop Services
      services.upower.enable = true;

      services.tumbler.enable = true;

      # Fingerprint reader
      services.fprintd = {
        enable = true;
        #package = pkgs.fprintd-tod;
        tod = {
          enable = true;
          driver = pkgs.libfprint-2-tod1-elan;
        };
      };

      # Define a user account. Don't forget to set a password with ‘passwd’.
      users.users.${config.settings.user.username} = {
        isNormalUser = true;
        extraGroups = [ "wheel" "networkmanager" "storage" "video" "podman" "docker" "input" "disk" ];
        packages = with pkgs; [
            acpi
            libnotify
            lm_sensors
            alsa-utils
            powertop
            linuxKernel.packages.linux_zen.cpupower
        ];
      };

      # Base packages: see modules/nixos/system-packages.nix

      services.dbus.enable = true;

      # Some programs need SUID wrappers, can be configured further or are
      # started in user sessions.
      # programs.mtr.enable = true;
      programs.gnupg.agent = {
        enable = true;
      #   enableSSHSupport = true;
      };

      # Power Management
      services.tlp = {
          enable = true;
          settings = {
            CPU_SCALING_GOVERNOR_ON_AC = "performance";
            CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

            CPU_ENERGY_PERF_POLICY_ON_BAT = "powersave";
            CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

            CPU_MIN_PERF_ON_AC = 0;
            CPU_MAX_PERF_ON_AC = 100;
            CPU_MIN_PERF_ON_BAT = 0;
            CPU_MAX_PERF_ON_BAT = 100;

           #Optional helps save long term battery health
           START_CHARGE_THRESH_BAT0 = 50; # 40 and bellow it starts to charge
           STOP_CHARGE_THRESH_BAT0 = 98; # 80 and above it stops charging

          };
      };

      # Dont Change...
      system.stateVersion = "23.05"; # Did you read the comment?
    };
}
