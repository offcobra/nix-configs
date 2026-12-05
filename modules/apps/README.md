# Applications
(X11 & Wayland Gui Apps)

## List of Applications
This is the list of Applications that work in both X11 & Wayland.
Their Configs are either in `*.nix` files or installed in [`apps.nix`](apps.nix).
Everything here is part of the `apps` home-manager feature (imported by the
user `wally`), except the files that define their own feature:

- `brave`: imported by `apps` (and by the user `lisa`), so it is enabled
- `emacs`, `qutebrowser`, `wezterm`, `ghostty`: not enabled anywhere, add
  `hmModules.<name>` to a user's `imports` to use them

Apps marked *(workstation)* are only installed when the hostname is
`workstation`.

### Terminals
- Alacritty
- Kitty
- Foot (part of the `hyprland` feature, see [../hyprland/foot.nix](../hyprland/foot.nix))
- Wezterm Terminal (feature `wezterm`, not enabled)
- Ghostty (feature `ghostty`, not enabled)


### Browsers
- Brave (with extensions):
    - ublock origin
    - vimium
    - dark-reader
    - proton-vpn
    - proton-pass
- LibreWolf
- QuteBrowser (minimal Browser, feature `qutebrowser`, not enabled)


### Editor / Office
- Emacs Editor (feature `emacs`, not enabled)
- LibreOffice (stable) *(workstation)*
- Obsidian *(workstation)*


### Media Player
- FreeTube (Youtube Client)
- VLC
- mpv
- spotify


### Audio
- pwvucontrol (PipeWire volume control)
- ardour *(workstation)*
- decibels *(workstation)*


### Image Viewer
- imv (Image Viewer)
- loupe


### FileManager
- Thunar (NixOS feature `thunar`, see [../nixos/thunar.nix](../nixos/thunar.nix))


### Notification Daemon
- noctalia (part of the `hyprland` feature)


### PDF viewer
- Zathura PDF Viewer


### Email Client
- thunderbird-bin *(workstation)*


### Virtio Tools *(workstation)*
- looking-glass-client
- quickemu
- virt-manager
- virt-viewer
- freerdp


### Various Tools
- gparted (system package, [../nixos/system-packages.nix](../nixos/system-packages.nix))
- bluez
