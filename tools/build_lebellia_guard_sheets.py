#!/usr/bin/env python3
"""Build four original Lebellia royal-watch citizen sprite sheets.

Native 80px pixel art.  Rows are the standard eight Bellroot directions;
columns are idle 0..3, walk 4..9, attack 10..13, and hurt 14.
No external art is read.  A contact sheet is written only with --contact-sheet.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "heroes"
CELL, COLS, DIRS = 80, 15, 8
SIZE = (CELL * COLS, CELL * DIRS)
PAD = 16
FEET = 9                         # Hero.FEET: ground line is y == CELL - FEET
GROUND_Y = CELL - FEET
SPECIES = ("frog", "owl", "turtle", "rat")

# Lebellia watch palette: warm civic cloth and enamel over dark readable rims.
INK = "#241d2b"
INK2 = "#493846"
IVORY = "#eadbb7"
IVORY_HI = "#fff1cf"
GOLD = "#bd8735"
GOLD_HI = "#f2c965"
TEAL = "#277d79"
TEAL_HI = "#55aaa0"
NAVY = "#263b5b"
STEEL = "#7d8991"
STEEL_HI = "#bac3be"
LEATHER = "#79523b"
HEART = "#b64c52"

SKIN = {
    "frog": ("#72a866", "#9bca78", "#d6d488"),
    "owl": ("#9b7455", "#c69b68", "#ead6a1"),
    "turtle": ("#668b68", "#8cad70", "#c8bd73"),
    "rat": ("#8c7778", "#b49a91", "#d7b2a6"),
}


def rect(d: ImageDraw.ImageDraw, xy, fill, outline=INK, width=1):
    d.rectangle(tuple(round(v)+PAD for v in xy), fill=fill, outline=outline, width=width)


def oval(d: ImageDraw.ImageDraw, xy, fill, outline=INK, width=1):
    d.ellipse(tuple(round(v)+PAD for v in xy), fill=fill, outline=outline, width=width)


def poly(d: ImageDraw.ImageDraw, pts, fill, outline=INK):
    pts = [(round(x)+PAD, round(y)+PAD) for x, y in pts]
    d.polygon(pts, fill=fill)
    if outline:
        d.line(pts + [pts[0]], fill=outline, width=1, joint="curve")


def line(d: ImageDraw.ImageDraw, pts, fill, width=1):
    d.line([(round(x)+PAD, round(y)+PAD) for x, y in pts], fill=fill, width=width, joint="curve")


def crest(d: ImageDraw.ImageDraw, x: int, y: int, back: bool = False):
    """Tiny original Heartroot/bell civic crest, readable at sprite scale."""
    oval(d, (x - 5, y - 5, x + 5, y + 5), NAVY, GOLD)
    if back:
        # Rooted bell: crown, bell body, and two root prongs.
        line(d, ((x, y - 4), (x, y - 2)), GOLD_HI, 1)
        poly(d, ((x - 3, y - 2), (x + 3, y - 2), (x + 4, y + 2),
                 (x - 4, y + 2)), GOLD_HI, None)
        line(d, ((x - 3, y + 3), (x + 3, y + 3)), GOLD, 1)
        line(d, ((x, y + 3), (x - 2, y + 5), (x, y + 3), (x + 2, y + 5)), HEART, 1)
    else:
        # Heart-shaped root crown above a gold bell.
        poly(d, ((x, y - 3), (x - 3, y - 5), (x - 4, y - 2),
                 (x, y + 1), (x + 4, y - 2), (x + 3, y - 5)), HEART, None)
        poly(d, ((x - 3, y), (x + 3, y), (x + 4, y + 3),
                 (x - 4, y + 3)), GOLD_HI, None)


def motion(col: int) -> tuple[int, int, int, int, int]:
    """Return bob, stride, arm swing, weapon reach, and lean."""
    if col < 4:
        return ((0, -1, 0, 1)[col], 0, (0, 1, 0, -1)[col], 0, 0)
    if col < 10:
        phase = (col - 4) * math.tau / 6
        return (round(abs(math.sin(phase))), round(4 * math.sin(phase)),
                round(3 * math.sin(phase)), 0, 0)
    if col < 14:
        return ((0, -1, 0, 1)[col - 10], 0, 0,
                (0, 5, 10, 4)[col - 10], (0, 1, 2, 1)[col - 10])
    return (2, 0, 0, 0, -2)


def view(direction: int) -> tuple[int, int, bool, bool]:
    """Rows: front, front-right, right, back-right, back, back-left, left, front-left."""
    side = (0, 1, 1, 1, 0, -1, -1, -1)[direction]
    depth = (1, 1, 0, -1, -1, -1, 0, 1)[direction]
    return side, depth, depth < 0, direction in (2, 6)


def legs(d, cx, y, side, depth, stride, bob, species):
    # Feet always meet the exact Hero.FEET ground line, independent of bob.
    for s in (-1, 1):
        visible_stride = stride * s
        lx = cx + s * 7 + side * (2 if s == 1 else -1) + visible_stride
        knee = min(y + 10, GROUND_Y - 9)
        ankle = GROUND_Y - 4
        plate = NAVY if s == 1 else TEAL
        rect(d, (lx - 4, knee, lx + 4, ankle), plate)
        rect(d, (lx - 5, knee + 1, lx + 5, knee + 5), GOLD, INK)
        if species == "frog":
            poly(d, ((lx - 5, ankle - 1), (lx - 8, GROUND_Y), (lx - 2, GROUND_Y - 1),
                     (lx, GROUND_Y), (lx + 2, GROUND_Y - 1), (lx + 8, GROUND_Y)),
                 SKIN[species][1])
        elif species == "owl":
            poly(d, ((lx - 3, ankle), (lx - 6, GROUND_Y), (lx - 1, GROUND_Y - 2),
                     (lx + 2, GROUND_Y), (lx + 6, GROUND_Y - 2)), GOLD_HI)
        else:
            oval(d, (lx - 6, ankle - 1, lx + 7, GROUND_Y), LEATHER)


def equipment(d, cx, y, side, depth, reach, arm_swing, back, species):
    """Tasteful watch pole-bell and small enamel ward shield."""
    near = 1 if side >= 0 else -1
    hand_x = cx + near * (18 + min(reach, 7))
    hand_y = y - 3 - reach // 2 + arm_swing
    # Shield on the far arm; back views show straps rather than heraldry.
    shield_x = cx - near * 18
    poly(d, ((shield_x - 6, y - 10), (shield_x + 6, y - 10),
             (shield_x + 7, y + 2), (shield_x, y + 8), (shield_x - 7, y + 2)), TEAL)
    line(d, ((shield_x - 4, y - 5), (shield_x + 4, y + 3)), GOLD, 2)
    if not back:
        crest(d, shield_x, y - 1)
    # Ceremonial watch staff, with a small bell cage instead of a blade.
    line(d, ((hand_x, hand_y + 12), (hand_x + near * 2, hand_y - 20)), INK, 5)
    line(d, ((hand_x, hand_y + 12), (hand_x + near * 2, hand_y - 20)), GOLD, 3)
    top_x = hand_x + near * 2
    poly(d, ((top_x - 5, hand_y - 19), (top_x + 5, hand_y - 19),
             (top_x + 4, hand_y - 13), (top_x - 4, hand_y - 13)), NAVY)
    oval(d, (top_x - 2, hand_y - 14, top_x + 2, hand_y - 10), GOLD_HI)
    oval(d, (hand_x - 4, hand_y - 1, hand_x + 4, hand_y + 7), SKIN[species][1])


def torso(d, cx, y, side, depth, back, species):
    wide = 17 if species != "turtle" else 19
    # Dark undercoat and layered articulated gold-trimmed guard armor.
    poly(d, ((cx-wide,y-24),(cx+wide,y-24),(cx+wide+1,y+3),
             (cx+10,y+13),(cx-10,y+13),(cx-wide-1,y+3)), NAVY)
    if species == "turtle" and back:
        oval(d,(cx-21,y-26,cx+21,y+13),"#405e52",INK,2)
        oval(d,(cx-18,y-24,cx+18,y+10),GOLD,INK)
        oval(d,(cx-15,y-21,cx+15,y+7),TEAL,NAVY)
        for ox,oy in ((-7,-12),(7,-12),(-7,0),(7,0)):
            poly(d,((cx+ox-4,y+oy-5),(cx+ox+4,y+oy-5),
                    (cx+ox+7,y+oy),(cx+ox+4,y+oy+5),
                    (cx+ox-4,y+oy+5),(cx+ox-7,y+oy)),TEAL_HI if ox<0 else "#22635e",GOLD)
        crest(d,cx,y-8,True)
    else:
        # Cream padded uniform shows at the collar and below the breastplate.
        poly(d,((cx-wide,y-20),(cx+wide,y-20),(cx+wide-2,y+9),
                (cx+8,y+13),(cx-8,y+13),(cx-wide+2,y+9)),IVORY)
        poly(d,((cx-wide,y-20),(cx-wide+6,y-17),(cx-wide+5,y+7),
                (cx-10,y+11),(cx-wide+2,y+9)), "#b9a17d",None)
        # Sculpted shoulder pauldrons; polished plate rather than flat tabards.
        for sign in (-1,1):
            sx=cx+sign*(wide-3)
            oval(d,(sx-8,y-24,sx+8,y-10),GOLD,INK,2)
            oval(d,(sx-5,y-22,sx+5,y-13),TEAL_HI if sign<0 else TEAL,NAVY)
            line(d,((sx-4,y-21),(sx+2,y-21)),IVORY_HI)
            # Articulated hip lames.
            lx=cx+sign*8
            poly(d,((lx-7,y+3),(lx+7,y+3),(lx+5,y+11),(lx-5,y+11)),TEAL,GOLD)
            line(d,((lx-4,y+5),(lx+4,y+5)),TEAL_HI)
        center=cx+side*3
        poly(d,((center-12,y-21),(center+12,y-21),(center+15,y-13),
                (center+11,y+1),(center,y+6),(center-11,y+1),
                (center-15,y-13)),GOLD,INK)
        poly(d,((center-10,y-18),(center+10,y-18),(center+12,y-12),
                (center+8,y-1),(center,y+3),(center-8,y-1),
                (center-12,y-12)),TEAL,NAVY)
        poly(d,((center-9,y-17),(center,y-17),(center-2,y-5),
                (center-8,y-2),(center-11,y-12)),TEAL_HI,None)
        line(d,((center-10,y-18),(center+7,y-18)),IVORY_HI)
        line(d,((center+11,y-11),(center+7,y-2)),NAVY,2)
        crest(d,center,y-9,back)
        rect(d,(cx-wide+1,y+4,cx+wide-1,y+8),NAVY)
        rect(d,(cx-4,y+3,cx+4,y+9),GOLD,INK)
        rect(d,(cx-2,y+4,cx+2,y+7),IVORY_HI,None)

def frog_head(d, cx, y, side, depth, back, profile):
    dark, base, light = SKIN["frog"]
    oval(d, (cx - 18, y - 46, cx + 18, y - 22), base, INK, 2)
    # High frog eyes remain unmistakable even in back/profile poses.
    for s in (-1, 1):
        if profile and s != side:
            continue
        ex = cx + s * 12 + side * 2
        oval(d, (ex - 6, y - 52, ex + 6, y - 38), light, INK, 2)
        if not back:
            oval(d, (ex - 2 + side * 2, y - 48, ex + 2 + side * 2, y - 42), INK, None)
    line(d,((cx-12,y-42),(cx-6,y-44),(cx+3,y-44)),dark,2)
    if not back:
        line(d,((cx-9,y-39),(cx-3,y-41),(cx+3,y-40)),light,2)
        line(d, ((cx - 7 + side * 5, y - 28), (cx + 7 + side * 5, y - 28)), dark, 1)


def owl_head(d, cx, y, side, depth, back, profile):
    dark, base, light = SKIN["owl"]
    # Feather crown and wing-shaped cheek silhouette.
    poly(d, ((cx - 18, y - 29), (cx - 17, y - 48), (cx - 8, y - 44),
             (cx, y - 52), (cx + 8, y - 44), (cx + 17, y - 48),
             (cx + 18, y - 29), (cx, y - 20)), base)
    if back:
        for x in range(cx - 12, cx + 13, 6):
            line(d, ((x, y - 42), (x + 2, y - 29)), dark, 2)
    else:
        for s in (-1, 1):
            if profile and s != side:
                continue
            ex = cx + s * 8 + side * 4
            oval(d, (ex - 6, y - 43, ex + 6, y - 31), light)
            oval(d, (ex - 2 + side, y - 40, ex + 2 + side, y - 34), INK, None)
        poly(d, ((cx + side * 6, y - 34), (cx + side * 13, y - 29),
                 (cx + side * 5, y - 26)), GOLD_HI)
    # Small gold forehead badge between feather tufts, leaving the beak clear.
    poly(d,((cx-4,y-47),(cx,y-50),(cx+4,y-47),(cx,y-44)),GOLD_HI,INK)
    # Feather wings overlap civic shoulders, not humanoid hands pasted on an owl.
    poly(d, ((cx - 16, y - 22), (cx - 25, y - 10), (cx - 18, y + 3),
             (cx - 10, y - 14)), dark)
    poly(d, ((cx + 16, y - 22), (cx + 25, y - 10), (cx + 18, y + 3),
             (cx + 10, y - 14)), base)


def turtle_head(d, cx, y, side, depth, back, profile):
    dark, base, light = SKIN["turtle"]
    # Low rounded head extends from the shell collar in profiles.
    hx = cx + side * 6
    oval(d, (hx - 16, y - 43, hx + 16, y - 20), base, INK, 2)
    if not back:
        eyes = (side,) if profile else (-1, 1)
        for s in eyes:
            ex = hx + s * 8
            oval(d, (ex - 3, y - 37, ex + 3, y - 31), light)
            rect(d, (ex + side - 1, y - 35, ex + side + 1, y - 32), INK, None)
        line(d, ((hx - 5 + side * 7, y - 26), (hx + 6 + side * 7, y - 26)), dark, 1)
    line(d,((hx-12,y-37),(hx-6,y-40),(hx+2,y-40)),light,2)
    poly(d,((hx-7,y-43),(hx+7,y-43),(hx+4,y-39),(hx-4,y-39)),GOLD,INK)
    rect(d, (cx - 12, y - 22, cx + 12, y - 17), GOLD)


def rat_head(d, cx, y, side, depth, back, profile):
    dark, base, light = SKIN["rat"]
    # Large rounded ears and an independently constructed tapered muzzle.
    for s in (-1, 1):
        if profile and s != side:
            continue
        ex = cx + s * 13
        oval(d, (ex - 8, y - 49, ex + 8, y - 33), dark, INK, 2)
        oval(d, (ex - 5, y - 46, ex + 5, y - 36), light, None)
    oval(d, (cx - 15, y - 43, cx + 15, y - 21), base, INK, 2)
    line(d,((cx-9,y-38),(cx-3,y-41),(cx+4,y-41)),light,2)
    poly(d,((cx-5,y-45),(cx+5,y-45),(cx+3,y-41),(cx-3,y-41)),GOLD,INK)
    if not back:
        mx = cx + side * 10
        poly(d, ((cx - 8 + side * 5, y - 32), (cx + 8 + side * 5, y - 32),
                 (mx + side * 10, y - 25), (cx + side * 5, y - 21)), light)
        oval(d, (mx + side * 7 - 3, y - 28, mx + side * 7 + 3, y - 23), INK2)
        eyes = (side,) if profile else (-1, 1)
        for s in eyes:
            oval(d, (cx + s * 7 - 2 + side * 2, y - 38,
                     cx + s * 7 + 2 + side * 2, y - 34), INK, None)
        for dy in (-1, 2):
            line(d, ((mx + side * 8, y - 25 + dy), (mx + side * 20, y - 28 + dy)), light, 1)


HEADS = {"frog": frog_head, "owl": owl_head, "turtle": turtle_head, "rat": rat_head}


def frame(species: str, direction: int, col: int) -> Image.Image:
    im = Image.new("RGBA", (CELL+2*PAD, CELL+2*PAD), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    side, depth, back, profile = view(direction)
    bob, stride, arm_swing, reach, lean = motion(col)
    cx = 40 + side * 2 + lean * side
    body_y = 48 + bob

    # Rat's long bare tail is unmistakable and direction-aware; it stays behind armor.
    if species == "rat":
        root_x = cx - side * 8
        sweep = -1 if side >= 0 else 1
        pts = ((root_x, body_y + 7), (root_x + sweep * 13, body_y + 5),
               (root_x + sweep * 25, body_y + 12), (root_x + sweep * 29, body_y + 4),
               (root_x + sweep * 25, body_y - 1))
        line(d, pts, INK, 5)
        line(d, pts, SKIN["rat"][2], 3)

    legs(d, cx, body_y, side, depth, stride, bob, species)
    equipment(d, cx, body_y, side, depth, reach, arm_swing, back, species)
    torso(d, cx, body_y, side, depth, back, species)
    HEADS[species](d, cx, body_y, side, depth, back, profile)

    # Hurt frame: a tiny enamel spark, no gore.
    if col == 14:
        line(d, ((cx + 22, body_y - 38), (cx + 26, body_y - 43)), GOLD_HI, 2)
        line(d, ((cx + 24, body_y - 35), (cx + 30, body_y - 35)), GOLD_HI, 2)
    # Preserve a consistent ground anchor and scale across every frame.
    # Uniform 7/8 scale leaves room for ears, tails, weapons and hurt poses.
    scaled = im.resize((98,98), Image.Resampling.NEAREST)
    # Original 40px center and 71px ground line transformed with the pad.
    origin_x = 40-round((40+PAD)*.875)
    origin_y = GROUND_Y-round((GROUND_Y+PAD)*.875)
    cell = Image.new("RGBA",(CELL,CELL))
    cell.alpha_composite(scaled,(origin_x,origin_y))
    bbox=cell.getbbox()
    assert bbox and bbox[0]>0 and bbox[1]>0 and bbox[2]<CELL and bbox[3]<CELL,(species,direction,col,bbox)
    return cell


def build_species(species: str) -> tuple[Image.Image, dict]:
    atlas = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    hashes: set[str] = set()
    bounds = []
    for direction in range(DIRS):
        for col in range(COLS):
            cell = frame(species, direction, col)
            bbox = cell.getbbox()
            if bbox is None:
                raise AssertionError(f"empty frame: {species} d{direction} c{col}")
            if bbox[0] < 0 or bbox[1] < 0 or bbox[2] > CELL or bbox[3] > CELL:
                raise AssertionError(f"frame overflow: {species} d{direction} c{col} {bbox}")
            hashes.add(hashlib.sha256(cell.tobytes()).hexdigest())
            bounds.append({"direction": direction, "column": col, "alpha_bbox": list(bbox)})
            atlas.alpha_composite(cell, (col * CELL, direction * CELL))
    if len(hashes) < 60:
        raise AssertionError(f"insufficient frame variation for {species}: {len(hashes)}")
    manifest = {
        "file": f"art/heroes/lebellia_guard_{species}.png",
        "dimensions": list(SIZE),
        "grid": {"columns": COLS, "directions": DIRS, "cell": CELL},
        "feet": FEET,
        "unique_frames": len(hashes),
        "alpha_union": list(atlas.getbbox() or (0, 0, 0, 0)),
        "frames": bounds,
    }
    return atlas, manifest


def contact_sheet(atlases: dict[str, Image.Image], destination: Path) -> None:
    # Review board is opt-in and uses nearest-neighbour scaling only.
    scale = 2
    board = Image.new("RGBA", (COLS * CELL * scale, len(SPECIES) * CELL * scale), "#30273a")
    for row, species in enumerate(SPECIES):
        atlas = atlases[species]
        for col in range(COLS):
            cell = atlas.crop((col * CELL, 0, (col + 1) * CELL, CELL))
            board.alpha_composite(cell.resize((CELL * scale, CELL * scale), Image.Resampling.NEAREST),
                                  (col * CELL * scale, row * CELL * scale))
    destination.parent.mkdir(parents=True, exist_ok=True)
    board.save(destination)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--contact-sheet", action="store_true",
                        help="also write art/heroes/lebellia_guard_contact_sheet.png")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    atlases: dict[str, Image.Image] = {}
    records = []
    for species in SPECIES:
        atlas, record = build_species(species)
        atlas.save(OUT / f"lebellia_guard_{species}.png")
        atlases[species] = atlas
        records.append(record)
    manifest = {
        "generator": "tools/build_lebellia_guard_sheets.py",
        "original_procedural_art": True,
        "layout": "15 columns x 8 directions x 80px",
        "animation_columns": {"idle": [0, 3], "walk": [4, 9], "attack": [10, 13], "hurt": [14, 14]},
        "sheets": records,
    }
    (OUT / "lebellia_guard_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    if args.contact_sheet:
        contact_sheet(atlases, OUT / "lebellia_guard_contact_sheet.png")
    for record in records:
        print(f"{record['file']}: {record['dimensions'][0]}x{record['dimensions'][1]}, "
              f"{record['unique_frames']} unique frames, alpha {record['alpha_union']}")


if __name__ == "__main__":
    main()
