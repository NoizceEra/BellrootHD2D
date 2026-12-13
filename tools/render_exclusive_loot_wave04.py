"""Original inventory drop icons for Bellroot's fourth regional wave."""
from argparse import ArgumentParser
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1] / "art" / "icons"
NAMES = ("loose_slate_cog", "comb_plume", "glasslily_film",
         "gilt_hedge_sprig", "veinlight_scale", "sunseed_floss")
S = 4
INK = "#302832"


def paint(name):
    im = Image.new("RGBA", (64 * S, 64 * S))
    d = ImageDraw.Draw(im)

    def coords(seq):
        return [(round(x * S), round(y * S)) for x, y in seq]

    def line(seq, color, width=1.5):
        d.line(coords(seq), fill=color, width=round(width * S), joint="curve")

    def poly(seq, color, width=2):
        d.polygon(coords(seq), fill=color)
        if width:
            line([*seq, seq[0]], INK, width)

    def oval(box, color, outline=INK, width=2):
        d.ellipse(tuple(round(v * S) for v in box), fill=color,
                  outline=outline, width=round(width * S))

    def glint(x, y, color, s=4):
        poly([(x, y-s), (x+s*.27, y-s*.27), (x+s, y),
              (x+s*.27, y+s*.27), (x, y+s), (x-s*.27, y+s*.27),
              (x-s, y), (x-s*.27, y-s*.27)], color, 0)

    if name == "loose_slate_cog":
        poly([(11,13),(25,12),(25,7),(38,7),(39,12),(53,12),(52,25),(57,25),(57,38),(51,39),(52,52),(39,51),(38,57),(25,57),(24,51),(12,52),(12,38),(7,38),(8,24),(12,25)], "#4c5867")
        poly([(13,15),(26,14),(28,9),(36,9),(37,14),(50,14),(50,26),(53,27),(53,34),(48,35),(48,47),(36,46),(35,51),(28,50),(28,46),(15,47),(15,36),(11,35),(11,26),(15,26)], "#76848f", 0)
        line([(14,16),(22,16),(24,19),(30,17),(38,18),(47,16)], "#a9b1b2")
        line([(15,44),(22,41),(24,37)], "#53606c")
        oval((20,20,45,45), "#a86f46")
        oval((23,23,41,41), "#e1b75e", "#86573e", 1.2)
        oval((28,27,37,37), "#454249", "#76513d", 1)
        line([(25,32),(26,29),(30,26),(35,26)], "#ffdf8a")
        line([(46,28),(43,34),(48,38)], "#424954", 1.4)
        glint(46,16,"#e5c27e",3)
    elif name == "comb_plume":
        poly([(11,52),(17,42),(17,32),(20,23),(32,14),(42,11),(53,8),(56,14),(53,23),(49,31),(51,33),(44,38),(41,44),(36,44),(35,51),(24,53),(18,58)], "#304967")
        poly([(20,42),(21,31),(26,24),(36,16),(50,13),(53,12),(49,23),(44,29),(46,32),(39,35),(37,41),(31,44),(31,48),(21,51)], "#476cad", 0)
        poly([(31,22),(37,17),(49,13),(50,10),(55,9),(56,15),(52,21),(47,21),(42,25),(39,24),(35,28)], "#dfad57")
        line([(15,54),(23,46),(29,39),(35,32),(44,26)], "#91c9e4", 1.8)
        line([(23,30),(28,25),(33,24)], "#6fa6cd")
        line([(29,36),(33,36),(38,31)], "#76aadb")
        line([(40,18),(47,16),(52,12)], "#ffe197")
        glint(11,29,"#e5bf73",3)
    elif name == "glasslily_film":
        poly([(9,29),(20,15),(39,10),(53,17),(55,31),(46,41),(46,49),(32,55),(14,52),(14,43),(7,36)], "#5b8e74")
        poly([(11,30),(22,17),(39,13),(50,19),(50,30),(42,40),(44,46),(30,51),(17,48),(17,40),(11,36)], "#8270b3", 1.3)
        poly([(16,29),(24,20),(38,16),(48,20),(39,25),(35,34),(30,37),(18,35)], "#b7a0d4", 0)
        poly([(18,38),(30,39),(40,34),(41,28),(49,22),(49,29),(40,39),(42,46),(31,49),(19,46)], "#635595", 0)
        line([(12,31),(18,34),(19,39),(19,45),(28,47)], "#cab7e2")
        line([(19,22),(26,19),(35,17)], "#f1d7f0")
        line([(31,53),(44,48),(44,42),(50,37)], "#b5cb88", 1.9)
        glint(36,25,"#f2dbf2",5)
    elif name == "gilt_hedge_sprig":
        line([(12,54),(23,45),(30,33),(39,23),(44,14)], INK, 5)
        line([(12,53),(24,44),(31,33),(38,24),(43,16)], "#aa8b50", 2.5)
        poly([(23,44),(13,43),(7,35),(7,27),(16,30),(24,37),(27,42)], "#61824f")
        poly([(27,42),(33,35),(43,37),(49,35),(47,44),(40,50),(33,50)], "#68905c")
        poly([(32,31),(23,30),(17,23),(17,16),(25,19),(30,22),(35,27)], "#87a563")
        line([(10,33),(16,37),(22,41)], "#adbe76")
        line([(32,46),(37,43),(44,42)], "#b5c582")
        poly([(35,20),(36,13),(40,12),(43,7),(48,11),(53,11),(54,15),(57,20),(52,24),(49,29),(44,26),(39,27)], "#d7a64e")
        oval((40,14,52,23), "#edca71", "#a67342", 1.2)
        oval((44,15,49,22), "#524064", "#8c633f", 1.2)
        oval((45,16,47,18), "#ffecc4", None)
        glint(54,33,"#eac871",3)
    elif name == "veinlight_scale":
        poly([(10,38),(14,25),(25,17),(31,9),(44,8),(53,14),(55,25),(51,40),(42,47),(26,55),(15,52),(8,45)], "#394754")
        poly([(12,38),(17,27),(28,20),(36,12),(43,11),(51,16),(50,24),(43,26),(33,36),(21,45),(12,44)], "#53626b", 0)
        poly([(24,49),(29,40),(38,34),(42,34),(49,26),(53,24),(49,38),(41,44)], "#2e3d49", 0)
        line([(12,43),(17,37),(22,38),(28,31),(34,31),(37,23),(44,21),(49,15)], "#253b47", 5)
        line([(12,43),(17,37),(22,38),(28,31),(34,31),(37,23),(44,21),(49,15)], "#5be0be", 2.6)
        line([(27,32),(25,27),(29,23)], "#7cf2cf", 1.5)
        line([(38,24),(42,29),(46,29)], "#57bcaa", 1.7)
        line([(16,29),(22,25),(26,24)], "#869590")
        glint(36,21,"#dcfff1",3)
    elif name == "sunseed_floss":
        poly([(15,35),(11,28),(13,22),(18,20),(19,15),(26,13),(29,9),(36,9),(41,15),(48,15),(53,20),(53,26),(57,30),(52,36),(46,36),(42,40),(34,39),(29,42),(22,37)], "#ae7d57")
        poly([(14,28),(16,24),(21,24),(22,18),(28,18),(31,12),(35,12),(39,17),(46,18),(50,21),(50,26),(54,30),(47,32),(43,36),(37,34),(32,39),(26,37),(24,32),(19,35)], "#f3db9a", 0)
        poly([(21,24),(24,20),(29,20),(32,14),(35,14),(36,21),(42,20),(45,22),(42,26),(47,28),(42,31),(37,27),(33,32),(28,29),(24,31)], "#fff0bf", 0)
        line([(33,32),(35,38),(36,44)], INK, 2.2)
        poly([(37,40),(44,41),(48,47),(44,53),(36,56),(31,54),(31,49)], "#ba773e")
        poly([(38,43),(44,43),(45,47),(40,51),(34,52),(34,49)], "#e7ac5b", 0)
        line([(37,46),(41,45)], "#ffdc88")
        glint(52,42,"#dbab60",3.4)
    else:
        raise KeyError(name)
    return im.resize((64, 64), Image.Resampling.LANCZOS)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--preview", type=Path, help="Optional external contact sheet")
    args = parser.parse_args()
    cards = Image.new("RGB", (504, 353), "#efe5cf")
    pen = ImageDraw.Draw(cards)
    font = ImageFont.load_default(size=15)
    for i, name in enumerate(NAMES):
        art = paint(name)
        a = art.getchannel("A")
        assert art.size == (64, 64) and a.getextrema() == (0, 255)
        xmin, ymin, xmax, ymax = a.getbbox()
        assert min(xmin, ymin, 64-xmax, 64-ymax) >= 2, (name, a.getbbox())
        art.save(ROOT / f"{name}.png", optimize=True)
        col, row = i % 3, i // 3
        x, y = 12 + col * 164, 12 + row * 171
        pen.rounded_rectangle((x, y, x+151, y+154), 12, "#e2d4ba", "#baa68e", 1)
        magnified = art.resize((108, 108), Image.Resampling.NEAREST)
        cards.paste(magnified, (x+22, y+11), magnified)
        pen.text((x+76, y+137), name.replace("_", " ").title(), "#382d31", font, anchor="mm")
    if args.preview is not None:
        cards.save(args.preview)


if __name__ == "__main__":
    main()
