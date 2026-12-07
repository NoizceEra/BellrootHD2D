"""Build Bellroot's original Bellstrike combat face from drawn stroke paths."""
from pathlib import Path
from math import hypot, sin, pi
from shapely.geometry import Point
from shapely.ops import unary_union, transform
from shapely.affinity import affine_transform, scale
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from draw_briarhand import points, glyph

# Short, rounded letters and more open counters than a geometric bold font.
# Taller figures stay easy to read during fast stacks of damage.
PATHS = """
0: ~2.42,7.2 4.2,6.42 4.68,3.62 4.17,1.04 2.42,.32 .72,1.11 .29,3.64 .82,6.42 2.42,7.2
1: .89,5.95 2.69,7.19 2.69,.39
2: ~.55,5.75 1.48,6.96 3.29,7.04 4.35,5.79 3.77,4.31 2.17,2.93 .51,.53 / .51,.53 4.49,.53
3: ~.66,6.21 1.92,7.13 3.61,6.92 4.23,5.77 3.53,4.67 2.0,3.91 3.57,3.68 4.35,2.28 3.58,.72 1.81,.33 .59,1.07
4: 3.21,7.22 .25,2.57 4.73,2.57 / 3.62,6.80 3.62,.42
5: 4.12,6.96 1.03,6.96 .77,3.86 / ~.77,3.86 2.28,4.37 3.90,3.86 4.37,2.28 3.60,.72 1.87,.36 .62,1.01
6: ~4.06,6.47 2.70,7.12 1.31,6.28 .54,3.99 .53,1.72 1.78,.43 3.38,.56 4.4,1.99 4.03,3.48 2.66,4.17 .97,3.69
7: .44,6.99 4.53,6.99 / ~4.53,6.99 3.26,4.87 2.29,2.49 1.84,.36
8: ~2.38,4.07 .97,4.95 .89,6.18 2.34,7.19 3.79,6.63 4.04,5.45 3.49,4.55 2.38,4.07 .97,3.32 .47,2.09 1.02,.84 2.41,.38 3.94,.87 4.43,2.12 3.90,3.4 2.38,4.07
9: ~.83,.93 2.23,.34 3.66,1.28 4.36,3.78 4.38,5.75 3.08,7.09 1.46,6.92 .42,5.53 .85,4.0 2.19,3.43 3.87,3.95
A: .3,.33 2.49,6.91 4.76,.33 / 1.12,2.93 3.93,2.93
B: .62,.35 .62,6.88 / ~.62,6.88 2.8,6.88 4.12,6.17 3.96,4.77 2.82,3.81 .65,3.71 / ~2.82,3.81 4.14,3.17 4.36,1.7 3.27,.46 .59,.39
C: ~4.39,6.04 2.95,6.98 1.23,6.31 .42,4.16 .67,2.02 2.13,.39 4.34,1.1
D: .61,.37 .61,6.89 / ~.61,6.89 2.83,6.86 4.51,5.4 4.66,3.14 3.81,1.32 2.24,.44 .59,.38
E: 4.15,6.89 .62,6.89 .62,.40 4.20,.40 / .62,3.72 3.58,3.72
F: .62,.39 .62,6.89 4.14,6.89 / .62,3.81 3.65,3.81
G: ~4.55,6.08 2.98,6.99 1.25,6.31 .4,4.13 .71,1.99 2.11,.46 4.29,.81 / 4.29,.81 4.29,3.55 2.72,3.55
H: .62,.4 .62,6.89 / 4.61,.4 4.61,6.89 / .67,3.65 4.54,3.65
I: 1.42,.37 1.42,6.89 / .2,.41 2.66,.41 / .2,6.87 2.66,6.87
J: ~3.72,6.88 3.72,3.66 3.63,1.58 2.72,.49 1.36,.45 .48,1.54
K: .62,.4 .62,6.89 / 4.54,6.9 .62,3.43 / 2.31,4.88 4.71,.43
L: .66,6.88 .66,.4 4.14,.4
M: .54,.38 .73,6.89 3.23,3.76 5.70,6.89 5.96,.38
N: .58,.38 .58,6.89 4.69,.4 4.69,6.89
O: ~2.58,6.96 4.22,6.07 4.77,3.67 4.27,1.44 2.59,.34 .91,1.23 .4,3.68 .89,6.08 2.58,6.96
P: .63,.38 .63,6.88 / ~.63,6.88 2.96,6.88 4.37,6.04 4.32,4.42 3.09,3.55 .63,3.54
Q: ~2.58,6.96 4.22,6.07 4.77,3.67 4.27,1.44 2.59,.34 .91,1.23 .4,3.68 .89,6.08 2.58,6.96 / 3.06,2.12 4.87,.17
R: .63,.38 .63,6.88 / ~.63,6.88 2.96,6.88 4.37,6.04 4.32,4.42 3.09,3.55 .63,3.54 / 2.63,3.56 4.55,.37
S: ~4.24,6.14 3.10,6.89 1.61,6.81 .68,5.72 1.23,4.65 3.11,3.85 4.36,2.68 4.03,1.18 2.65,.42 1.37,.50 .43,1.17
T: .26,6.88 4.8,6.88 / 2.54,6.82 2.54,.38
U: ~.65,6.89 .65,3.05 .86,1.44 2.02,.4 3.62,.55 4.57,1.91 4.60,6.89
V: .38,6.88 2.53,.38 4.68,6.88
W: .30,6.88 1.79,.4 3.58,4.42 5.22,.4 6.81,6.88
X: .45,6.88 4.49,.42 / 4.49,6.88 .45,.42
Y: .32,6.88 2.5,3.94 4.66,6.88 / 2.5,3.94 2.5,.40
Z: .48,6.88 4.43,6.88 .48,.40 4.48,.40
"""
EXTRA = {
    "+": ".55,3.42 4.24,3.42 / 2.40,1.57 2.40,5.28",
    "-": ".6,3.49 3.55,3.49", "−": ".6,3.49 3.55,3.49",
    "!": ".78,6.89 .78,2.75 / .78,.43 .78,.48",
    ".": ".68,.43 .68,.48", ",": "~.76,.61 .74,-.1 .35,-.64",
    "×": "1,2.0 3.85,4.88 / 1,4.88 3.85,2.0",
}

def stroke(path):
    curved = path.startswith("~")
    pts = points(path.lstrip("~"), curved)
    # Subtly thicker uprights; thinner crossbars keep the bowls clear at phone size.
    circles = []
    for i, (x,y) in enumerate(pts):
        a,b = pts[max(0,i-1)], pts[min(len(pts)-1,i+1)]
        dx,dy = b[0]-a[0],b[1]-a[1]
        n = max(.001,hypot(dx,dy))
        r = .52+.18*abs(dy)/n
        if n < .12:
            r = .66
        circles.append(Point(x,y).buffer(r,quad_segs=8))
    return unary_union([*circles,*(a.union(b).convex_hull for a,b in zip(circles,circles[1:]))])

def main():
    src = dict(line.split(": ",1) for line in PATHS.strip().splitlines()) | EXTRA
    outlines = {}
    for c, raw in src.items():
        ink = unary_union([stroke(p.strip()) for p in raw.split("/")])
        # A modest forward lean is drawn into the font, not simulated by the game.
        outlines[c] = affine_transform(ink,[.92,.169,0,1,0,0]).simplify(.012,preserve_topology=True)
    for c in "abcdefghijklmnopqrstuvwxyz":
        outlines[c] = scale(outlines[c.upper()], .82,.76,origin=(0,0))
    cmap = {32:"space",160:"space"}
    glyphs = {".notdef":TTGlyphPen(None).glyph(),"space":TTGlyphPen(None).glyph()}
    metrics = {".notdef":(500,0),"space":(240,0)}
    for c, outline in outlines.items():
        n = f"uni{ord(c):04X}"
        left,_,right,_ = outline.bounds
        span = round((right-left)*100)
        width = 630 if c.isdigit() else span+104
        assert width > span, (c,width,span)
        margin = (width-span)//2
        glyphs[n] = glyph(outline, margin-round(left*100))
        metrics[n] = (width,margin)
        cmap[ord(c)] = n
    font = FontBuilder(1000,isTTF=True)
    font.setupGlyphOrder(list(glyphs))
    font.setupCharacterMap(cmap)
    font.setupGlyf(glyphs)
    font.setupHorizontalMetrics(metrics)
    font.setupHorizontalHeader(ascent=875,descent=-150)
    font.setupNameTable({"familyName":"Bellroot Bellstrike","styleName":"Bold Italic",
                         "uniqueFontIdentifier":"Bellroot Bellstrike Bold Italic 1.0",
                         "fullName":"Bellroot Bellstrike Bold Italic",
                         "psName":"BellrootBellstrike-BoldItalic","version":"Version 1.000"})
    font.setupOS2(usWeightClass=700,sTypoAscender=875,sTypoDescender=-150,usWinAscent=885,
                  usWinDescent=150,sCapHeight=750,sxHeight=570,fsSelection=33)
    # Bold + italic metadata; the slant is already in the outlines.
    font.font["head"].macStyle = 3
    font.setupPost(italicAngle=-10)
    font.font.recalcTimestamp = False
    font.font["head"].created = font.font["head"].modified = 3879657600
    out=Path(__file__).resolve().parents[1]/"art/fonts/BellrootBellstrike.ttf"
    font.save(out)
    print(f"{out.name}: {len(cmap)} mapped characters; {out.stat().st_size} bytes")

if __name__ == "__main__":
    main()
