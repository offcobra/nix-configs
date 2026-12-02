# Applications
(X11 & Wayland Gui Apps)

## List of Applications
This the list of Applications that work in bought X11 & wayland.
Their Configs are either in `*.nix` files or installed in `apps.nix`.
Everything here is part of the `apps` home-manager feature, except the files
that define their own feature (`brave`, `emacs`, `qutebrowser`, `wezterm`,
`ghostty`): those are only active when a user or feature imports them.

### Terminals
- Alacritty
- Kitty
- Wezterm Terminal (feature `wezterm`, not enabled)
- Ghostty (feature `ghostty`, not enabled)


### Browsers
- Brave (with extensions):
    - vimium
    - dark-reader
    - ublock origin
    - bitwarden
    - nordvpn
- LibreWolf
- QuteBrowser (minimal Browser, feature `qutebrowser`, not enabled)


### Editor
- Emacs Editor (feature `emacs`, not enabled)
- LibreOffice-Fresh
- Obsidian


### Media Player
- FreeTube (Youtube Client)
- VLC
- mpv
- spotify


### Image Viewer
- imv (Image Viewer)
- loupe


### FileManager
- pcmanfm


### Notification Deamon


### PDF viewer
- Zathura PDF Viewer


### Email Client
- thunderbird-bin


### Password Manager
- bitwarden-desktop
- bitwarden-cli


### Virtio Tools
- looking-glass-client
- quickemu
- virt-manager
- virt-viewer
- freerdp3


### Various Tools
- gparted
- pavucontrol
- bluez / blueberry
