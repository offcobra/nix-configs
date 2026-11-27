{ ... }:

{
  # Native LibreWolf managed by home-manager. Prefs go into the declared
  # profile's user.js (~/.librewolf/default/user.js), which is re-applied on
  # every startup and overrides anything stored in prefs.js.
  programs.librewolf = {
    enable = true;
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
}
