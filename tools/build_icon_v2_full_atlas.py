"""Render reproducible contact sheets from all 220 actually installed V2 skill PNGs.

Five class sheets and one combined board, labeled with real ability names/IDs.
This script does not create or overwrite game skill textures.
"""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[1]
DATA=json.loads((ROOT/'tools/icon_v2_active_manifest.json').read_text(encoding='utf-8'))['icons']
CLASSES=('bellstaff','bow','blades','hammer','windhook')
font_dir=ROOT/'art/fonts'
heading=ImageFont.truetype(str(font_dir/'Briarhand-Bold.ttf'),20)
body=ImageFont.truetype(str(font_dir/'Briarhand-Regular.ttf'),12)
small=ImageFont.truetype(str(font_dir/'Briarhand-Regular.ttf'),10)
board=Image.new('RGB',(11*122+26,5*(4*111+62)+14),(223,208,178))
d=ImageDraw.Draw(board)
out=ROOT/'docs/images'
out.mkdir(parents=True,exist_ok=True)
for index,cls in enumerate(CLASSES):
    items=sorted((r for r in DATA if r['calling']==cls),key=lambda x:int(x['skill_id']))
    assert len(items)==44,(cls,len(items))
    local=Image.new('RGB',(11*122+26,4*111+62),(223,208,178))
    xdraw=ImageDraw.Draw(local)
    xdraw.text((13,8),f'BELLROOT / ICON STYLE V2 / {cls.upper()} - 44 skills',font=heading,fill=(59,42,30))
    xdraw.text((13,35),'Actual installed 64px textures; labels show stable ability IDs, not concept art',font=body,fill=(89,68,43))
    for n,r in enumerate(items):
        x=8+(n%11)*122
        y=59+(n//11)*111
        xdraw.rounded_rectangle((x,y,x+116,y+106),radius=5,fill=(65,55,45),outline=(156,119,71),width=2)
        with Image.open(ROOT/r['path']) as img:
            assert img.size==(64,64)
            art=img.convert('RGBA')
            local.paste(art.resize((66,66),Image.Resampling.NEAREST),(x+25,y+2),art.resize((66,66),Image.Resampling.NEAREST))
        name=str(r['ability'])
        xdraw.text((x+5,y+68),f'{int(r["skill_id"]):02d}  {name[:18]}',font=small,fill=(255,236,198))
        if len(name)>18:
            xdraw.text((x+5,y+83),name[18:35],font=small,fill=(248,226,177))
    p=out/f'icon_v2_44_{cls}.png'
    local.save(p,optimize=True)
    board.paste(local,(0,14+index*(4*111+62)))
    print('V2_CLASS_ATLAS_PASS',cls,44,p)
combined=out/'icon_v2_220_catalog.png'
board.save(combined,optimize=True)
print('V2_FULL_ATLAS_PASS',len(DATA),'verified installed textures, file:',combined,combined.stat().st_size)
