"""Compare full and lite native exports; write the server geometry only after parity."""
from pathlib import Path
from collections import Counter
import argparse
import json
root=Path(__file__).resolve().parents[1]
qa=root/"build/qa/movement"
target=root/"multiplayer/server/native_static_collision.json"
parser=argparse.ArgumentParser()
parser.add_argument("--write",action="store_true")
args=parser.parse_args()
full=json.loads((qa/"native-static.json").read_text())
lite=json.loads((qa/"native-static-lite.json").read_text())
assert set(full)==set(lite)=={"chimecross","cloudgrove","reedmarsh"}
for name in full:
    def keys(rows):
        return Counter(tuple(sorted(r.items())) for r in rows)
    assert keys(full[name])==keys(lite[name]),f"Quality-dependent collision: {name}"
    full[name]=sorted(full[name],key=lambda r:(r["minX"],r["minZ"],r["maxX"],r["maxZ"]))
    print(name,len(full[name]))
data=json.dumps(full,separators=(",",":"))+"\n"
if args.write:
    target.write_text(data,encoding="utf-8")
else:
    assert json.loads(target.read_text())==full,"Native collision is stale; review --write"
print("STATIC_COLLISION_PARITY_PASS")
