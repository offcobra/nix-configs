# Feature module: Brave homepage / new tab with link cards pulled live from
# FMHY wiki sections. Enable it on a host by adding `brave-homepage` to its
# `features` list in modules/hosts/<host>/<host>.nix.
# Rows to show: ./_sections.nix. Docs and decisions: ./README.md.
{ inputs, lib, ... }:
let
  sections = import ./_sections.nix;

  requiredAttrs = [ "title" "source" "section" "count" "page" ];
  isText = value: builtins.isString value && value != "";
  isHttps = url: builtins.isString url && lib.hasPrefix "https://" url;
  show = builtins.toJSON; # safe for any value, unlike string interpolation
  validate =
    index: row:
    let
      where = "brave-homepage: _sections.nix entry ${toString index}";
      missing = builtins.filter (name: !(row ? ${name})) requiredAttrs;
    in
    if !(builtins.isAttrs row) then
      throw "${where}: expected an attribute set, got ${builtins.typeOf row}"
    else if missing != [ ] then
      throw "${where}: missing ${lib.concatStringsSep ", " missing}"
    else if !(isText row.title && isText row.section) then
      throw "${where}: title and section must be non-empty strings, got ${show row.title} / ${show row.section}"
    else if !(isHttps row.source && isHttps row.page) then
      throw "${where}: source and page must be https:// URLs, got ${show row.source} / ${show row.page}"
    else if !(builtins.isInt row.count && row.count > 0) then
      throw "${where}: count must be a positive integer, got ${show row.count}"
    else
      row;
  validateSections = lib.imap0 validate;
  validSections = validateSections sections;

  # For the check: each of these must be rejected at evaluation time.
  goodRow = {
    title = "T";
    source = "https://example.invalid/a.md";
    section = "S";
    count = 1;
    page = "https://example.invalid/a";
  };
  badRows = [
    "not a set"
    { title = "T"; }
    (goodRow // { section = ""; })
    (goodRow // { source = "http://example.invalid/a.md"; })
    (goodRow // { page = [ ]; })
    (goodRow // { count = 0; })
    (goodRow // { count = [ 5 ]; })
  ];
  rejected = row: !(builtins.tryEval (builtins.deepSeq (validateSections [ row ]) true)).success;

  # base16 palette -> CSS variables (--base00 .. --base0F)
  themeCss =
    palette:
    ":root {\n"
    + lib.concatStrings (lib.mapAttrsToList (name: hex: "  --${name}: #${hex};\n") palette)
    + "}\n";

  mkPage =
    pkgs: palette:
    pkgs.runCommandLocal "brave-homepage" {
      sectionsJs = "window.HOMEPAGE_SECTIONS = ${builtins.toJSON validSections};\n";
      themeCss = themeCss palette;
      passAsFile = [ "sectionsJs" "themeCss" ];
    } ''
      mkdir -p $out
      cp ${./page}/* $out/
      cp "$sectionsJsPath" $out/sections.js
      cp "$themeCssPath" $out/theme.css
    '';
in
{
  flake.modules.nixos.brave-homepage =
    { config, pkgs, ... }:
    let
      palette = inputs.nix-colors.colorSchemes.${config.settings.user.colorTheme}.palette;
      url = "file://${mkPage pkgs palette}/index.html";
    in
    {
      # Brave reads Chromium enterprise policies from here for every profile.
      environment.etc."brave/policies/managed/homepage.json".text = builtins.toJSON {
        HomepageLocation = url;
        HomepageIsNewTabPage = false;
        ShowHomeButton = true;
        NewTabPageLocation = url;
        RestoreOnStartup = 4; # open the URLs below
        RestoreOnStartupURLs = [ url ];
      };
    };

  # Tests (offline): nix build .#checks.x86_64-linux.brave-homepage
  perSystem =
    { pkgs, ... }:
    {
      checks.brave-homepage =
        assert lib.assertMsg (!rejected goodRow) "brave-homepage: a valid row was rejected";
        assert lib.assertMsg (lib.all rejected badRows) "brave-homepage: an invalid row was accepted";
        pkgs.runCommandLocal "brave-homepage-test" { nativeBuildInputs = [ pkgs.nodejs ]; }
          ''
            cd ${./.}
            node --test tests/homepage.test.js
            # Build the page too, so a broken _sections.nix fails the check.
            test -f ${mkPage pkgs inputs.nix-colors.colorSchemes.catppuccin-mocha.palette}/sections.js
            touch $out
          '';
    };
}
