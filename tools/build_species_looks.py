#!/usr/bin/env python3
"""Composite species layers (body + outfit + hat + tool) into finished 15x8 sheets, outline them once, and build variant boards.
Sheet rows: row 0 faces the camera, rows turn through 8 directions (same as every other hero sheet).
Writes art/heroes/<species>_<name>_<outfit>_<hat>.png for each species' three default looks (outfit i + hat i + tool i)
and art/species/species_variants_review.png (every outfit x hat on the front view (tool follows the outfit) + one 8-direction strip per species).
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
ROOT = Path(__file__).resolve().parents[1]
LAYERS = ROOT / "art/species/layers"; HERO = ROOT / "art/heroes"; OUT = ROOT / "art/species"
CAST = {"fox": ("rowan", ("courier", "woodland", "festival"), ("cap", "flowers", "circlet"), ("wand", "sword", "crook")),
        "mouse": ("tuck", ("tinker", "baker", "squire"), ("goggles", "toque", "acorn"), ("wrench", "needle", "mallet")),
        "salamander": ("marl", ("leaf", "star", "shell"), ("lily", "tiara", "mushroom"), ("lantern", "trident", "flute")),
        "beetle": ("brindle", ("garden", "knight", "herald"), ("straw", "helm", "petals"), ("trowel", "spear", "buckler"))}
RIM = (18, 10, 28, 255)

def layer(species, name, kind, vid=None):
    stem = f"{species}_{name}_body" if kind == "body" else f"{species}_{name}_{kind}_{vid}"
    return Image.open(LAYERS / f"{stem}.png").convert("RGBA")

def outline(img):
    a = np.array(img); solid = a[..., 3] > 127
    near = np.zeros_like(solid)
    near[1:] |= solid[:-1]; near[:-1] |= solid[1:]; near[:, 1:] |= solid[:, :-1]; near[:, :-1] |= solid[:, 1:]
    a[near & ~solid] = RIM
    return Image.fromarray(a)

def compose(species, outfit=None, hat=None, tool=None):
    name = CAST[species][0]
    sheet = layer(species, name, "body")
    if outfit: sheet.alpha_composite(layer(species, name, "outfit", outfit))
    if hat: sheet.alpha_composite(layer(species, name, "hat", hat))
    if tool: sheet.alpha_composite(layer(species, name, "tool", tool))
    return outline(sheet)

def cell(sheet, row, col=0): return sheet.crop((col * 80, row * 80, col * 80 + 80, row * 80 + 80))

if __name__ == "__main__":
    block = 3 * 100 + 40
    board = Image.new("RGB", (10 + 3 * 100 + 30 + 8 * 100 + 10, 4 * block), (42, 32, 30)); pen = ImageDraw.Draw(board)
    for si, (species, (name, outfits, hats, tools)) in enumerate(CAST.items()):
        y0 = si * block
        pen.text((10, y0 + 6), f"{species.upper()} {name.upper()}   left: every outfit (down) x hat (across), front view   right: the three default looks turning through 8 directions", fill=(255, 230, 183))
        for oi, outfit in enumerate(outfits):
            for hi, hat in enumerate(hats):
                img = cell(compose(species, outfit, hat, tools[oi]), 0).resize((100, 100), Image.Resampling.NEAREST)
                board.paste(img, (10 + hi * 100, y0 + 24 + oi * 100), img)
            pen.text((14, y0 + 24 + oi * 100 + 2), outfit, fill=(255, 230, 183))
        for hi, hat in enumerate(hats): pen.text((14 + hi * 100, y0 + 24 + 3 * 100 + 4), hat, fill=(200, 180, 150))
        for i in range(3):
            sheet = compose(species, outfits[i], hats[i], tools[i]); sheet.save(HERO / f"{species}_{name}_{outfits[i]}_{hats[i]}_{tools[i]}.png")
            for row in range(8):
                img = cell(sheet, row).resize((100, 100), Image.Resampling.NEAREST)
                board.paste(img, (10 + 3 * 100 + 30 + row * 100, y0 + 24 + i * 100), img)
    board.save(OUT / "species_variants_review.png")
    print("SPECIES_LOOKS_BUILT")
