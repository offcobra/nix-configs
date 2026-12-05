# Feature module: base system packages shared by every host
{
  flake.modules.nixos.system-packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs;
        [
          vim # Do not forget to add an editor to edit configuration.nix!
          wget
          hwloc
          curl
          gnugrep
          gparted
          lm_sensors
          pciutils
          os-prober
          exfat
          exfatprogs
          efibootmgr
          home-manager
        ];

      # Dark theme for GTK apps running as root (e.g. gparted via pkexec).
      # pkexec drops the user's env and HOME=/root, so the home-manager GTK
      # config and the nix-store Catppuccin theme are invisible there; GTK
      # falls back to the system settings in /etc/xdg. Adwaita is built into
      # GTK, so its dark variant works without any theme files.
      environment.etc."xdg/gtk-3.0/settings.ini".text = ''
        [Settings]
        gtk-theme-name=Adwaita
        gtk-application-prefer-dark-theme=1
      '';
    };
}
