# Feature module: enable it on a host by adding `virtualization` to its list in system/systems.nix
{
  flake.modules.nixos.virtualization =
    { config, ... }:

    {
      # Virtualization
      # GPU Passthrough ready
      virtualisation =

        # On Workstation libvirtd should be enabled
        if config.settings.system.hostname == "workstation"
        then {
          libvirtd = {
            enable = true;
            onBoot = "ignore";
            qemu = {
              swtpm.enable = true;
            };
          };
          spiceUSBRedirection.enable = true;

          # Enable Container
          # Install pipewire-pulse for sound in arch!
          podman = {
            enable = true;
            dockerSocket.enable = true;
            autoPrune.enable = true;
            defaultNetwork.settings = { dns_enabled = true; };
          };
          docker.enable = false;
        }

        # No libvirtd everywhere else..
        else {
          libvirtd.enable = false;

          # Enable Container
          # Install pipewire-pulse for sound in arch!
          podman = {
            enable = true;
            dockerSocket.enable = true;
            autoPrune.enable = true;
          };
          docker.enable = false;
        };
    };
}
