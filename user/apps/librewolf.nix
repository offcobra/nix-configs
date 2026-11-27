{ pkgs, lib, ... }:

let
  # LibreWolf (flatpak) reads $HOME/.librewolf/librewolf.overrides.cfg, which
  # the flatpak persists at ~/.var/app/<id>/.librewolf.
  overridesDir = ".var/app/io.gitlab.librewolf-community/.librewolf";

  overrides = pkgs.writeText "librewolf.overrides.cfg" ''
    // resistFingerprinting forces websites to `prefers-color-scheme: light`.
    // Disable it and rely on fingerprintingProtection (FPP) instead, which
    // doesn't spoof the color scheme.
    defaultPref("privacy.resistFingerprinting", false);
    defaultPref("privacy.fingerprintingProtection", true);

    // Dark mode: 0 = dark, 1 = light, 2 = follow system/browser theme
    defaultPref("layout.css.prefers-color-scheme.content-override", 0);
    defaultPref("browser.theme.content-theme", 0);
    defaultPref("browser.theme.toolbar-theme", 0);
    defaultPref("ui.systemUsesDarkTheme", 1);
  '';
in
{
  # Copied, not symlinked: the flatpak sandbox can't follow links into /nix/store.
  home.activation.librewolfOverrides = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/${overridesDir}"
    run install -m 644 ${overrides} "$HOME/${overridesDir}/librewolf.overrides.cfg"
  '';
}
