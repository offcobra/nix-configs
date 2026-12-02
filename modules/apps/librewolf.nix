# Part of feature `apps` (home-manager). Every file defining
# flake.modules.homeManager.apps is merged into that one feature.
{
  flake.modules.homeManager.apps =
    { lib, ... }:

    let
      # Same extension set as brave.nix, pulled from addons.mozilla.org.
      # Format: "<addon guid>" = "<AMO slug>";
      extensions = {
        "uBlock0@raymondhill.net"                    = "ublock-origin";
        "{d7742d87-e61d-4b78-b8a1-b469842139fa}"     = "vimium-ff";
        "addon@darkreader.org"                       = "darkreader";
        "vpn@proton.ch"                              = "proton-vpn-firefox-extension";
        "78272b6fa58f4a1abaac99321d503a20@proton.me" = "proton-pass";
      };
    in
    {
      # Native LibreWolf managed by home-manager. Prefs go into the declared
      # profile's user.js (~/.librewolf/default/user.js), which is re-applied on
      # every startup and overrides anything stored in prefs.js.
      programs.librewolf = {
        enable = true;

        # Force-install extensions via enterprise policy (auto-updated from AMO,
        # can't be removed from the browser UI).
        policies.ExtensionSettings = lib.mapAttrs (_: slug: {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
        }) extensions;

        profiles.default = {
          id = 0;
          isDefault = true;
          settings = {
            # resistFingerprinting forces websites to `prefers-color-scheme: light`.
            # Disable it and rely on fingerprintingProtection (FPP) instead, which
            # doesn't spoof the color scheme.
            "privacy.resistFingerprinting" = false;
            "privacy.fingerprintingProtection" = true;

            # Dark mode: 0 = dark, 1 = light, 2 = follow system/browser theme
            "layout.css.prefers-color-scheme.content-override" = 0;
            "browser.theme.content-theme" = 0;
            "browser.theme.toolbar-theme" = 0;
            "ui.systemUsesDarkTheme" = 1;

            # Built-in dark theme (replaces any light colorway stored in the profile)
            "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
          };
        };
      };
    };
}
