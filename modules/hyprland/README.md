# Wayland / Hyprland Docs

Short Documentation for my Hyprland Configs.

[`hyprland.nix`](hyprland.nix) holds both halves of the `hyprland` feature:
`flake.modules.nixos.hyprland` (compositor, portals) and
`flake.modules.homeManager.hyprland` (config, noctalia, startup, ...).
[`foot.nix`](foot.nix) adds the foot terminal to the home-manager half.
Monitor layouts / per-host tweaks branch on `config.settings.system.hostname`.


## Used Programms:
- Hyprland EcoSystem
    - hyprland      (WindowManager)
    - hyprpicker    (Color picker)
- noctalia              (Shell: bar, launcher/dmenu, notifications, lock, idle,
                         wallpaper, screenshots, clipboard, OSD, session menu)
- foot                  (Wayland Terminal)
- wl-clipboard          (Wayland Copy utility)
