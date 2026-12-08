# Wally's Nix-Configs

 ![Hyprland](screenshots/screenshot_hyprland.png)

## Table of Content:

- [Description](#description)
- [Installation](/INSTALL.md)
- [How this repo is organised](#how-this-repo-is-organised)
- [Repository Structure](#repository-structure)
- [Common tasks](#common-tasks)
- [Features](#features)
- Documentation
    - [Hosts](/modules/hosts/README.md)
    - [Hyprland](/modules/hyprland/README.md)
    - [Applications](/modules/apps/README.md)
    - [Shell / cli](/modules/shell/README.md)
    - [NixVim](/modules/nvim/README.md)


## Description

This Repository should serve as a starting / inspiration point for people interested in the world of Nix / NixOS...

98% Declarative, last 2% are:

- VM's Configs
- Container Configs
- Browser extensions Keybindings & Configs


## How this repo is organised

The repo follows the [dendritic pattern](https://github.com/mightyiam/dendritic)
on top of [flake-parts](https://flake.parts):

- **Every `.nix` file under `modules/` is a flake-parts module** and is imported
  automatically by [import-tree](https://github.com/vic/import-tree). There are
  no `imports = [ ./foo.nix ]` lists to maintain: create a file and it is loaded.
  Files or folders starting with `_` are skipped (used for plain NixOS files such
  as `hardware-configuration.nix`).
- **Files are organised by feature, not by NixOS vs home-manager.** A feature
  file can define a NixOS part (`flake.modules.nixos.<name>`) and a
  home-manager part (`flake.modules.homeManager.<name>`) side by side, e.g.
  [`modules/hyprland/hyprland.nix`](modules/hyprland/hyprland.nix).
  Several files may add to the same feature (all of `modules/nvim/` builds the
  `nvim` feature).
- **Hosts and users are lists of features.** A host picks NixOS features, a
  user picks home-manager features.
- **Home-manager is built into every NixOS host** (one `nixos-rebuild` switches
  system *and* user config). Only the WSL user `ppuscasu` (and a fallback for
  `wally`) is a standalone `homeConfigurations` entry.
- **Settings are typed options, not `specialArgs`.**
  [`modules/settings.nix`](modules/settings.nix) declares `settings.user.*`,
  `settings.system.*` and `settings.allowedUnfree`; every NixOS and
  home-manager module reads them as `config.settings.*`. The hostname is taken
  from `networking.hostName`, so each host automatically gets its own values.


### Repository Structure

```bash
.
├── flake.nix                 # Inputs + mkFlake; loads everything in ./modules
├── INSTALL.md
├── assets/wallpapers         # Wallpapers (sddm background, ...)
├── screenshots
└── modules
   ├── settings.nix           # Global settings (username, theme, timezone, unfree list, ...)
   ├── hosts                  # One folder per machine
   │  ├── mk-host.nix              # Helper: features + home-manager -> nixosSystem
   │  ├── workstation              # workstation.nix + _hardware-configuration.nix + _boot.nix
   │  ├── thinkpad
   │  ├── minipc
   │  ├── mediatv
   │  └── studiopc
   ├── users                  # One file per user: the home-manager features they get
   │  ├── wally.nix                # all NixOS hosts (+ standalone fallback)
   │  ├── lisa.nix                 # studiopc
   │  └── ppuscasu.nix             # WSL, standalone home-manager
   ├── nixos                  # System-only features (fonts, pipewire, sddm, steam, gnome, monitoring, brave-homepage, ...)
   ├── hyprland               # Hyprland: system + user side, foot
   ├── shell                  # bash/fish, starship, herdr, fzf, macchina, ... (feature `shell`)
   ├── nvim                   # NixVim (feature `nvim`)
   ├── scripts                # Helper scripts (feature `scripts`) + `rj` (own feature, WSL user only)
   ├── kubectl                # kubectl, k9s, kubecolor
   ├── apps                   # GUI apps, browsers, terminals
   ├── theme.nix              # GTK / Qt / cursor theming
   ├── colors.nix             # nix-colors palette
   └── dev-tools.nix          # Dev/cloud CLIs (only for ppuscasu and wally@workstation)
```

---

## Common tasks

```bash
# Rebuild this NixOS machine (system + home-manager), picks the host by hostname
os-rebuild                    # = nh os switch --ask --update
sudo nixos-rebuild switch --flake ~/.config/nixos#thinkpad

# WSL / non-NixOS: standalone home-manager
home-manager switch --flake ~/.config/nixos#ppuscasu
```

- **Enable / disable a feature on a host**: edit the `features` list in
  `modules/hosts/<host>/<host>.nix`.
- **Give a user a feature**: edit the `imports` list in `modules/users/<user>.nix`.
- **Add a feature**: create `modules/<feature>.nix` with
  `flake.modules.nixos.<feature> = { ... }: { ... };` and/or
  `flake.modules.homeManager.<feature> = ...;`, then add it to a host or user.
  (New files must be `git add`-ed before Nix can see them.)
- **Add a host**: copy a folder in `modules/hosts/`, rename the folder and the
  `<host>.nix` file, replace the old name inside it (`nixosConfigurations.<host>`,
  `host = "<host>"`, `flake.modules.nixos.<host>`, `networking.hostName`) and put
  the output of `nixos-generate-config` into `_hardware-configuration.nix`.
- **Change username, theme, timezone, unfree packages, ...**: `modules/settings.nix`.
- **Per-host values**: set them in the host module, e.g.
  `settings.user.name = "Wally Thinkpad";`.

---

## Features

- Reproducible definition of Environment, WindowManager & Apps
    - Code once deploy everywhere
    - Declarative Ricing :)

- Hyprland & Ecosystem declaratively in `Nix`

- Virtualization tools
    - VM's: libvirtd, virt-manager, virt-viewer ...
    - Pod's: podman, distrobox, kubectl ...

- *VFIO* Ready! Boot/Grub example of a GPU Passthrough [boot / grub](modules/hosts/workstation/_boot.nix)

- [websearch](modules/scripts/websearch.nix) => Noctalia dmenu script for quick Websearch

- [toggle-vpn](modules/scripts/toggle_vpn.nix) => Noctalia dmenu script to connect / disconnect Proton VPN (`SUPER+T, N`, needs feature [`protonvpn`](modules/nixos/protonvpn.nix))

- [virt-run](modules/scripts/virt_run.nix) => Noctalia dmenu script to quick attach to VM's or distrobox Containers

- [brave-homepage](modules/nixos/brave-homepage/README.md) => Brave start / new tab page with link cards pulled live from FMHY (minipc)


## TODO's:

- Finish Documentation
- Build StudioPC


---

## Special Thanks

(In no particular Order...)

- LibrePhoenix:     [Github](https://github.com/librephoenix/nixos-config)
- Vimjoyer:         [Github](https://github.com/vimjoyer)
- Titus tech:       [Github](https://github.com/ChrisTitusTech)
- Distrotube:       [Gitlab](https://gitlab.com/dwt1)
- mightyiam:        [Dendritic pattern](https://github.com/mightyiam/dendritic)

---

## Useful links / docs:

 - https://github.com/lutris/docs/blob/master/InstallingDrivers.md
 - https://nixos.wiki/wiki/AMD_GPU


 ![World is OpenSource](assets/wallpapers/opensource.jpg)


----
