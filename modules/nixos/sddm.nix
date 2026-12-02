# Feature module: enable it on a host by adding `sddm` to its list in system/systems.nix
{
  flake.modules.nixos.sddm =
    { config, pkgs, ... }:

    {
      # Sddm Theme
      environment.systemPackages = [
        (pkgs.catppuccin-sddm.override {
          flavor = "mocha";
          accent = "mauve";
          font  = config.settings.user.font;
          fontSize = "9";
          clockEnabled = true;
          background = ../../assets/wallpapers/midnight-sea.jpg;
          loginBackground = true;
        })
        pkgs.sddm-sugar-dark
      ];

      # Sddm Service
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        theme = "catppuccin-mocha-mauve";
        #theme = "sugar-dark";
        #settings = {
        #  Autologin = {
        #    Session = "hyprland";
        #    User = "wally";
        #  };
        #};
      };
    };
}
