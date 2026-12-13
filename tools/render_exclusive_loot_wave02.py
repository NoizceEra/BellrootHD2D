#!/usr/bin/env python3
"""Paint small ink-outlined inventory icons for Wave 2 regional drops."""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "art" / "icons"
S = 4
INK = "#30282e"


def paint(name):
    im = Image.new("RGBA", (64 * S, 64 * S))
    d = ImageDraw.Draw(im)

    def p(seq):
        return [(int(x*S), int(y*S)) for x, y in seq]

    def poly(seq, fill):
        d.polygon(p(seq), fill=fill)
        d.line(p([*seq, seq[0]]), fill=INK, width=2*S, joint="curve")

    def line(seq, fill, width=2):
        d.line(p(seq), fill=fill, width=width*S, joint="curve")

    def oval(box, fill):
        d.ellipse(tuple(v*S for v in box), fill=fill, outline=INK, width=2*S)

    if name == "spiral_vane":
        oval((9, 10, 55, 55), "#315b72")
        for leaf in [[(32,32),(13,29),(10,21),(21,15),(28,21)],[(32,32),(33,13),(43,12),(51,20),(44,28)],[(32,32),(53,33),(51,45),(41,50),(35,42)],[(32,32),(32,50),(23,54),(15,45),(22,36)]]:
            poly(leaf, "#77d5e2")
        oval((25,25,40,40), "#dcaa62")
        oval((29,29,35,35), "#f9eab4")
        line([(14,21),(21,18),(26,23)], "#d0f9ff")
    elif name == "willow_fang":
        poly([(12,23),(28,11),(48,13),(53,20),(49,38),(39,49),(21,56),(27,44),(28,34),(25,29),(14,33)], "#d6b987")
        poly([(14,23),(26,19),(43,16),(48,21),(39,29),(27,31),(22,25),(14,30)], "#627d52")
        line([(41,29),(38,37),(33,43),(27,49)], "#f5e1ad", 3)
        line([(22,23),(30,21),(37,23)], "#a2b776")
    elif name == "fountain_patina":
        poly([(11,43),(13,28),(28,9),(44,12),(54,25),(50,48),(31,55),(16,51)], "#609a89")
        poly([(14,34),(22,24),(28,15),(41,14),(48,23),(44,32),(35,36),(30,48),(18,48)], "#a66c53")
        poly([(18,31),(28,22),(37,20),(43,24),(34,29),(27,32),(24,42),(16,45)], "#a1d7b4")
        line([(27,16),(36,14),(42,17)], "#f1c591", 2)
        line([(35,42),(39,37),(46,36)], "#b5e7c6", 2)
    else:
        poly([(13,48),(26,37),(34,24),(51,12),(48,27),(54,33),(43,37),(44,45),(30,45),(23,54)], "#81984d")
        poly([(19,48),(30,40),(40,28),(49,16),(45,30),(37,36),(32,43),(23,52)], "#d6c865")
        line([(20,49),(31,39),(41,27),(49,16)], "#f5e3a2", 2)
        poly([(12,45),(19,43),(27,46),(28,50),(23,56),(17,54),(12,51)], "#aa6c4a")
    im.resize((64, 64), Image.Resampling.LANCZOS).save(ROOT / f"{name}.png")


if __name__ == "__main__":
    for icon in ["spiral_vane", "willow_fang", "fountain_patina", "rushbarb"]:
        paint(icon)
