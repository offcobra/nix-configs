# Feature `theme` (home-manager): GTK/Qt/cursor theming
{
  flake.modules.homeManager.theme =
    { config, pkgs, ... }:

    let
      pointer_size = if ( config.settings.system.hostname == "minipc" ) then 42 else 25;
    in
    {
      # Dconf for gnome apps...
      dconf = {
        enable = true;
        settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      };

      # Gtk Config
      gtk = {
        enable = true;
        theme = {
          name = config.settings.user.theme;
          package = pkgs.catppuccin-gtk.override {
            variant = "mocha";
            accents = [ "blue" ];
          };
        };
        gtk4.theme = config.gtk.theme;
        gtk3.extraConfig = {
          gtk-application-prefer-dark-theme = 1;
        };
        iconTheme = {
          name = config.settings.user.iconTheme;
          package = pkgs.kora-icon-theme;
        };
        font = {
          name = config.settings.user.font;
          size = 9;
          package = pkgs.nerd-fonts.fira-code;
        };
      };

      # Qt Configs
      qt = {
        enable = true;
        platformTheme.name = "gtk3";
        style = {
          name = "adwaita-dark";
          package = pkgs.adwaita-qt;
        };
      };

      # Mouse Pointer Configs
      home.pointerCursor = {
        enable = true;
        x11.enable = true;
        gtk.enable = true;
        hyprcursor = {
          enable = true;
        };
        name = config.settings.user.cursorTheme;
        package = pkgs.catppuccin-cursors.mochaDark;
        size = pointer_size;
      };
    };
}
