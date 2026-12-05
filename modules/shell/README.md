# My Shell Documentation

Short Documentation for my shell Environment.

Currently 2 Shells installed:
- `Bash`
- `Fish`

## Tools

1. macchina (fastfetch replacement)
2. starship (prompt PS1)
3. fzf (fuzzy finder)
4. tmux (multiplexer)
5. herdr (terminal workspace / multiplexer)
6. zoxide (better cd command)
7. distrobox (containers)
8. NVim (NixVim => Main Editor)

    => Some more [Tools](tools.nix)


## Shell Aliases

```Bash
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
    ll = "eza -la --color=always --group-directories-first --group --icons";
    la = "eza -a --color=always --group-directories-first --group --icons";
    lt = "eza -aT --color=always --group-directories-first";
    ls = "eza --color=always --group-directories-first --icons";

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
    os-rebuild = "nh os switch --ask --update";   # system + home-manager
    hm-rebuild = "nh home switch";                # standalone home-manager (WSL / fallback)
    nix-clean = "nh clean ${mod} --keep ${keep}"; # wally: all / keep 3, ppuscasu: user / keep 2

    # Ollama AI Chat
    ai = "ollama run gemma3:latest";
    ai-big = "ollama run llama3.3";

    # Update whole System
    update = "${update_cmd}";  # wally: os-rebuild && nix-clean
                               # else:  apt upgrade + nh home switch --update + nix-clean

    # Update Arch mirror
    umirror = "sudo reflector --country Germany --sort score -f 10 -l 100 --save /etc/pacman.d/mirrorlist";

    # Testing commands...
    gping = "ping www.google.com";
    mic = "arecord -vvv -f dat /dev/null";

    # Homelab
    homelab = "ssh wally@192.168.122.2";
```

Extra aliases (WSL helpers, python venv, `start-ai`) come with the `dev-tools`
feature, see [../dev-tools.nix](../dev-tools.nix); kubectl aliases live in
[../kubectl](../kubectl).

More definitions & configs in [Shell Stuff](shell.nix) .

All files in this folder add to the `shell` home-manager feature; `shell.nix`
also pulls in the `nvim`, `scripts` and `kubectl` features.

## Helper Functions

These are some useful helper functions in `Bash` (e.g. `extract`) => [Scripts](../scripts/scripts.nix)

---
