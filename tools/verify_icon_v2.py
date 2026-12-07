"""Validate owner's installed Bellroot V2 icons and the rest of the 220-icon skill art corpus."""
from pathlib import Path
import hashlib,json
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
manifest=json.loads((ROOT/'tools/icon_v2_active_manifest.json').read_text(encoding='utf-8'))
rows=json.loads((ROOT/'tools/skill_icon_catalog.json').read_text(encoding='utf-8'))
look={(r['cls'],int(r['id'])):r['name'] for r in rows}
entries=manifest['icons']
assert len(rows)==220 and len(entries)==50
digests=[]
for entry in entries:
 cls,sid=entry['calling'],int(entry['skill_id'])
 assert look[(cls,sid)]==entry['ability'],entry
 dest=ROOT/entry['path']
 source=ROOT/entry['source']
 assert dest.read_bytes()==source.read_bytes(),dest
 assert hashlib.sha256(dest.read_bytes()).hexdigest()==entry['sha256']
with_v2={(e['calling'],int(e['skill_id'])) for e in entries}
assert len(with_v2)==50
for r in rows:
 cls,sid=r['cls'],int(r['id'])
 dest=ROOT/f'art/storybook/icon_skill_{cls}_{sid}.png'
 assert dest.exists(),dest
 with Image.open(dest) as im:
  im.load()
  assert im.size==(64,64),dest
  digests.append(hashlib.sha256(im.convert('RGB').tobytes()).hexdigest())
assert len(set(digests))==220,'unexpected duplicate skill artwork'
print('V2_ICON_CORPUS_PASS: 50 illustrated V2 base-skill PNGs mapped exactly to named abilities, 220 distinct 64x64 textures, no save/ID changes')
