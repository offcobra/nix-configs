# Part of feature `scripts` (home-manager). Every file defining
# flake.modules.homeManager.scripts is merged into that one feature.
{
  flake.modules.homeManager.scripts =
    { pkgs, ... }:

    let
      icons = import ./_noctalia_icons.nix { inherit pkgs; };
    in
    {
      home.packages = [
        # Show current time + battery as one Noctalia-styled toast
        # (bound to XF86NotificationCenter in hyprland.nix)
        (pkgs.writeShellScriptBin "show-info.sh" /*bash*/ ''
          set -uo pipefail

          ICONS=${icons}
          BAT_DIR=/sys/class/power_supply/BAT0
          ID_FILE="''${XDG_RUNTIME_DIR:-/tmp}/show-info.id"

          TITLE="$(date +%H:%M) · $(date '+%A, %d %b')"

          if [[ -r $BAT_DIR/capacity ]]; then
              BAT=$(cat "$BAT_DIR/capacity")
              STATUS=$(cat "$BAT_DIR/status")
              # "01:10:00" from acpi -> "1h 10m"
              T=$(${pkgs.acpi}/bin/acpi -b | grep -oE '[0-9]{2}:[0-9]{2}:[0-9]{2}' | head -1)
              if [[ -n $T ]]; then
                  H=$((10#''${T:0:2})); M=$((10#''${T:3:2}))
                  if (( H > 0 )); then T="''${H}h ''${M}m"; else T="''${M}m"; fi
              fi

              case $STATUS in
                  Charging)
                      ICON=$ICONS/battery-charging.svg
                      BODY="Battery ''${BAT}% · charging''${T:+, full in $T}" ;;
                  Full|"Not charging")
                      ICON=$ICONS/plug.svg
                      BODY="Battery ''${BAT}% · plugged in" ;;
                  *)
                      if   (( BAT <= 10 )); then ICON=$ICONS/battery-critical.svg
                      elif (( BAT <= 20 )); then ICON=$ICONS/battery-low.svg
                      elif (( BAT <= 25 )); then ICON=$ICONS/battery-1.svg
                      elif (( BAT <= 50 )); then ICON=$ICONS/battery-2.svg
                      elif (( BAT <= 75 )); then ICON=$ICONS/battery-3.svg
                      else                       ICON=$ICONS/battery-4.svg
                      fi
                      BODY="Battery ''${BAT}%''${T:+ · about $T left}" ;;
              esac
          else
              ICON=$ICONS/clock.svg
              BODY=$(date +%d.%m.%Y)
          fi

          # Replace the previous toast on repeated presses instead of stacking
          OLD=$(cat "$ID_FILE" 2>/dev/null || echo 0)
          ${pkgs.libnotify}/bin/notify-send -a "System" -u low -t 4000 -i "$ICON" \
              -r "$OLD" -p "$TITLE" "$BODY" > "$ID_FILE"
        '')

        # Shell Scripts
        (pkgs.writeShellScriptBin "airplane-mode" ''
          #!/bin/sh
          connectivity="$(nmcli n connectivity)"
          if [ "$connectivity" == "full" ]
          then
              notify-send -t 2000 "Network Status" "[CRITICAL] Airplane Mode: ON !!!"
              nmcli n off
          else
              notify-send -t 2000 "Network Status" "[CRITICAL] Airplane Mode: OFF !!!"
              nmcli n on
          fi
        '')
      ];
    };
}
