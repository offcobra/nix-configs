# `mkHost`: turns a host's feature list into a nixosSystem.
#
# Used by modules/hosts/<host>/<host>.nix:
#   flake.nixosConfigurations.<host> = mkHost {
#     host = "<host>";                      # uses flake.modules.nixos.<host>
#     features = with config.flake.modules.nixos; [ hyprland pipewire ... ];
#     users = { inherit (config.flake.modules.homeManager) wally; };   # default
#     extraModules = [ ];                   # e.g. modules from other flakes
#   };
#
# Every host also gets: nix-flatpak, the `settings` options and home-manager
# with the given users. Home-manager users receive the host's settings.
{ inputs, lib, config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  _module.args.mkHost =
    {
      host,
      features,
      users ? { inherit (hm) wally; },
      extraModules ? [ ],
    }:
    inputs.nixpkgs.lib.nixosSystem {
      system = config.settings.system.system;
      modules =
        [ inputs.nix-flatpak.nixosModules.nix-flatpak ]
        ++ extraModules
        ++ [ nixos.${host} ]
        ++ features
        ++ [
          nixos.settings
          inputs.home-manager.nixosModules.home-manager
          (
            { config, ... }:
            {
              home-manager = {
                # Own pkgs instance per user, configured by the HM modules
                # themselves (settings.allowedUnfree) - same as standalone.
                useGlobalPkgs = false;
                useUserPackages = false;
                # Files previously owned by a standalone generation get moved
                # aside instead of aborting the switch.
                backupFileExtension = "hm-backup";
                sharedModules = [
                  hm.settings
                  { settings = config.settings; } # hostname, git name, ... of this host
                ];
                users = lib.mapAttrs (_: module: { imports = [ module ]; }) users;
              };
            }
          )
        ];
    };
}
