#!/usr/bin/env python3
"""Scale audit: frog, turtle and two owl NPCs under one Bellroot sprite contract."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
SRC=ROOT/"art/heroes"
OUT=ROOT/"art/owls/owl_r2_species_scale.png"
items=(("FROG / BELLKEEPER","bellstaff.png"),("TURTLE / ORRA","turtle_orra_work.png"),("OWL / ARCHIVIST","owl_archivist.png"),("OWL / WAYFINDER","owl_wayfinder.png"))
S=3
W=275
H=350
board=Image.new("RGB",(4*W,H),(39,30,29))
draw=ImageDraw.Draw(board)
for col,(label,file) in enumerate(items):
    image=Image.open(SRC/file).convert("RGBA")
    assert image.size==(1200,640)
    frame=image.crop((0,7*80,80,8*80))
    large=frame.resize((80*S,80*S),Image.Resampling.NEAREST)
    x=col*W
    draw.rounded_rectangle((x+5,8,x+W-8,H-8),radius=14,fill=(64,49,44),outline=(164,133,85),width=2)
    board.paste(large,(x+16,40),large)
    board.paste(frame,(x+W-96,H-103),frame)
    draw.text((x+15,14),label,fill=(251,233,200))
    draw.text((x+15,H-28),"3x view / native 80px",fill=(201,177,143))
board.save(OUT,optimize=True)
print("OWL_R2_SPECIES_SCALE_PASS",OUT)
