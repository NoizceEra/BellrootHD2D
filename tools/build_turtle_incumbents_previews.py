#!/usr/bin/env python3
"""Post-process TRUE Blender turtles: dialogue portraits, turnarounds and review."""
from pathlib import Path
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[1]
HERO=ROOT/"art/heroes"; OUT=ROOT/"art/turtles";OUT.mkdir(exist_ok=True)
board=Image.new("RGB",(2*340,4*332),(42,32,30))
pen=ImageDraw.Draw(board)
for row,who in enumerate(("hesh_candidate","orra_candidate")):
    sheet=Image.open(HERO/f"turtle_{who}.png").convert("RGBA")
    assert sheet.size==(1200,640),who
    face=sheet.crop((0,560,80,640))
    b=face.getchannel("A").getbbox();assert b,who
    crop=face.crop(b)
    scale=min(44/crop.width,44/crop.height)
    crop=crop.resize((round(crop.width*scale),round(crop.height*scale)),Image.Resampling.NEAREST)
    portrait=Image.new("RGBA",(48,48))
    portrait.alpha_composite(crop,((48-crop.width)//2,47-crop.height))
    portrait.save(OUT/f"turtle_{who}_portrait.png")
    strip=Image.new("RGBA",(320,80))
    for i,d in enumerate((0,2,4,6)):
        frame=sheet.crop((0,(7-d)*80,80,(8-d)*80))
        strip.alpha_composite(frame,(i*80,0))
        zoom=frame.resize((320,320),Image.Resampling.NEAREST)
        x=(i%2)*340;y=(row*2+(i//2))*332
        pen.rounded_rectangle((x+3,y+3,x+336,y+329),radius=12,fill=(62,51,44),outline=(170,133,79),width=2)
        board.paste(zoom,(x+12,y+7),zoom)
        pen.text((x+15,y+310),who.upper()+" / "+("FRONT","SIDE","BACK","OTHER SIDE")[i],fill=(255,230,183))
    strip.save(OUT/f"turtle_{who}_turnaround.png")
board.save(OUT/"turtle_incumbents_review.png")
print("TURTLE_R1_REVIEW_PASS: two 48px dialogue portraits, two 4-view turnarounds, actual game sprites")
