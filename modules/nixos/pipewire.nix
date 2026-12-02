# Feature module: enable it on a host by adding `pipewire` to its list in system/systems.nix
{
  flake.modules.nixos.pipewire =
    { ... }:

    {
      # Enable sound.
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;
        #jack.enable = true;
        #extraConfig.pipewire."92-low-latency" = {
        #"context.properties" = {
        #  "default.clock.rate" = 48000;
        #  "default.clock.quantum" = 32;
        #  "default.clock.min-quantum" = 32;
        #  "default.clock.max-quantum" = 32;
        #};
      };
    };
}
