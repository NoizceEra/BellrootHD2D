#!/usr/bin/env python3
"""Build animated idle preview directly from Bellroot's authored 80px owl sprites."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
SHEETS=ROOT/"art/heroes"
OUT=ROOT/"art/owls/owl_r2_idle.gif"
owls=[Image.open(SHEETS/f"owl_{key}.png").convert("RGBA") for key in ("archivist","wayfinder")]
images=[]
for frame_idx in [0,1,2,3,2,1]:
    bg=Image.new("RGBA",(640,390),(42,31,28,255))
    draw=ImageDraw.Draw(bg)
    for i,sheet in enumerate(owls):
        x=i*320
        sprite=sheet.crop((frame_idx*80,7*80,frame_idx*80+80,8*80))
        zoom=sprite.resize((320,320),Image.Resampling.NEAREST)
        bg.alpha_composite(zoom,(x,25))
        draw.text((x+14,8),("ARCHIVIST","WAYFINDER")[i],fill=(244,215,158,255))
    draw.text((18,365),"BELLROOT  /  REFINED OWL IDLE",fill=(244,215,158,255))
    images.append(bg.convert("P",palette=Image.Palette.ADAPTIVE))
images[0].save(OUT,save_all=True,append_images=images[1:],loop=0,duration=185,disposal=2,optimize=False)
print("OWL_IDLE_GIF_OK",OUT)
