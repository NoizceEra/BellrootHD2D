from pathlib import Path
from PIL import Image, ImageDraw
import sys, json
p=Path(sys.argv[1])
out=p/'art/crownlands/community'
out.mkdir(parents=True,exist_ok=True)
rows=json.loads("[[\"crown_north\",\"Orrin\",\"weather observer\",\"I watch the cloud line so the watchfolk can travel safely.\",\"owl_wayfinder\",\"829fc2\",\"e4cfa0\",\"Lark\",\"trail mender\",\"A well-kept trail is a promise to the next traveler.\",\"gatherer\",\"a5a36e\",\"e3d9bd\"],[\"crown_northeast\",\"Rill\",\"water keeper\",\"The city fountains begin with these quiet waters.\",\"gatherer\",\"659caa\",\"d3e9d8\",\"Pearl\",\"reed basketmaker\",\"I weave the reeds while the cascade sings.\",\"turtle_talla\",\"8ea878\",\"f2cf9d\"],[\"crown_southeast\",\"Barley\",\"seed steward\",\"We save the strongest seeds for the next season.\",\"farmer\",\"bd9957\",\"e9ddb1\",\"Honey\",\"orchard courier\",\"Fresh fruit travels to the Hearth Quarter every morning.\",\"merchant\",\"c28b70\",\"f1d58c\"],[\"crown_south\",\"Slate\",\"survey assistant\",\"Northwatch keeps the official charter; these notes are only field observations.\",\"npc_underroot_fen\",\"8e7d9f\",\"e1bda6\",\"Mica\",\"stone conservator\",\"We mend the old stone without disturbing the roots beneath.\",\"gatherer\",\"9a8d72\",\"e0ca8b\"],[\"crown_southwest\",\"Clover\",\"habitat keeper\",\"Leave a little room for the small creatures in the moss.\",\"turtle_talla\",\"759a68\",\"eddd9c\",\"Sorrel\",\"herbalist\",\"The quiet grove teaches patience better than any book.\",\"gatherer\",\"a06d84\",\"d6dba0\"],[\"crown_west\",\"Copper\",\"wheelwright\",\"Every wagon deserves a sound wheel before it takes the road.\",\"merchant\",\"b77e52\",\"d3c2a7\",\"Juniper\",\"route clerk\",\"I keep the caravan notices sorted by destination.\",\"owl_archivist\",\"738f9c\",\"e5cf9e\"],[\"crown_northwest\",\"Fable\",\"manuscript keeper\",\"A copied page can survive when the original fades.\",\"owl_archivist\",\"9584b3\",\"e9d4b8\",\"Inkwell\",\"paper maker\",\"Good paper starts with fiber, water and patience.\",\"gatherer\",\"787ba2\",\"e8d9b1\"],[\"lebellia_rootwalk\",\"Ash\",\"root gardener\",\"We guide the young vines away from the roads.\",\"gatherer\",\"748e55\",\"e4c791\",\"Tansy\",\"rest stop keeper\",\"Sit beneath the roots whenever the road feels long.\",\"turtle_talla\",\"a5946d\",\"ebca9a\"],[\"lebellia_silkterrace\",\"Spindle\",\"thread dyer\",\"Every spool has a different shade of the kingdom.\",\"merchant\",\"9679a7\",\"ead2b1\",\"Bobbin\",\"loom apprentice\",\"My first finished cloth will go to the capital market.\",\"gatherer\",\"7c9ea4\",\"edcc9d\"],[\"lebellia_orchard\",\"Crabapple\",\"fruit sorter\",\"Bruised fruit goes to the kitchen; perfect fruit goes to the market.\",\"farmer\",\"b38764\",\"f0d6a1\",\"Pollen\",\"blossom tender\",\"The smallest blossoms deserve the gentlest hands.\",\"turtle_talla\",\"9bb56d\",\"f2d1a8\"]]")
for k,row in enumerate(rows):
 for i,start in enumerate((1,7)):
  name,role,line,base,body,trim=row[start:start+6]
  im=Image.open(p/'art/heroes'/f'{base}.png').convert('RGBA').crop((0,0,80,80))
  d=ImageDraw.Draw(im)
  j=k*2+i
  d.polygon([(27,45),(52,44),(57+j%3,55),(53,65),(40,69),(27,64),(22,55)],fill='#'+body,outline='#493a37')
  d.polygon([(21,24),(26+j%5,16),(40,10+j%6),(54,16),(60,24),(40,27)],fill='#'+trim,outline='#493a37')
  if j%3==0:
   d.line((30,49,40,59,51,49),fill='#'+trim,width=2)
  elif j%3==1:
   d.rectangle((38,48,42,65),fill='#'+trim)
  else:
   d.line((29,57,51,57),fill='#'+trim,width=3)
  d.rectangle((31+j%8,51,34+j%8,54),fill='#'+trim)
  im.save(out/f'{row[0]}_{i}.png',optimize=True)
