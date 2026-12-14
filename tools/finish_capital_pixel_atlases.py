"""Finish actual 3D-rendered NPC atlases: hard alpha, one-pixel rim, limited palette.
Usage: python tools/finish_capital_pixel_atlases.py RAW_DIR
"""
from pathlib import Path
from PIL import Image,ImageChops,ImageFilter
import json,sys,hashlib
root=Path(__file__).resolve().parents[1]
source=Path(sys.argv[1]);out=root/'art/capital_pixel';out.mkdir(exist_ok=True)
rows=json.loads((root/'art/capital_species_3d/manifest.json').read_text())
prefix=sys.argv[2] if len(sys.argv)>2 else ""
previous={r["id"]:r for r in json.loads((out/"manifest.json").read_text())} if prefix else {}
report=[]
for row in rows:
 id=row['id']
 if prefix and not id.startswith(prefix):
  report.append(previous[id]);continue
 raw=Image.open(source/(id+'.png')).convert('RGBA')
 assert raw.size==(800,640),id
 result=Image.new('RGBA',raw.size)
 # Limit colours globally for a cohesive palette, without dithering.
 quant=raw.convert('RGB').quantize(colors=128,dither=Image.Dither.NONE).convert('RGB')
 bounds=[]
 for d in range(8):
  for c in range(10):
   rect=(c*80,d*80,c*80+80,d*80+80)
   alpha=raw.crop(rect).getchannel('A').point(lambda v:255 if v>=128 else 0)
   bbox=alpha.getbbox();assert bbox and bbox[0]>0 and bbox[1]>0 and bbox[2]<80 and bbox[3]<80,(id,d,c,bbox)
   bounds.append(bbox)
   rgb=quant.crop(rect).convert('RGBA');rgb.putalpha(alpha)
   # Four-connected pixel outline, never a soft halo.
   rim=ImageChops.lighter(ImageChops.lighter(ImageChops.offset(alpha,1,0),ImageChops.offset(alpha,-1,0)),ImageChops.lighter(ImageChops.offset(alpha,0,1),ImageChops.offset(alpha,0,-1)))
   border=Image.new('RGBA',(80,80),(23,15,30,0));border.putalpha(rim)
   border.alpha_composite(rgb)
   aligned=Image.new('RGBA',(80,80));aligned.alpha_composite(border,(0,0))
   result.paste(aligned,(c*80,d*80))
 result.save(out/(id+'.png'),optimize=True)
 # All facing rows and animated walk cycles must contain distinct visible frames.
 dirs={hashlib.sha256(result.crop((0,d*80,80,d*80+80)).tobytes()).hexdigest() for d in range(8)}
 assert len(dirs)==8,(id,len(dirs))
 walk={hashlib.sha256(result.crop((c*80,0,c*80+80,80)).tobytes()).hexdigest() for c in range(4,10)}
 if row.get('animated'):assert len(walk)>=4,(id,len(walk))
 report.append({'id':id,'directions':len(dirs),'walk_frames':len(walk),'animated':row.get('animated',False),'bytes':(out/(id+'.png')).stat().st_size})
(out/'manifest.json').write_text(json.dumps(report,indent=2)+'\n')
print('PIXEL_FINISH',len(report),'atlases',sum(x['bytes'] for x in report),'bytes',sum(x['animated'] for x in report),'animated variants')
