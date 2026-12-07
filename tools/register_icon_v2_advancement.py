"""Stage original AI-produced V2 advancement PNGs into the repository.

Reads a completed transfer directory, checks exact 170 stable skill IDs and PNG
pixel identities, records per-source SHA256 and maps them against the real
ability catalog. Does not alter gameplay, skill definitions or save data.
"""
from __future__ import annotations
import argparse, hashlib, json, shutil
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
CLASSES=("bellstaff","bow","blades","hammer","windhook")
IDS=set(range(8,24))|set(range(26,44))
DEST=ROOT/"docs/images/icon_style_v2_advancement"
MANIFEST=ROOT/"tools/icon_v2_advancement_manifest.json"
CATALOG=ROOT/"tools/skill_icon_catalog.json"

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--from-dir",type=Path,required=True)
    args=p.parse_args()
    catalog=json.loads(CATALOG.read_text(encoding="utf-8"))
    lookup={(r["cls"],int(r["id"])):r["name"] for r in catalog}
    assert len(lookup)==len(catalog)==220
    DEST.mkdir(parents=True,exist_ok=True)
    records=[]
    pixel_fingerprints=[]
    for cls in CLASSES:
        for sid in sorted(IDS):
            key=(cls,sid)
            assert key in lookup
            filename=f"icon_v2_{cls}_{sid}.png"
            source=args.from_dir/filename
            with Image.open(source) as im:
                im.load()
                if im.format!="PNG" or im.size!=(64,64):
                    raise ValueError(f"Invalid source: {source}")
                pixel_fingerprints.append(hashlib.sha256(im.convert("RGB").tobytes()).hexdigest())
            target=DEST/filename
            shutil.copyfile(source,target)
            sha=hashlib.sha256(target.read_bytes()).hexdigest()
            records.append({
                "calling":cls,"skill_id":sid,"ability":lookup[key],
                "source":target.relative_to(ROOT).as_posix(),
                "path":f"art/storybook/icon_skill_{cls}_{sid}.png",
                "sha256":sha,"pixel_sha256":pixel_fingerprints[-1]
            })
    if len(records)!=170 or len(set(pixel_fingerprints))!=170:
        raise ValueError("Missing or duplicated advancement artwork")
    manifest={
        "version":1,"status":"original_sources_installed_with_active_manifest",
        "origin":"AI-generated simplified storybook-emblem skill atlas; class-specific 64px crops",
        "note":"34 advancement skill IDs per calling, curated via named-skill motif matching; all source art stored locally; some icons are stylized interpretations",
        "icons":records
    }
    MANIFEST.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print("V2_ADVANCEMENT_SOURCES_PASS: 170 source PNGs, 5 x 34 IDs, unique original pixel artwork, skill names verified")
if __name__=="__main__":
    main()
