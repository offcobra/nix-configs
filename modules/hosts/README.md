# Hosts

The declarative definitions of all the machines managed with this repository.

## Structure

```bash
modules/hosts
├── mk-host.nix                    # Helper used by every host (see below)
├── workstation
│  ├── workstation.nix             # Feature list + host-specific config
│  ├── _hardware-configuration.nix # Plain NixOS module (nixos-generate-config)
│  └── _boot.nix                   # Boot / GPU passthrough
├── thinkpad
│  ├── thinkpad.nix
│  └── _hardware-configuration.nix
├── minipc
├── mediatv
└── studiopc
```

Each `<host>.nix` defines two things:

- `flake.nixosConfigurations.<host> = mkHost { ... }` with the list of shared
  `features` (NixOS feature modules from `modules/`) the host gets.
- `flake.modules.nixos.<host>`: everything that only applies to this machine
  (networking, users, boot, per-host `settings`, ...). It imports the
  `_`-prefixed files next to it; the `_` keeps import-tree from loading them as
  flake-parts modules, so they stay regular NixOS modules you can regenerate.

`mk-host.nix` adds what every host has in common: nix-flatpak, the
`settings` options and home-manager with the host's users (default: `wally`).
The users' home-manager config is built from `modules/users/<user>.nix` and
receives the host's `settings` (hostname, git name, ...).

Rebuild with `os-rebuild` (picks the host by hostname) or
`sudo nixos-rebuild switch --flake .#<host>`.

----

## Workstation

Main Playground... => [workstation.nix](workstation/workstation.nix)

##### Hardware:

- CPU: Ryzen 9 7950x
- RAM: 64GB DDR5
- GPU: AMD Radeon RX 6700 / Nvidia RTX 2080 Super (GPU Passthrough)
- a couple of SSD's
- 3 Monitors

##### Features:

- [Hyprland](../hyprland/hyprland.nix)
- [Virtualization](../nixos/virtualization.nix) / [boot](workstation/_boot.nix)
    - GPU Passthrough with looking-glass
    - Distrobox with podman Containers
- [Steam gameing..](../nixos/steam.nix)
- [Ollama](../nixos/ollama.nix)


## Thinkpad

All purpose Laptop... => [thinkpad.nix](thinkpad/thinkpad.nix)

##### Hardware:

- CPU: i5 10500
- RAM: 8GB DDR4
- GPU: Integrated
- SSD: 250 GB

##### Features:

- [Hyprland](../hyprland/hyprland.nix)
- [Virtualization](../nixos/virtualization.nix) (Distrobox with Podman)


## MiniPC

=> [minipc.nix](minipc/minipc.nix)

##### Features:

- [Hyprland](../hyprland/hyprland.nix)
- [Steam gameing..](../nixos/steam.nix)


## MediaTV

Old Asus ROG used as MediaTV... => [mediatv.nix](mediatv/mediatv.nix)

##### Hardware:

- CPU: i7 4700
- RAM: 16GB DDR4
- GPU: Integrated + Nvidia 680M
- SSD: 250 GB

##### Features:

- [Virtualization](../nixos/virtualization.nix) (Distrobox with Podman)
- Runs old Nvidia legacy drivers...

> Currently does not evaluate: it pins Linux 5.15, which nixpkgs has removed.


## StudioPC

=> [studiopc.nix](studiopc/studiopc.nix)

- Desktop: [GNOME](../nixos/gnome.nix)
- Users: `wally` and `lisa` ([lisa.nix](../users/lisa.nix): LibreOffice, Thunderbird, Tenacity, ...)

##### Hardware:

- CPU: Ryzen 5
- RAM: 16GB DDR4
- GPU: AMD Radeon RX 580x
- SSD: 250 GB
