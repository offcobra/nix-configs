# Part of feature `apps` (home-manager). Every file defining
# flake.modules.homeManager.apps is merged into that one feature.
{ config, ... }:
let
  hmModules = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.apps =
    { config, pkgs, lib, ... }:

    let
      # Virtio Machines
      virtualisation = with pkgs; [
        looking-glass-client
        quickemu
        virt-manager
        virt-viewer
        freerdp
      ];

      # Office Apps
      office = with pkgs; [
        libreoffice-stable
        thunderbird-bin
        #birdtray

        # Sound Studio
        #tenacity
        ardour
        decibels
      ];

      # Utils
      utils = with pkgs; [
        obsidian  # Note taking
        #webcord   # Wayland Discord

        # Crypto Wallet
        # Todo -> Wont build....
        #(exodus.overrideAttrs {
        #  version = "24.51.4";

        #  src = requireFile {
        #    name = "exodus-linux-x64-24.51.4.zip";
        #    url = "https://downloads.exodus.com/releases/exodus-linux-x64-24.51.4.zip";
        #    hash = "sha256-lUL9n3EZVe2J7uCHUSJgI2g75Sp1Y/nfBTde7VId6sA=";
        #  };
        #})
      ];

      # Choose packages for specific system
      packages = if ( config.settings.system.hostname == "workstation")
                  then
                    virtualisation ++ office ++ utils
                  else [];
    in
    {
      imports = [ hmModules.brave ];

        nixpkgs.config = {
          allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) config.settings.allowedUnfree;
        };

      # List of secondary Applications
      home.packages = with pkgs; [
        # Image viewer
        loupe

        # Media Player
        mpv
        vlc
        spotify
        pwvucontrol

        # Bluetooth
        bluez
      ] ++ packages;      # Added packges for specific System
    };
}
