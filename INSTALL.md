# Installation

This short Documentation should list the needed steps for a proper installation of this repo.


>! Critical !!!
>
> The Installation Steps may vary depending on your Configuration...


## Starting Point:

- Install
    - NixOs (system + home-manager in one go)
    - Home-manager on some other Distro / WSL (standalone)
- Post Install


## NixOs

### Flake Install

- Add the following line to /etc/nixos/configuration.nix to install flakes.

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

- After the line is added. Save and close the file.

```bash
cd /etc/nixos
sudo nixos-rebuild switch
```

### New machine?

- Create `modules/hosts/<host>/` (copy an existing host), copy
  `/etc/nixos/hardware-configuration.nix` to
  `modules/hosts/<host>/_hardware-configuration.nix` and `git add` it.
  See [modules/hosts/README.md](modules/hosts/README.md).
- The main user is `wally` by default; change `settings.user.username` (and the
  other defaults) in [modules/settings.nix](modules/settings.nix) if needed.

### Install

- Clone the repository and switch to the host's configuration. Home-manager is
  part of the NixOS configuration, no separate step needed. (`git` is not in the
  base install: get it with `nix-shell -p git`.)

```bash
git clone <this repo> ~/.config/nixos
cd ~/.config/nixos
sudo nixos-rebuild switch --flake .#<host>     # workstation, thinkpad, minipc, mediatv, studiopc
```

- Reboot your system...


## Home-Manager (some other Distro / WSL)

- Install Nix with flakes enabled, clone the repo and activate the standalone
  configuration (`ppuscasu` is the WSL user):

```bash
git clone <this repo> ~/.config/nixos
cd ~/.config/nixos
nix run home-manager/master -- switch --flake .#ppuscasu
```


## Post Install

- After a successful install & reboot, the following commands can be used to update / rebuild.

```bash
os-rebuild    # -> nh os switch: update & rebuild NixOS (incl. home-manager)
update        # -> os-rebuild + cleanup (on WSL: apt upgrade + home-manager)
hm-rebuild    # -> nh home switch: standalone home-manager only (WSL / fallback)
nix-clean     # -> remove old generations
```

---
