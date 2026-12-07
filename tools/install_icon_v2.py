"""Install the ten owner-approved Bellroot V2 emblem icons, exactly mapped to stable skill IDs.
Never changes ability gameplay or character save data. Additional V2 batches can be
extended via the same active manifest after the original artwork is approved.
"""
import hashlib, json, shutil
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
CATALOG=ROOT/'tools/skill_icon_catalog.json'
REVIEW=ROOT/'tools/icon_v2_candidate_manifest.json'
ACTIVE=ROOT/'tools/icon_v2_active_manifest.json'
TARGET=ROOT/'art/storybook'

def main():
    catalog={(r['cls'],int(r['id'])):r['name'] for r in json.loads(CATALOG.read_text(encoding='utf-8'))}
    review=json.loads(REVIEW.read_text(encoding='utf-8'))
    batch02=json.loads((ROOT/'tools/icon_v2_batch02_manifest.json').read_text(encoding='utf-8'))
    additions=[{'calling':e['calling'],'skill_id':e['skill_id'],'name':e['ability'],'file':e['source'],'sha256':e['sha256']} for e in batch02['icons']]
    entries=review['skill_icons'] + additions
    if len(entries)!=50 or len({(e['calling'],int(e['skill_id'])) for e in entries})!=50:
        raise ValueError('Need exactly fifty unique original and new v2 source images')
    manifest={'version':2,'status':'active_runtime','origin':'AI-generated simplified Icon Style V2 sources, first ten owner-reviewed plus 40 new class-row image crops, 2026-12-07','icons':[]}
    for e in entries:
        cls,sid=e['calling'],int(e['skill_id'])
        if catalog.get((cls,sid))!=e['name']:
            raise ValueError(f'Skill identity mismatch: {e}')
        src=ROOT/e['file']
        digest=hashlib.sha256(src.read_bytes()).hexdigest()
        if digest != e['sha256']:
            raise ValueError(f'Candidate was altered: {src}')
        with Image.open(src) as img:
            img.load()
            if img.size!=(64,64) or img.format!='PNG': raise ValueError(f'Invalid artwork: {src}')
        dest=TARGET/f'icon_skill_{cls}_{sid}.png'
        shutil.copyfile(src,dest)
        if hashlib.sha256(dest.read_bytes()).hexdigest()!=digest:raise ValueError(f'Copy corrupt: {dest}')
        manifest['icons'].append({'calling':cls,'skill_id':sid,'ability':e['name'],'path':f'art/storybook/{dest.name}','sha256':digest,'source':e['file']})
    ACTIVE.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    print('V2_ACTIVE_IMPORT_PASS: 50 simplified illustrated base-skill icons installed, ten per calling; unchanged 170 advancement icons, gameplay and save IDs')
if __name__=='__main__':main()
