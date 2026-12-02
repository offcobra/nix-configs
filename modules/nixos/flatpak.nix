# Feature module: enable it on a host by adding `flatpak` to its list in system/systems.nix
{
  flake.modules.nixos.flatpak =
    { pkgs, ... }:

    {
      # XDG-Partal for flatpaks
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.common.default = "*";
      };

      # Flatpaks declarative
      services.flatpak = {
        enable = true;
        remotes = [{
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }];
        packages = [
          "com.github.tchx84.Flatseal"
          "com.rtosta.zapzap"
          "org.signal.Signal"
          "app.zen_browser.zen"
          "com.discordapp.Discord"
          "me.proton.Mail"
          "com.protonvpn.www"
          "me.proton.Pass"
          # Localsend
          #"org.localsend.localsend_app"
          "org.gimp.GIMP"
        ];
        # Theme for all flatpaks (nix-store GTK themes aren't visible in the sandbox)
        overrides.global.Environment.GTK_THEME = "Adwaita:dark";
        uninstallUnmanaged = true;
        update.onActivation = true;
      };
    };
}
