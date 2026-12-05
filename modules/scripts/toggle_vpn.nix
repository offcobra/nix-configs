# Part of feature `scripts` (home-manager). Every file defining
# flake.modules.homeManager.scripts is merged into that one feature.
#
# toggle-vpn.py: Proton VPN toggle through the Noctalia launcher (like websearch).
#   - connected    -> disconnect
#   - disconnected -> pick a country in `noctalia dmenu`, connect in background
# Needs the NixOS feature `protonvpn` on the host and a one-time sign-in
# (`protonvpn-signin "<Proton Pass item>"` or `protonvpn signin <user>`).
{
  flake.modules.homeManager.scripts =
    { pkgs, ... }:

    let
      toggle-vpn = pkgs.writers.writePython3Bin "toggle-vpn.py" { flakeIgnore = [ "E501" ]; } /*python*/''
        import os
        import subprocess
        import sys

        NOTIFY = "${pkgs.libnotify}/bin/notify-send"
        if os.environ.get("XDG_SESSION_TYPE") == "wayland":
            DMENU = ["noctalia", "dmenu", "-p"]
        else:
            DMENU = ["rofi", "-dmenu", "-i", "-p"]

        QUICK = "󰓅  Fastest server"
        # Used when the CLI can't list countries (e.g. not signed in yet)
        FALLBACK = {
            "Austria": "AT", "Belgium": "BE", "Bulgaria": "BG",
            "Croatia": "HR", "Cyprus": "CY", "Czechia": "CZ",
            "Denmark": "DK", "Estonia": "EE", "Finland": "FI",
            "Germany": "DE", "Greece": "GR", "Hungary": "HU", "Italy": "IT",
            "Luxembourg": "LU", "Moldova": "MD", "North Macedonia": "MK",
            "Norway": "NO", "Poland": "PL", "Portugal": "PT",
            "Romania": "RO", "Serbia": "RS", "Slovakia": "SK",
            "Slovenia": "SI", "South Africa": "ZA", "Spain": "ES",
            "Sweden": "SE", "Switzerland": "CH", "Turkey": "TR",
            "Vietnam": "VN",
        }
        SIGNIN_HINT = ("Run once in a terminal:\n"
                       "protonvpn-signin \"<Proton Pass item>\"")


        def notify(text, urgency="normal"):
            """ Send a desktop notification (shown by Noctalia) """
            subprocess.run(
                [NOTIFY, "-a", "Proton VPN", "-u", urgency, "-t", "6000",
                 "󰖂  Proton VPN", text],
                check=False,
            )


        def protonvpn(*args, timeout=90):
            """ Run the protonvpn CLI, return (ok, output) """
            try:
                res = subprocess.run(
                    ["protonvpn", *args], capture_output=True, text=True,
                    timeout=timeout,
                )
            except FileNotFoundError:
                return False, "protonvpn CLI not installed (feature `protonvpn`)"
            except subprocess.TimeoutExpired:
                return False, "protonvpn timed out"
            out = (res.stdout + res.stderr).strip()
            return res.returncode == 0, out


        def status():
            """ Parse `protonvpn status` into a dict (status, server) """
            ok, out = protonvpn("status", timeout=30)
            info = {}
            for line in out.splitlines():
                key, sep, val = line.partition(":")
                if sep:
                    info[key.strip().lower()] = val.strip()
            return (info if ok and "status" in info else None), out


        def countries():
            """ {name: code} from `protonvpn countries list` (tabulate table) """
            ok, out = protonvpn("countries", "list", timeout=30)
            found, in_table = {}, False
            for line in out.splitlines() if ok else []:
                if line.startswith("---"):
                    in_table = True
                    continue
                parts = line.rsplit(None, 1)
                if in_table and len(parts) == 2 and len(parts[1]) == 2:
                    found[parts[0].strip()] = parts[1]
            return found or FALLBACK


        def dmenu(items, prompt):
            res = subprocess.run(
                [*DMENU, prompt], input="\n".join(items),
                capture_output=True, text=True, check=False,
            )
            return res.stdout.strip()


        def signin_needed(out):
            return "sign in" in out.lower()


        def main():
            info, out = status()
            if info is None:
                notify(f"Can't read VPN status:\n{out}", "critical")
                sys.exit(1)

            if info["status"].lower() == "connected":
                ok, out = protonvpn("disconnect")
                if ok:
                    notify(f"󰖃  Disconnected from {info.get('server', '?')}")
                else:
                    notify(f"Disconnect failed:\n{out}", "critical")
                return

            names = countries()
            choice = dmenu([QUICK, *sorted(names)], "Proton VPN country:")
            if not choice:
                return
            if choice == QUICK:
                args, where = [], "fastest server"
            elif choice in names:
                args, where = ["--country", names[choice]], choice
            else:
                notify(f"Unknown country: {choice}", "critical")
                return

            notify(f"Connecting to {where}...")
            ok, out = protonvpn("connect", *args)
            # Success is only certain if the CLI reports the new connection
            # (e.g. a free plan refusing a country still exits 0)
            lines = [ln for ln in out.splitlines()
                     if ln.startswith(("Connected to", "Your new IP"))]
            if ok and lines:
                notify("󰖂  " + "\n".join(lines))
            elif signin_needed(out):
                notify(f"Not signed in.\n{SIGNIN_HINT}", "critical")
            else:
                notify(f"Connect failed:\n{out}", "critical")


        if __name__ == "__main__":
            main()
      '';
    in
    {
      home.packages = [ toggle-vpn ];
    };
}
