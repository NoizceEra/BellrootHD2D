"""Lebellia mouse residents: compose existing Blender-rendered modular assets.
Review only: output never registers NPCs or playable characters.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from build_species_looks import compose, cell
from validate_species_sheet import verify
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"art/reviews/lebellia_mouse"
OUT.mkdir(parents=True,exist_ok=True)
looks=[("Tuck • route engineer R2","tuck"),("Penny • hearth baker R2","penny"),("Mallow • charter runner R2","mallow")]
font=ROOT/"art/fonts/Briarhand-Bold.ttf"
def face(sz):return ImageFont.truetype(str(font),sz)
board=Image.new("RGB",(1250,860),"#e8d6ad")
d=ImageDraw.Draw(board)
d.rounded_rectangle((12,12,1238,848),radius=12,outline="#8b6d44",width=4)
d.text((625,38),"LEBELLIA • MOUSE RESIDENT STUDIES",font=face(38),anchor="mm",fill="#493a2b")
d.text((625,78),"Three Blender R2 resident costumes • Non-playable • Owner review",font=face(23),anchor="mm",fill="#6d5940")
frog=Image.open(ROOT/"art/heroes/bellstaff.png").convert("RGBA")
turtle=Image.open(ROOT/"art/heroes/turtle_bracken.png").convert("RGBA")
for i,(name,stem) in enumerate(looks):
    path=OUT/f"mouse_{stem}_surveyor_r2.png"
    sheet=Image.open(path).convert("RGBA")
    assert not verify(path),verify(path)
    # Validate actual pose variation, not only filled tiles.
    strides=[len({cell(sheet,d,j).tobytes() for j in range(4,10)}) for d in range(8)]
    assert strides==[6]*8,strides
    print(name,'distinct walk poses',strides)
    portrait=cell(sheet,0).crop((8,2,72,74)).resize((48,48),Image.Resampling.LANCZOS)
    portrait.save(OUT/f"mouse_{stem}_portrait.png")
    y=115+i*205
    d.rounded_rectangle((28,y,1222,y+191),radius=10,fill="#cfb98f",outline="#a2875e")
    d.text((46,y+12),name,font=face(26),fill="#493a2b")
    for j in range(8):
        x=46+j*108
        d.rounded_rectangle((x,y+48,x+96,y+144),radius=6,fill="#4b514a" if j%2 else "#34433c")
        im=cell(sheet,j,0).resize((96,96),Image.Resampling.NEAREST)
        board.paste(im,(x,y+48),im)
        d.text((x+48,y+156),str(j*45)+"°",font=face(18),anchor="mm",fill="#493a2b")
    for j,(label,img) in enumerate([("Walk",cell(sheet,0,7)),("Action",cell(sheet,0,11)),("Portrait",portrait)]):
        x=920+j*96
        im=img.resize((80,80),Image.Resampling.NEAREST)
        board.paste(im,(x,y+50),im)
        d.text((x+40,y+148),label,font=face(16),anchor="mm",fill="#493a2b")
d.text((45,755),"Scale reference • existing frog and turtle sprites",font=face(22),fill="#493a2b")
for j,img in enumerate([cell(frog,0),cell(turtle,0),cell(Image.open(OUT/"mouse_tuck_surveyor_r2.png").convert("RGBA"),0)]):
    board.paste(img,(550+j*90,744),img)
d.text((45,813),"Three sheets • 360 populated cells • six distinct walk poses per direction",font=face(20),fill="#493a2b")
board.save(OUT/"lebellia_mouse_review.png",optimize=True)
print("LEBELLIA_MOUSE_REVIEW_PASS all three R2 sheets, 360 populated cells and six distinct walk poses per direction")
