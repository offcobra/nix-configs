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
    };
}
