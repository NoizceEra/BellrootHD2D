from pathlib import Path
import json, os
os.chdir(Path(__file__).resolve().parents[1])
from PIL import Image
root=Path('art/field_wardrobe')
# Authored palette variants of existing animated silhouettes, preserving depth and alpha.
# Family, source, new ID, label, shadow/mid/high colours
variants=[
('top','barkplate','amberplate','Amberplate','39252b','a65e31','ffd489'),
('top','reedmantle','moonweave-coat','Moonweave Coat','202b48','617fae','d2e6ff'),
('top','mistward-mantle','rosewood-cloak','Rosewood Cloak','3e2437','955470','ffd0aa'),
('pants','orchard-breeches','amber-breeches','Amber Breeches','332627','976139','eec17e'),
('pants','dusk-trousers','moon-trousers','Moon Trousers','202b42','61748c','c4dbe0'),
('feet','acorn-boots','brassstep-boots','Brassstep Boots','352721','9a713b','edc779'),
('feet','lantern-treads','frost-treads','Frost Treads','202b45','7198b4','d0f1ff'),
('head','acorn-circlet','sunleaf-circlet','Sunleaf Circlet','403021','b88736','ffe59b'),
('head','mistcap','twilight-cap','Twilight Cap','302440','7f609b','e6b9e2'),
('head','bellward-greathelm','amber-greathelm','Amber Greathelm','34262d','a56e38','ffdb88'),
('face','porcelain-mask','moonstone-mask','Moonstone Mask','24324a','7495ad','e1f3ff'),
('face','brass-spectacles','silver-spectacles','Silver Spectacles','26313b','8ca2a9','edf5e4'),
('mouth','reed-whistle','amber-whistle','Amber Whistle','422b28','b77a42','ffe2a0'),
('staff','foxfire-staff','moonfire-staff','Moonfire Staff','252b4d','6d8fbf','d9ffff'),
('staff','melee_sword2','sunleaf-blade','Sunleaf Blade','39242c','ac7040','ffe5a6'),
('staff','shoot_bow2','moonweave-bow','Moonweave Bow','292441','7e83b7','dce9ff'),
('staff','heavy_hammer2','amber-maul','Amber Maul','38242a','a56332','ffe29e'),
('staff','melee_hook2','silver-reedhook','Silver Reedhook','203d3e','70a6a1','d7f5de')]
def color(s): return tuple(bytes.fromhex(s))
def make(src,dst,palette):
 im=Image.open(src).convert('RGBA')
 assert im.size==(1200,640), (src,im.size)
 colors=list(map(color,palette))
 pixels=im.load()
 for y in range(im.height):
  for x in range(im.width):
   r,g,b,a=pixels[x,y]
   if not a: continue
   # Preserve fine value and dither; map dark, mid and bright surfaces separately.
   v=(r*54+g*183+b*19)//256
   k=min(1,v//128); t=(v-k*128)/(127 if k else 128)
   c=tuple(round(colors[k][j]*(1-t)+colors[k+1][j]*t) for j in range(3))
   pixels[x,y]=(*c,a)
 im.save(dst,optimize=True)
import shutil
for slot,source,key,label,*palette in variants:
 classic='_' in source
 poses=[source.split('_')[0]] if classic else ['cast'] if slot=='staff' else ['cast','heavy','melee','shoot']
 for pose in poses:
  src=(Path('art/layers')/source) if classic else root/(pose+'_'+source)
  dst=root/(pose+'_'+key)
  make(Path(str(src)+'.png'),Path(str(dst)+'.png'),palette)
  shutil.copyfile(str(src)+'_d.png',str(dst)+'_d.png')
print('WARDROBE_VARIANTS',len(variants))
Path('build').mkdir(exist_ok=True)
Path('build/wardrobe_wave.json').write_text(json.dumps(variants))
