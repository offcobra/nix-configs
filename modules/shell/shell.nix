# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{ config, ... }:
let
  hmModules = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.shell =
    { config, ... }:

    let
      update_cmd = if (config.settings.user.username == "wally")
          # home-manager is part of the NixOS build now; hm-rebuild (standalone) is only a fallback
          then "os-rebuild && nix-clean"
          else "sudo nala update && sudo apt upgrade -y && nh home switch --update && nix-clean";
      keep = if (config.settings.user.username == "wally") then "3" else "2";
      mod = if (config.settings.user.username == "ppuscasu") then "user" else "all";
      isWally = config.settings.user.username == "wally";

      # Shell aliases
      aliases = {
        # Movement
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        "....." = "cd ../../../..";

        # Utilities
        n = "nvim";
        df = "dysk";
        d = "nvim -c Oil";
        f = "fd --hidden";
        c = "clear";
        gr = "rg -i";
        pf = "fzf --preview='bat --color=always {}' | xargs nvim";
        pg = "rg --files-with-matches -i";
        find = "fd --hidden";
        pfind = "fzf --preview='bat --color=always {}' | xargs nvim";
        pgrep = "rg --files-with-matches -i";
        grep = "rg -i";
        du = "dust";
        ps = "procs";
        cat = "bat";
        cat1 = "bat --decorations never";
        dcal = "date && cal -3";
        my_pub_ip = "curl icanhazip.com";
        diff = "batdiff";
        man = "batman";

        # Media Stuff
        pdf = "zathura";
        img = "chafa";
        images = "loupe";

        # Shell reload
        brc = "source ~/.bashrc";
        frc = "source ~/.config/fish/config.fish";

        # List dir
        tree = "eza --tree";
        ll = "eza -la --color=always --group-directories-first --group --icons=auto";
        la = "eza -a --color=always --group-directories-first --group --icons=auto";
        lt = "eza -aT --color=always --group-directories-first";
        ls = "eza --color=always --group-directories-first --icons=auto";

        # Git
        g = "git";
        gp = "git pull";
        ga = "git add";
        gs = "git status";
        gc = "git checkout";
        dog = "git log --oneline --graph --decorate --all";
        git-clean = "git remote update origin --prune";

        # python json parser
        boom = "python -m json.tool";

        # Nixos Rebuild
        os-rebuild="nh os switch --ask --update";
        hm-rebuild="nh home switch";
        nix-clean="nh clean ${mod} --keep ${keep}";

        # Ollama AI Chat
        ai="ollama run gemma3:latest";
        ai-big="ollama run llama3.3";

        # Update whole System
        update = "${update_cmd}";

        # Update Arch mirror
        umirror="sudo reflector --country Germany --sort score -f 10 -l 100 --save /etc/pacman.d/mirrorlist";

        # Testing commands...
        gping = "ping www.google.com";
        mic = "arecord -vvv -f dat /dev/null";

        # Homelab
        homelab = "ssh wally@192.168.122.2";
      };
    in
    {
      imports = [ hmModules.nvim hmModules.scripts hmModules.kubectl ];

      # Session Shells
      programs = {
        bash = {
          enable = true;
          shellAliases = aliases;
          historySize = 10000;
          shellOptions = [
            "histappend"
            "checkwinsize"
          ];
          historyControl = [
            "erasedups"
            "ignoredups"
            "ignorespace"
          ];
          bashrcExtra = "
# Land in $HOME only when the shell was started somewhere useless -- WSL
case \"$PWD\" in
  /|/mnt/*) cd \"$HOME\" ;;
esac

# Set vi mode
set -o vi

# Added by Nix installer
if [ -e /home/${config.settings.user.username}/.nix-profile/etc/profile.d/nix.sh ]
then
    . /home/${config.settings.user.username}/.nix-profile/etc/profile.d/nix.sh
fi

# Kubecolor
source <(kubectl completion bash)
complete -o default -F __start_kubectl k

# Unset proxy
unset http_proxy
unset HTTP_PROXY

${if isWally then ''
# Pretty Shell
if [ -z $CONTAINER_ID ]
then
  macchina
fi
'' else ""}      ";
        };

        # Fish configs
        fish = {
          enable = true;
          shellAliases = aliases;
          interactiveShellInit = ''
            set fish_greeting                     # Disable greeting
            fish_vi_key_bindings                  # Set vi mode
            ${if isWally then "macchina                              # Minimal fastfetch" else ""}

            # Kubectl krew plugin installer
            set -q KREW_ROOT; and set -gx PATH $PATH $KREW_ROOT/.krew/bin; or set -gx PATH $PATH $HOME/.krew/bin
          '';
        };
      };
    };
}
