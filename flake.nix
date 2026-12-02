{

  description = "OffTheWall's System Definitions";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    #nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    #home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-colors.url = "github:misterio77/nix-colors";
    hyprland.url = "github:hyprwm/Hyprland";
    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };
    nixvim.url = "github:nix-community/nixvim";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  # Outputs are assembled by flake-parts (dendritic pattern):
  # every .nix file under ./modules is a flake-parts module and is imported
  # automatically. Hosts live in ./modules/hosts, users in ./modules/users,
  # global settings in ./modules/settings.nix. See README.md.
  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        # Provides the `flake.modules.<class>.<name>` option
        flake-parts.flakeModules.modules
        # Declares `flake.homeConfigurations` so several files can add to it
        inputs.home-manager.flakeModules.home-manager
        # Auto-import every module (paths containing `/_` are skipped)
        (inputs.import-tree ./modules)
      ];
    };
}
