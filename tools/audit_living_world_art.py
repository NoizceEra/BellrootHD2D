"""Pixel atlas QA, portrait derivation and contact sheets. Uses the rendered
Bellroot art, not image placeholders. No game state or content IDs changed."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import hashlib,json,math,struct,wave
ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/"art/living_world"
PRE=ROOT/"build/qa/living-world-art"
PRE.mkdir(parents=True,exist_ok=True)
PORTRAITS=ART/"portraits";PORTRAITS.mkdir(exist_ok=True)
ICONS=ART/"icons"
expected={"mossbound_colossus":192,"skyglass_roc":192,"hollow_toll":192,"mossbell_crown":96,"lilychime_bloom":96}
def frame(im,s,row,col):return im.crop((col*s,row*s,(col+1)*s,(row+1)*s))
def fit(im,size,pad):
    bb=im.getchannel("A").getbbox();assert bb
    crop=im.crop(bb);factor=min((size-2*pad)/crop.width,(size-2*pad)/crop.height)
    crop=crop.resize((max(1,int(crop.width*factor)),max(1,int(crop.height*factor))),Image.Resampling.NEAREST)
    result=Image.new("RGBA",(size,size));result.alpha_composite(crop,((size-crop.width)//2,(size-crop.height)//2));return result
report=[]
for name,s in expected.items():
    path=ART/"sprites"/(name+".png")
    im=Image.open(path).convert("RGBA");assert im.size==(s*15,s*8),(name,im.size)
    hashes=set();bounds=[]
    for row in range(8):
        for col in range(15):
            f=frame(im,s,row,col);alpha=f.getchannel("A")
            bbox=alpha.getbbox()
            assert bbox and bbox[0]>0 and bbox[1]>0 and bbox[2]<s and bbox[3]<s,(name,row,col,bbox)
            assert not set(alpha.get_flattened_data())-{0,255},(name,"non-binary alpha")
            hashes.add(hashlib.sha256(f.tobytes()).hexdigest());bounds.append(bbox)
        assert len({frame(im,s,row,c).tobytes() for c in range(10,14)})>=3,(name,row,"attack pose")
    assert len(hashes)>=75,(name,len(hashes))
    report.append({"asset":name,"frame_size":s,"frames":120,"unique_frames":len(hashes),"alpha":"binary","bounds":"all frames within cell","bytes":path.stat().st_size})
    f=frame(im,s,0,0)
    if s==192:fit(f,192,12).save(PORTRAITS/(name+".png"),optimize=True)
    else:fit(f,64,6).save(ICONS/(name+".png"),optimize=True)
# Three portraits derived from existing approved NPC-style frog sprites.
# These are proposed appearances, not new lore-confirmed NPCs.
for name,src in [("lantern_concord_steward","lamplighter"),("windwright_circle_steward","tinker"),("rootsong_archive_steward","hermit")]:
    im=Image.open(ROOT/"art/heroes"/(src+".png")).convert("RGBA");s=im.width//15
    assert im.height==s*8
    fit(frame(im,s,0,0),128,8).save(PORTRAITS/(name+".png"),optimize=True)
# Quiet, exactly periodic 8 second synth ambience; no external recordings.
sr=22050;seconds=8
for name,tones in [("garden_calm",(110,164.875,219.875)),("garden_restored",(130.875,196,261.625)),("seedwake_festival",(146.875,220,293.625))]:
    freqs=[round(f*seconds)/seconds for f in tones]
    samples=[]
    for n in range(sr*seconds):
        t=n/sr
        v=sum(math.sin(math.tau*f*t)*(.4+.3*math.sin(math.tau*(i+1)*t/seconds)) for i,f in enumerate(freqs))*.045
        v+=.014*math.sin(math.tau*7*t/seconds)*math.sin(math.tau*880*t)
        samples.append(int(v*32767))
    with wave.open(str(ART/"audio"/(name+".wav")),"wb") as w:
        w.setparams((1,2,sr,len(samples),"NONE","not compressed"));w.writeframes(struct.pack("<"+"h"*len(samples),*samples))
# Inspect icons and VFX independently.
for path in ICONS.glob("*.png"):
    im=Image.open(path).convert("RGBA")
    assert im.size==(64,64) and im.getchannel("A").getbbox()
    assert im.getchannel("A").getextrema()==(0,255)
for path in (ART/"vfx").glob("*.png"):
    im=Image.open(path).convert("RGBA")
    assert im.size==(1024,128)
    assert all(im.crop((128*i,0,128*(i+1),128)).getchannel("A").getbbox() for i in range(8))
for path in (ART/"audio").glob("*.wav"):
    with wave.open(str(path),"rb") as w:
        assert w.getnchannels()==1 and w.getframerate()==22050 and 0<w.getnframes()<=sr*8
# Render review: front, 3/4, back, attack windup/strike, hurt from actual atlas.
font=ImageFont.load_default()
page=Image.new("RGB",(1100,720),"#252b32");d=ImageDraw.Draw(page)
d.text((20,14),"BELLROOT / LIVING WORLD - actual rendered atlas frames",fill="#f1dfba",font=font)
for i,(name,s) in enumerate(expected.items()):
    im=Image.open(ART/"sprites"/(name+".png")).convert("RGBA")
    d.text((20,54+i*130),name.replace("_"," ").title(),fill="#f1dfba",font=font)
    for j,(r,c) in enumerate([(0,0),(1,0),(4,0),(0,10),(0,12),(0,14)]):
        f=fit(frame(im,s,r,c),115,4)
        page.paste(f,(220+j*140,36+i*130),f)
page.save(PRE/"creature_review.png")
paths=sorted(ICONS.glob("*.png"));sheet=Image.new("RGB",(720,math.ceil(len(paths)/5)*105+35),"#252b32");d=ImageDraw.Draw(sheet);d.text((12,9),"BELLROOT / new icon pack",fill="#f1dfba",font=font)
for i,p in enumerate(paths):
    y=30+i//5*105;x=(i%5)*144
    im=Image.open(p).convert("RGBA");sheet.paste(im,(x+40,y),im);d.text((x+5,y+70),p.stem.replace("journal_","").replace("_"," "),fill="#f1dfba",font=font)
sheet.save(PRE/"icon_review.png")
paths=sorted(PORTRAITS.glob("*.png"))
page=Image.new("RGB",(720,420),"#252b32");d=ImageDraw.Draw(page)
d.text((12,8),"BELLROOT / boss and proposed steward portraits",fill="#f1dfba")
for i,p in enumerate(paths):
    x=i%3*240;y=30+i//3*190
    im=Image.open(p).convert("RGBA");im.thumbnail((145,145),Image.Resampling.NEAREST)
    page.paste(im,(x+(240-im.width)//2,y),im)
    d.text((x+10,y+150),p.stem.replace("_"," "),fill="#f1dfba")
page.save(PRE/"portrait_review.png")
paths=sorted((PRE/"model-previews").glob("*.png"))
if len(paths)==11:
    page=Image.new("RGB",(960,math.ceil(len(paths)/3)*252+34),"#252b32");d=ImageDraw.Draw(page)
    d.text((14,10),"BELLROOT / Living World - actual re-imported GLB previews",fill="#f1dfba")
    for i,p in enumerate(paths):
        x=i%3*320;y=34+i//3*252
        im=Image.open(p).convert("RGBA");im.thumbnail((310,220))
        page.paste(im,(x+(320-im.width)//2,y),im)
        d.text((x+12,y+223),p.stem.replace("_"," ").title(),fill="#f1dfba")
    page.save(PRE/"model_review.png")
(PRE/"atlas_qa.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
print("LW_ATLAS_QA_PASS",json.dumps(report))
