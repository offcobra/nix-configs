# Feature module: enable it on a host by adding `locales` to its list in system/systems.nix
{
  flake.modules.nixos.locales =
    { config, ... }:

    {
      # Console Font / Layout
      console = {
        font = "Lat2-Terminus16";
        keyMap = "de";
      #   useXkbConfig = true; # use xkbOptions in tty.
      };

      # Set your time zone.
      time.timeZone = config.settings.system.timezone;

      # Select internationalisation properties.
      i18n.defaultLocale = config.settings.system.locale;

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "de_DE.UTF-8";
        LC_IDENTIFICATION = "de_DE.UTF-8";
        LC_MEASUREMENT = "de_DE.UTF-8";
        LC_MONETARY = "de_DE.UTF-8";
        LC_NAME = "de_DE.UTF-8";
        LC_NUMERIC = "de_DE.UTF-8";
        LC_PAPER = "de_DE.UTF-8";
        LC_TELEPHONE = "de_DE.UTF-8";
        LC_TIME = "de_DE.UTF-8";
      };
    };
}
