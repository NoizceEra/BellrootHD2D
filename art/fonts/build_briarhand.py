"""Build Bellroot's Briarhand font from a freely licensed, hand-drawn serif base.

Source: Dan Sayers' Averia Serif Libre (SIL OFL 1.1).
Briarhand is a distinctly renamed, reworked adaptation for the Bellroot
story-book prototype; the original image specimen is a visual reference,
not an existing installable typeface. Do not remove the OFL license.
"""
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables.ttProgram import Program
from fontTools.pens.ttGlyphPen import TTGlyphPen
import math

folder = Path(__file__).parent
source_names = {"Regular": "_base_regular.ttf", "Bold": "_base_bold.ttf"}
for style, name in source_names.items():
    font = TTFont(folder / name)
    glyph_table = font["glyf"]
    cmap = font.getBestCmap()
    basic = {glyph for code, glyph in cmap.items() if 33 <= code <= 126}
    for glyph_name in basic:
        glyph = glyph_table[glyph_name]
        if glyph.isComposite() or not glyph.numberOfContours:
            continue
        coords, ends, flags = glyph.getCoordinates(glyph_table)
        # Small, repeatable irregularity: hand-cut terminals instead of
        # mathematically regular Bézier joins. Keep counters legible.
        seed = sum((i + 1) * ord(ch) for i, ch in enumerate(glyph_name))
        amount = 8.5 if glyph_name in ("B", "R", "a", "e", "h", "r", "t") else 4.8
        for i, (x, y) in enumerate(coords):
            wobble_x = amount * math.sin(y / 157.0 + seed * 0.031)
            wobble_y = amount * 0.73 * math.sin(x / 193.0 + seed * 0.019)
            coords[i] = (round(x + wobble_x), round(y + wobble_y))
        glyph.coordinates = coords
        glyph.recalcBounds(glyph_table)
        glyph.program = Program()
    # Modified outlines are unhinted to avoid using obsolete control points.
    for table in ("fpgm", "prep", "cvt "):
        if table in font:
            del font[table]
    font["head"].flags &= ~0x0008
    # Renaming is required by the Reserved Font Name condition of the OFL.
    family = "Briarhand"
    names = {
        1: family,
        2: style,
        3: f"Briarhand {style} 1.0; Bellroot; 2026",
        4: f"{family} {style}",
        5: "Version 1.000",
        6: f"Briarhand-{style}",
        8: "Bellroot adaptation of Dan Sayers' Averia Serif Libre",
        9: "Bellroot design adaptation; original typeface by Dan Sayers",
        16: family,
        17: style,
    }
    for nid, value in names.items():
        for platform, encoding, language in [(3, 1, 0x409), (1, 0, 0)]:
            font["name"].setName(value, nid, platform, encoding, language)
    # Keep the source copyright and license texts exactly intact.
    font["OS/2"].usWeightClass = 700 if style == "Bold" else 400
    output = folder / f"Briarhand-{style}.ttf"
    font.save(output, reorderTables=True)
    reopened = TTFont(output)
    actual = reopened.getBestCmap()
    required = "Bellroot A Bellkeeper's Tale Chimecross Cloudgrove 0123456789!?()[]+-/:.,"
    missing = sorted({c for c in required if ord(c) not in actual})
    if missing:
        raise RuntimeError(f"Missing glyphs: {missing}")
    print(f"{output.name}: {output.stat().st_size} bytes, {len(actual)} encoded glyphs, font family Briarhand")
