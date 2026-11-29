{ pkgs }:

# Icons taken from Noctalia's own Tabler icon font and coloured with its
# built-in palette (see ~/.config/noctalia/colors.json), so script
# notifications look like the rest of the shell.
# Each entry: <file name> <codepoint> <colour>
let
  colors = {
    error     = "#fd4663"; # mError
    primary   = "#fff59b"; # mPrimary
    tertiary  = "#9bfece"; # mTertiary
    onSurface = "#f3edf7"; # mOnSurface
  };
in
pkgs.runCommand "noctalia-notify-icons" {
  nativeBuildInputs = [ (pkgs.python3.withPackages (p: [ p.fonttools ])) ];
} ''
  mkdir -p $out
  python3 ${pkgs.writeText "mkicons.py" ''
    import sys, os
    from fontTools.ttLib import TTFont
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.boundsPen import BoundsPen

    font, out = sys.argv[1], sys.argv[2]
    f = TTFont(font)
    gs, cmap = f.getGlyphSet(), f.getBestCmap()
    for spec in sys.argv[3:]:
        name, cp, col = spec.split()
        g = gs[cmap[int(cp, 16)]]
        pen, bp = SVGPathPen(gs), BoundsPen(gs)
        g.draw(pen); g.draw(bp)
        x0, y0, x1, y1 = bp.bounds
        size = max(x1 - x0, y1 - y0) * 1.15
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        vb = f"{cx - size/2:.1f} {-cy - size/2:.1f} {size:.1f} {size:.1f}"
        with open(os.path.join(out, name + ".svg"), "w") as fh:
            fh.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" '
                     f'width="128" height="128"><path transform="scale(1,-1)" '
                     f'fill="{col}" d="{pen.getCommands()}"/></svg>\n')
  ''} ${pkgs.noctalia}/share/noctalia/assets/fonts/noctalia-tabler.ttf $out \
    "battery-critical EA34 ${colors.error}" \
    "battery-low      EA2F ${colors.primary}" \
    "battery-1        EA2F ${colors.onSurface}" \
    "battery-2        EA30 ${colors.onSurface}" \
    "battery-3        EA31 ${colors.onSurface}" \
    "battery-4        EA32 ${colors.onSurface}" \
    "battery-charging EA33 ${colors.tertiary}" \
    "plug             F00A ${colors.tertiary}" \
    "clock            EA70 ${colors.onSurface}"
''
