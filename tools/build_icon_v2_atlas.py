"""Reproducible review atlas of the 50 V2 base skill icons.
All 220 skills now have V2 source art; this board intentionally shows only base abilities.
"""
from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[1]
rows=[r for r in json.loads((ROOT/'tools/icon_v2_active_manifest.json').read_text(encoding='utf-8'))['icons'] if int(r['skill_id']) < 8 or int(r['skill_id']) in (24,25)]
byclass={c:sorted((r for r in rows if r['calling']==c),key=lambda r:(int(r['skill_id'])>7,int(r['skill_id']))) for c in ('bellstaff','bow','blades','hammer','windhook')}
assert len(rows)==50 and all(len(v)==10 for v in byclass.values())
heading=ImageFont.truetype(str(ROOT/'art/fonts/Briarhand-Bold.ttf'),18)
font=ImageFont.truetype(str(ROOT/'art/fonts/Briarhand-Regular.ttf'),12)
tiny=ImageFont.truetype(str(ROOT/'art/fonts/Briarhand-Regular.ttf'),10)
width=10*125+30;height=5*123+68
im=Image.new('RGB',(width,height),(225,211,181))
d=ImageDraw.Draw(im)
d.text((14,8),'BELLROOT  |  ICON STYLE V2  |  50 INSTALLED BASE SKILLS',font=heading,fill=(65,46,28))
d.text((14,35),'10 each: Bellstaff, Bow, Blades, Hammer, Windhook  |  all 170 advanced skills now also use V2 artwork',font=font,fill=(92,72,46))
for row,(cls,entries) in enumerate(byclass.items()):
 for col,e in enumerate(entries):
  x=8+col*125;y=58+row*123
  d.rounded_rectangle((x,y,x+119,y+118),radius=5,fill=(69,58,45),outline=(158,119,70),width=2)
  icon=Image.open(ROOT/e['path']).convert('RGB')
  assert icon.size==(64,64)
  im.paste(icon.resize((78,78),Image.Resampling.NEAREST),(x+21,y+4))
  name=e['ability']
  if len(name)>18:
   k=name.rfind(' ',0,18)
   a,b=(name[:k],name[k+1:]) if k>0 else (name[:18],name[18:])
   d.text((x+5,y+82),a,font=tiny,fill=(252,227,183))
   d.text((x+5,y+96),b[:19],font=tiny,fill=(252,227,183))
  else:d.text((x+5,y+88),name,font=font,fill=(252,227,183))
out=ROOT/'docs/images/icon_v2_50_catalog.png'
im.save(out,optimize=True)
print('V2_50_CATALOG_PASS',len(rows),'icons',out,out.stat().st_size,'bytes')
