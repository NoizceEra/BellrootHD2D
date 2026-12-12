"""Generate a travel animation from Bellroot's original UNAA-XII atlas."""
from pathlib import Path
from PIL import Image, ImageDraw
root=Path(__file__).resolve().parents[1]/'art/underroot/deep'
src=Image.open(root/'unaa.png').convert('RGBA')
assert src.size==(512,128),src.size
out=Image.new('RGBA',(1024,128))
for i in range(8):
    frame=src.crop(((i//2)*128,0,(i//2+1)*128,128))
    box=frame.getbbox()
    assert box and box[0]>=1 and box[1]>=1 and box[2]<=127 and box[3]<=127,box
    # Mechanical gait: modest body bob, retaining the original silhouette and palette.
    dest=Image.new('RGBA',(128,128))
    dy=max(1-box[1],min(127-box[3],[0,-1,-2,-1,0,1,2,1][i]))
    dest.alpha_composite(frame,(0,dy))
    out.paste(dest,(i*128,0))
out.save(root/'unaa_travel.png')
print('NAVIGATOR_ART',out.size)
