# Part of feature `shell` (home-manager). Every file defining
# flake.modules.homeManager.shell is merged into that one feature.
{
  flake.modules.homeManager.shell =
    { config, pkgs, ... }:

    {
      # Enable distrobox
      programs.distrobox.enable = true;

      # List of secondary Applications
      home.packages = with pkgs; [
        # Nix helper
        nh
        cowsay
        cava

        # Rust cli tools
        fd
        eza
        dysk
        procs
        lolcat
        dust
        ripgrep
        tealdeer

        # GO cli tools
        duf
        gdu

        # pdf
        pdftk

        # crypto
        cointop

        # viu or chafa
        # for terminal image rendering
        chafa

        # Virt / Container tools
        #distrobox

        # Network
        dig
        nmap
        curl
        wget
        whois
        rustscan
        traceroute
        iproute2
        openssh

        # More tools
        htop
        killall
        #ventoy
        pciutils
        bottom
        macchina

        # cli tools
        jq
        cloc
        unzip
        git-filter-repo

        # Programming languages
        # Python
        python3
      ];

      programs = {

        # Git Version Control
        git = {
          enable = true;
          settings = {
            user = {
              name = config.settings.user.name;
              email = config.settings.user.email;
            };
          };
        };

        # Bat a Better Cat
        bat = {
          enable = true;
          config = {
            pager = "less -FR";
            # Named `catppuccin` because nixvim's catppuccin colorscheme exports
            # BAT_THEME=catppuccin to shells started inside nvim.
            theme = "catppuccin";
          };
          themes.catppuccin = {
            src = pkgs.fetchFromGitHub {
              owner = "catppuccin";
              repo = "bat";
              rev = "6810349b28055dce54076712fc05fc68da4b8ec0";
              hash = "sha256-lJapSgRVENTrbmpVyn+UQabC9fpV1G1e+CdlJ090uvg=";
            };
            file = "themes/Catppuccin Mocha.tmTheme";
          };
          extraPackages = with pkgs.bat-extras; [
            batdiff
            batman
            batwatch
          ];
        };

        # Newsfeed
        # TODO add theme + feeds...
        newsboat = {
          enable = true;
          urls = [
            {
              tags = [ "Linux" ];
              url = "https://archlinux.org/feeds/news/";
            }
          ];
        };
      };
    };
}
