"""Original candidate Custodian variant and hook icon, reproducible from Bellroot assets."""
from pathlib import Path
from PIL import Image, ImageDraw
p=Path(__file__).resolve().parents[1]/'art/underroot/deep'
im=Image.open(p/'automaton.png').convert('RGBA')
atlas=Image.new('RGBA',im.size)
for r in range(8):
 for c in range(15):
  f=im.crop((c*96,r*96,(c+1)*96,(r+1)*96))
  d=ImageDraw.Draw(f);x=48
  d.polygon([(30,16),(34,7),(41,13),(48,4),(55,13),(62,7),(66,16),(63,24),(33,24)],fill='#b9a786',outline='#33303d')
  for side in [-1,1]:
   a=x+side*22
   d.polygon([(a-8,32),(a+8,32),(a+11,43),(a+5,50),(a-9,45)],fill='#c6b391',outline='#403c49')
   d.line((a-5,35,a+5,35),fill='#eee0b9',width=2)
  d.ellipse((39,40,57,58),fill='#3c354e',outline='#d6ba7d',width=2)
  d.ellipse((44,45,52,53),fill='#c9a0eb')
  b=f.getbbox();assert b and b[0]>0 and b[1]>0 and b[2]<96 and b[3]<96
  atlas.paste(f,(c*96,r*96))
atlas.save(p/'custodian.png')
icon=Image.new('RGBA',(40,40));d=ImageDraw.Draw(icon)
d.line((8,34,25,12),fill='#303442',width=7)
d.line((8,34,25,12),fill='#bfa67d',width=4)
d.arc((16,4,35,22),-105,130,fill='#303442',width=7)
d.arc((16,4,35,22),-105,130,fill='#9ac6d8',width=4)
d.line((18,23,24,27),fill='#f0e0ad',width=3)
icon.save(p/'hook_icon.png')
print('ARSENAL_ART_PASS',atlas.size,icon.size)
