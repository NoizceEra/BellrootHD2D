"""Build the review sheet comparing Bellroot's pre-illustration procedural glyph
with the presently integrated detailed illustration. This script never changes
live art. The new v2 concept is separately presented for owner approval.
"""
from pathlib import Path
import io, json, subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"docs/images/icon_v2_baseline_comparison.png"
BASE="c30d2c6"
DETAIL_BASE="8e9904d" # frozen original Batch 01 before approved V2 replacement
items=[
 ("Bellstaff", "bellstaff",0,"Chime Strike"),
 ("Bellstaff", "bellstaff",1,"Mending Peal"),
 ("Bow","bow",0,"Ricochet Shot"),
 ("Bow","bow",4,"Sleet Arrow"),
 ("Blades","blades",0,"Twin Clap"),
 ("Blades","blades",2,"Thunder Rush"),
 ("Hammer","hammer",1,"Shockwave"),
 ("Hammer","hammer",3,"Bulwark"),
 ("Windhook","windhook",0,"Hook Lash"),
 ("Windhook","windhook",5,"Frost Cyclone"),
]
catalog=json.loads((ROOT/'tools/skill_icon_catalog.json').read_text(encoding='utf-8'))
lookup={(r['cls'],int(r['id'])):r['name'] for r in catalog}
assert len(items)==10 and len({(cls,sid) for _,cls,sid,_ in items})==10
assert all(lookup[(cls,sid)]==name for _,cls,sid,name in items)
assert all(sum(1 for _,c,_,_ in items if c==cls)==2 for cls in ('bellstaff','bow','blades','hammer','windhook'))
W,H=1120,705
canvas=Image.new("RGB",(W,H),(224,210,178))
draw=ImageDraw.Draw(canvas)
fontdir=ROOT/"art/fonts"
head=ImageFont.truetype(str(fontdir/"Briarhand-Bold.ttf"),22)
med=ImageFont.truetype(str(fontdir/"Briarhand-Bold.ttf"),17)
small=ImageFont.truetype(str(fontdir/"Briarhand-Regular.ttf"),13)
draw.text((20,8),"BELLROOT  |  ICON STYLE V2  |  BEFORE / CURRENT",font=head,fill=(56,43,30))
draw.text((20,40),"Reference only: LEFT = original procedural  |  RIGHT = detailed Batch 01  |  Proposed V2 concept shown in conversation",font=small,fill=(91,68,45))
for n,(label,cls,sid,name) in enumerate(items):
 col=n%5; row=n//5
 x=14+col*220
 y=76+row*307
 draw.rounded_rectangle((x,y,x+208,y+289),radius=8,fill=(70,59,48),outline=(160,117,68),width=2)
 draw.text((x+10,y+9),label,font=med,fill=(250,219,151))
 draw.text((x+10,y+34),f"{name}   #{sid}",font=small,fill=(244,232,198))
 path=f"art/storybook/icon_skill_{cls}_{sid}.png"
 old=subprocess.run(["git","-C",str(ROOT),"show",f"{BASE}:{path}"],capture_output=True,check=True).stdout
 with Image.open(io.BytesIO(old)) as g: previous=g.convert("RGBA").resize((90,90),Image.Resampling.NEAREST)
 detailed=subprocess.run(["git","-C",str(ROOT),"show",f"{DETAIL_BASE}:{path}"],capture_output=True,check=True).stdout
 with Image.open(io.BytesIO(detailed)) as g: current=g.convert("RGBA").resize((90,90),Image.Resampling.NEAREST)
 canvas.paste(previous,(x+7,y+66),previous)
 canvas.paste(current,(x+110,y+66),current)
 draw.text((x+10,y+163),"ORIGINAL",font=small,fill=(213,194,154))
 draw.text((x+113,y+163),"CURRENT",font=small,fill=(213,194,154))
 draw.line((x+11,y+192,x+197,y+192),fill=(151,118,75),width=1)
 draw.text((x+10,y+204),"V2 goal:",font=med,fill=(250,219,151))
 for i,line in enumerate(["one clear subject","one effect accent","simpler shading","no scene clutter"]):
  draw.text((x+13,y+228+i*15),line,font=small,fill=(239,225,191))
OUT.parent.mkdir(parents=True,exist_ok=True)
canvas.save(OUT,optimize=True)
print("ICON_V2_COMPARISON_PASS:",len(items),"abilities",OUT,OUT.stat().st_size,"bytes")

# Three-way owner review sheet. Candidate art remains outside art/storybook.
candidate_dir=ROOT/"docs/images/icon_style_v2_candidates"
if all((candidate_dir/f"icon_v2_{cls}_{sid}.png").is_file() for _,cls,sid,_ in items):
    W3,H3=1320,690
    tri=Image.new("RGB",(W3,H3),(224,210,178))
    dd=ImageDraw.Draw(tri)
    dd.text((20,7),"BELLROOT  |  ICON V2  |  THREE-WAY APPROVAL COMPARISON",font=head,fill=(56,43,30))
    dd.text((20,39),"Historical comparison: original procedural / Batch 01 detailed / now-approved V2 asset.",font=small,fill=(91,68,45))
    for n,(label,cls,sid,name) in enumerate(items):
        col=n%5; row=n//5
        x=10+col*263; y=75+row*305
        dd.rounded_rectangle((x,y,x+252,y+290),radius=7,fill=(69,58,47),outline=(158,115,69),width=2)
        dd.text((x+10,y+8),label,font=med,fill=(249,218,151))
        dd.text((x+10,y+32),name+f"  ID {sid}",font=small,fill=(239,229,203))
        path=f"art/storybook/icon_skill_{cls}_{sid}.png"
        old=subprocess.run(["git","-C",str(ROOT),"show",f"{BASE}:{path}"],capture_output=True,check=True).stdout
        detailed=subprocess.run(["git","-C",str(ROOT),"show",f"{DETAIL_BASE}:{path}"],capture_output=True,check=True).stdout
        source_paths=(io.BytesIO(old),io.BytesIO(detailed),candidate_dir/f"icon_v2_{cls}_{sid}.png")
        for j,source in enumerate(source_paths):
            with Image.open(source) as im:
                assert im.size==(64,64),source
                icon=im.convert("RGBA").resize((74,74),Image.Resampling.NEAREST)
            tri.paste(icon,(x+7+j*80,y+63),icon)
        for j,caption in enumerate(("ORIGINAL","BATCH 01","V2 APPROVED")):
            dd.text((x+7+j*80,y+145),caption,font=small,fill=(244,218,166))
        dd.line((x+10,y+170,x+242,y+170),fill=(147,115,74))
        for j,line in enumerate(("One action silhouette","One effect cue","Reduced internal detail","V2: live for these 10")):
            dd.text((x+11,y+183+j*22),line,font=small,fill=(244,231,205))
    three=ROOT/"docs/images/icon_v2_three_way_comparison.png"
    tri.save(three,optimize=True)
    print("ICON_V2_THREE_WAY_COMPARISON_PASS",len(items),"samples",three,three.stat().st_size,"bytes")
else:
    print("ICON_V2_THREE_WAY_COMPARISON_SKIPPED: one or more candidate PNGs missing")

if all((candidate_dir/f"icon_v2_{cls}_{sid}.png").is_file() for _,cls,sid,_ in items):
    import hashlib
    manifest={
        "version": 1,
        "status": "review_only_not_game_runtime",
        "source": "AI-generated 5x2 concept sheet; ten crops resized to 64x64 RGB PNG",
        "approved": False,
        "skill_icons": [
            {
                "calling": cls,
                "skill_id": sid,
                "name": name,
                "file": f"docs/images/icon_style_v2_candidates/icon_v2_{cls}_{sid}.png",
                "sha256": hashlib.sha256((candidate_dir/f"icon_v2_{cls}_{sid}.png").read_bytes()).hexdigest(),
            }
            for _,cls,sid,name in items
        ],
    }
    mpath=ROOT/"tools/icon_v2_candidate_manifest.json"
    mpath.write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    print("ICON_V2_REVIEW_MANIFEST_PASS:",len(manifest["skill_icons"]),"candidate digests",mpath)
