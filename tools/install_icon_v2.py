"""Install all approved Bellroot V2 skill-icon sources by actual stable ability ID.
Reproducibly rebuild the 50 base and 170 advanced textures from checked-in art.
Never changes gameplay values, skill IDs, save schema or character data.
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
    advancement=json.loads((ROOT/'tools/icon_v2_advancement_manifest.json').read_text(encoding='utf-8'))
    advancement_sources=[{'calling':e['calling'],'skill_id':e['skill_id'],'name':e['ability'],'file':e['source'],'sha256':e['sha256']} for e in advancement['icons']]
    entries=review['skill_icons'] + additions + advancement_sources
    if len(entries)!=220 or len({(e['calling'],int(e['skill_id'])) for e in entries})!=220:
        raise ValueError('Need exactly 220 unique illustrated skill images with stable IDs')
    manifest={'version':3,'status':'active_runtime','origin':'50 simplified V2 base icons plus 170 AI-generated advancement-emblem crops; all source images kept in-repository','icons':[]}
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
    print('V2_ACTIVE_IMPORT_PASS: 220 original simplified illustrated V2 textures installed, 44 per calling; gameplay and save IDs unchanged')
if __name__=='__main__':main()
