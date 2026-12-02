# Feature module: enable it on a host by adding `security` to its list in system/systems.nix
{
  flake.modules.nixos.security =
    { pkgs, ... }:

    {
      security.sudo = {
        enable = true;
        extraRules = [{
          commands = [
            {
              command = "${pkgs.linuxKernel.packages.linux_zen.cpupower}/bin/cpupower frequency-set -g powersave";
              options = [ "NOPASSWD" ];
            }
            {
              command = "${pkgs.linuxKernel.packages.linux_zen.cpupower}/bin/cpupower frequency-set -g performance";
              options = [ "NOPASSWD" ];
            }
            {
              command = "${pkgs.gparted}/bin/gparted";
              options = [ "NOPASSWD" ];
            }
          ];
          groups = [ "wheel" ];
        }];
      };
    };
}
