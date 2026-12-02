# Part of feature `scripts` (home-manager). Every file defining
# flake.modules.homeManager.scripts is merged into that one feature.
{
  flake.modules.homeManager.scripts =
    { pkgs, ... }:

    {
      home.packages = [
        # ShellScript to kill Hyprland
        (pkgs.writeShellScriptBin "kill-wm.sh" /*bash*/ ''

          echo "### === --->>> Killing all Window Manager Apps..."

          apps=(noctalia emacs zapzap signal watch_battery)
          session=Hyprland

          notify-send -t 2000 "Session-Manager" "Killing $session & Apps..."

          for app in "''${apps[@]}"
          do
            echo "$app -> $(pgrep $app)"
            kill -9 $(pgrep $app) &
          done

          kill -9 $(pgrep $session)

          echo "### === --->>> Hyprland is dead..."
        '')
      ];
    };
}
