"""Original inventory drop icons for Bellroot's third regional wave."""
from argparse import ArgumentParser
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1] / "art" / "icons"
NAMES = ("burrow_wax", "hushdown_tuft", "amber_reedglass",
         "lapis_drumskin", "fossil_frond", "thistle_fleece")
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

    if name == "burrow_wax":
        # Broken honeywax puck with a mushroom-like pooled lip and burnt wick.
        poly([(9,44),(12,36),(17,33),(18,24),(22,17),(38,16),(46,22),
              (48,36),(55,41),(54,48),(44,54),(25,56),(13,52)], "#a96151")
        poly([(12,42),(16,38),(23,36),(23,30),(28,32),(34,30),(36,34),
              (43,34),(47,37),(52,42),(47,47),(35,50),(19,48)], "#dc954c", 0)
        poly([(18,25),(21,20),(28,17),(39,18),(45,22),(44,31),(41,32),
              (38,27),(32,31),(31,39),(27,41),(24,37),(24,29),(19,31)], "#f3bb61")
        oval((21,17,44,26), "#ffdc83", "#9e5f47", 1.4)
        line([(32,21),(33,15),(32,12),(35,8)], INK, 2.2)
        line([(35,8),(37,7)], "#c07f54", 1.3)
        line([(15,43),(22,46),(28,46)], "#f3c673", 1.4)
        glint(49,21,"#f7cc72",3.5)
    elif name == "hushdown_tuft":
        # A folded glider-shaped ear dispersing into cool air.
        poly([(13,47),(13,38),(17,30),(24,26),(33,24),(41,19),(53,8),
              (56,14),(53,27),(46,39),(38,47),(39,51),(29,50),(24,56)], "#7292bd")
        poly([(15,40),(18,32),(26,28),(37,26),(45,21),(52,13),(49,26),
              (42,37),(33,41),(28,47),(26,42),(20,48)], "#abe1e6", 0)
        poly([(26,35),(35,31),(43,25),(48,19),(45,28),(40,33),(32,38),
              (24,44)], "#d6edf5", 0)
        line([(18,38),(23,33),(28,31)], "#f8f8e6", 1.4)
        line([(41,43),(46,41),(50,36)], "#495d93")
        line([(10,33),(10,29),(15,27)], "#98c8dc", 1.5)
        glint(40,11,"#b1dcec",4)
    elif name == "amber_reedglass":
        # An amber drop suspended in a green oval trapping cage.
        line([(32,8),(31,56)], INK, 4)
        oval((13,13,51,52), "#4c5f50")
        oval((18,18,46,47), "#27463f", None)
        poly([(32,18),(34,25),(40,33),(39,40),(35,44),(28,44),(24,40),
              (23,34),(26,28)], "#de8d4f")
        poly([(31,24),(32,28),(36,34),(36,38),(34,41),(28,41),
              (26,37),(27,32)], "#ffcf65", 0)
        line([(28,33),(29,30),(31,28)], "#fff0a4")
        for path in ([(31,12),(22,18),(17,27),(18,40),(23,48),(31,54)],
                     [(32,12),(42,18),(47,28),(46,40),(40,49),(32,54)]):
            line(path, "#99ab65", 3)
        line([(19,24),(24,21),(34,20),(42,22),(47,26)], "#d0b67c", 1.4)
        line([(19,42),(26,45),(37,45),(45,42)], "#b4b477", 1.4)
        oval((28,7,36,14), "#bc874e", INK, 1)
        oval((28,51,36,58), "#bc874e", INK, 1)
    elif name == "lapis_drumskin":
        # An oblique drumhead with a beveled lapis face and small brass clamps.
        oval((8,19,57,52), "#4d3b77")
        oval((8,13,57,45), "#9d6c54")
        oval((12,16,53,41), "#665ac0")
        oval((15,18,49,37), "#7974cc", None)
        line([(17,28),(21,23),(28,21),(38,21)], "#c5b4ed", 2)
        line([(18,33),(25,36),(42,36),(47,33)], "#50438d")
        for points in ([(9,30),(14,31),(15,37),(12,42),(8,38)],
                       [(48,33),(55,28),(57,34),(54,41),(48,43)],
                       [(27,40),(35,40),(37,48),(33,51),(26,49)]):
            poly(points, "#ddaa63", 1.4)
        line([(28,42),(33,42)], "#ffdf91")
        glint(36,27,"#d9c1f9",4)
    elif name == "fossil_frond":
        # Jagged shale carrying a bright fern relief, not a loose leaf.
        poly([(12,41),(16,25),(27,12),(42,9),(51,18),(53,31),(47,43),
              (34,55),(20,56),(10,51)], "#3b4843")
        poly([(14,40),(21,26),(31,16),(41,12),(48,20),(48,30),(44,39),
              (33,50),(20,53),(14,48)], "#536655", 0)
        line([(14,44),(24,47),(31,44)], "#263c40")
        line([(24,17),(32,13),(42,11)], "#77846a")
        line([(20,47),(29,40),(37,30),(43,19),(43,15)], "#def487", 2.2)
        for path in ([(29,40),(23,32),(25,27)],[(34,34),(30,26),(32,20)],
                     [(38,28),(36,21),(38,17)],[(30,39),(38,39),(44,34)],
                     [(36,31),(43,30),(46,26)],[(40,23),(45,23),(47,20)]):
            line(path, "#a6d36e", 1.8)
        glint(32,30,"#e9fdaf",2)
    elif name == "thistle_fleece":
        # Dense indigo wool favors a round profile; thistles puncture the outline.
        poly([(10,35),(13,28),(20,25),(23,18),(29,22),(36,19),(42,25),
              (49,23),(54,32),(53,41),(48,45),(46,52),(38,56),(32,53),
              (24,56),(18,51),(13,51),(8,43)], "#4d507b")
        poly([(12,35),(17,30),(24,31),(29,24),(35,29),(40,26),(45,31),
              (51,30),(50,39),(44,45),(39,44),(35,50),(28,47),(20,50),
              (15,44)], "#6c70a0", 0)
        line([(13,39),(19,35),(23,38),(21,42)], "#9593bf", 1.7)
        line([(28,43),(34,38),(40,40),(41,44)], "#a29cc8", 1.7)
        line([(37,37),(37,28),(42,18)], "#a0ad85", 2.1)
        line([(39,31),(33,28),(31,24)], "#a0ad85", 1.7)
        poly([(38,20),(38,16),(40,12),(43,15),(46,11),(47,16),(51,15),
              (48,21),(44,24),(41,24)], "#b490c8", 1.5)
        poly([(27,26),(24,23),(25,19),(29,20),(30,16),(33,21),(34,25),
              (30,29)], "#c39bce", 1.4)
        line([(42,19),(45,16)], "#edc9e4")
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
