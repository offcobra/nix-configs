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
        # Battery watcher: Noctalia-styled notifications (shell icons + palette,
        # urgency levels, replaces its previous toast instead of stacking).
        (pkgs.writeShellScriptBin "watch_battery" /*bash*/ ''
          set -uo pipefail

          NOTIFY_SEND=${pkgs.libnotify}/bin/notify-send
          ICONS=${icons}
          BAT_DIR=/sys/class/power_supply/BAT0
          NOTIFY_ID=0

          # Rough time left from energy_now / power_now, e.g. "1h 23m"
          time_left() {
              local e p mins
              e=$(cat "$BAT_DIR/energy_now" 2>/dev/null) || return
              p=$(cat "$BAT_DIR/power_now" 2>/dev/null) || return
              (( p > 0 )) || return
              mins=$(( e * 60 / p ))
              if (( mins >= 60 )); then echo "$((mins / 60))h $((mins % 60))m"; else echo "''${mins}m"; fi
          }

          # Fill-level icon matching the bar: 1-4 bars
          level_icon() {
              if   (( $1 <= 25 )); then echo "$ICONS/battery-1.svg"
              elif (( $1 <= 50 )); then echo "$ICONS/battery-2.svg"
              elif (( $1 <= 75 )); then echo "$ICONS/battery-3.svg"
              else                      echo "$ICONS/battery-4.svg"
              fi
          }

          notify() { # urgency timeout icon title body
              NOTIFY_ID=$("$NOTIFY_SEND" -a "Battery" -u "$1" -t "$2" -i "$3" \
                  -r "$NOTIFY_ID" -p "$4" "$5" 2>/dev/null || echo "$NOTIFY_ID")
          }

          while true; do
              BAT=$(cat "$BAT_DIR/capacity")
              STATUS=$(cat "$BAT_DIR/status")          # Charging / Discharging / Full / Not charging
              LEFT=$(time_left)
              LEFT=''${LEFT:+ · about $LEFT left}

              if [[ $STATUS == "Discharging" ]]; then
                  if   (( BAT <= 10 )); then
                      notify critical 0 "$ICONS/battery-critical.svg" "Battery critical" "''${BAT}%''${LEFT}. Plug in now."
                      TIMER=120
                  elif (( BAT <= 20 )); then
                      notify normal 6000 "$ICONS/battery-low.svg" "Battery low" "''${BAT}%''${LEFT}. Plug in soon."
                      TIMER=240
                  elif (( BAT <= 30 )); then
                      notify low 4000 "$(level_icon "$BAT")" "Battery at ''${BAT}%" "Running low''${LEFT}."
                      TIMER=600
                  else
                      notify low 3000 "$(level_icon "$BAT")" "Battery at ''${BAT}%" "On battery''${LEFT}."
                      TIMER=1800
                  fi
              else
                  # Plugged in: no warnings needed, just check again later
                  TIMER=600
              fi

              echo "watch_battery: ''${BAT}% ''${STATUS}, next check in ''${TIMER}s"
              sleep "$TIMER"
          done
        '')
      ];
    };
}
