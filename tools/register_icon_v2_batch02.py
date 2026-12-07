"""Stage Batch 02 (40 generated v2 base-ability icon crops) as reproducible source artwork.
Called only after manual semantic assignment; does not itself change active game textures.
"""
from pathlib import Path
import json,hashlib,shutil
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
SRC=Path(r"D:/tmp/bellroot-v2-next40-received")
DST=ROOT/"docs/images/icon_style_v2_batch02"
DST.mkdir(parents=True,exist_ok=True)
catalog=json.loads((ROOT/"tools/skill_icon_catalog.json").read_text(encoding="utf-8"))
names={(r["cls"],int(r["id"])):str(r["name"]) for r in catalog}
approved=json.loads((ROOT/"tools/icon_v2_candidate_manifest.json").read_text(encoding="utf-8"))
base={(r["calling"],int(r["skill_id"])) for r in approved["skill_icons"]}
assert len(base)==10
entries=[]
for cls in ("bellstaff","bow","blades","hammer","windhook"):
 files=sorted(SRC.glob(f"icon_v2_{cls}_*.png"))
 assert len(files)==8,(cls,len(files))
 for source in files:
  sid=int(source.stem.split("_")[-1])
  assert (cls,sid) not in base and (cls,sid) in names
  with Image.open(source) as img:
   img.load()
   assert img.size==(64,64) and img.format=="PNG"
  output=DST/source.name
  shutil.copyfile(source,output)
  entries.append({"calling":cls,"skill_id":sid,"ability":names[(cls,sid)],"source":str(output.relative_to(ROOT)).replace("\\","/"),"sha256":hashlib.sha256(output.read_bytes()).hexdigest()})
assert len(entries)==40
manifest={"version":1,"batch":"v2 simplified illustrated base skills 02","source_note":"40 icon images individually cropped from one AI-generated Bellroot class-row concept sheet; manually mapped to corresponding class-local ability names and IDs; not 40 independently commissioned paintings","icons":entries}
(ROOT/"tools/icon_v2_batch02_manifest.json").write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
print("V2_BATCH02_REGISTER_PASS: 40 additional source PNGs; 8 per calling; 0 stable-ID conflicts")
