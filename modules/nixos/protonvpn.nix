# Feature module: Proton VPN CLI (official `protonvpn` command), no keyring.
# Enable it on a host by adding `protonvpn` to its `features` list in
# modules/hosts/<host>/<host>.nix. The toggle script lives in
# modules/scripts/toggle_vpn.nix (SUPER+T, N).
#
# Session storage: the CLI normally keeps its session in a Secret Service
# keyring (gnome-keyring, KWallet, ...). We don't run one; instead the CLI is
# forced to Proton's own file backend, which stores the session token (not
# the password) in ~/.config/Proton/VPN/keyring-*.json (directory mode 0700).
#
# Sign in once with credentials from Proton Pass:
#   pass-cli login                          # once, opens a web login
#   protonvpn-signin "<Pass item title>"    # user, password (+ TOTP) from Pass
# or manually: protonvpn signin <user>
{
  flake.modules.nixos.protonvpn =
    { pkgs, ... }:

    let
      # protonvpn, pinned to the file keyring backend (proton-core's
      # `json` keyring) so it never depends on / switches to a Secret Service
      protonvpn = pkgs.symlinkJoin {
        name = "proton-vpn-cli-filekeyring";
        paths = [ pkgs.proton-vpn-cli ];
        nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
        postBuild = ''
          wrapProgram $out/bin/protonvpn \
            --set PROTON_LOADER_OVERRIDES keyring=json
        '';
      };

      # One-time sign-in with credentials pulled from Proton Pass
      protonvpn-signin = pkgs.writeShellApplication {
        name = "protonvpn-signin";
        runtimeInputs = [ protonvpn pkgs.proton-pass-cli pkgs.util-linux ];
        text = /*bash*/ ''
          if [ $# -ne 1 ]; then
            echo "Usage: protonvpn-signin \"<Proton Pass item title>\"" >&2
            echo "  (log in to Proton Pass first: pass-cli login)" >&2
            exit 1
          fi
          item="$1"

          if ! pass-cli info >/dev/null 2>&1; then
            echo "Not logged in to Proton Pass, run: pass-cli login" >&2
            exit 1
          fi

          field() { pass-cli item view --item-title "$item" --field "$1" 2>/dev/null || true; }
          user="$(field username)"
          [ -n "$user" ] || user="$(field email)"
          pass="$(field password)"
          if [ -z "$user" ] || [ -z "$pass" ]; then
            echo "Item '$item' has no username/email or password field" >&2
            exit 1
          fi

          # Optional TOTP stored in the same item ("<field>: <code>")
          code="$(pass-cli item totp --item-title "$item" 2>/dev/null | head -n1 | awk '{print $NF}' || true)"

          echo "Signing in to Proton VPN as $user ..."
          # setsid: no controlling terminal, so the CLI's hidden prompts
          # (password, 2FA code) read from stdin instead of /dev/tty
          if [ -n "$code" ]; then
            printf '%s\n%s\n' "$pass" "$code" | setsid -w protonvpn signin --totp "$user"
          else
            printf '%s\n' "$pass" | setsid -w protonvpn signin "$user"
          fi
        '';
      };
    in
    {
      # The CLI creates its connections through NetworkManager (enabled on
      # every host that uses this feature); WireGuard also needs
      # networking.firewall.checkReversePath = "loose", which these hosts
      # already have.
      environment.systemPackages = [
        protonvpn
        protonvpn-signin
        pkgs.proton-pass-cli
      ];
    };
}
