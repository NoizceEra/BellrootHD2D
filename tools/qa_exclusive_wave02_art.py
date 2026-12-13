"""Validate and preview the production Wave II atlases; Python + Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import hashlib, json, shutil, sys
IDS = ('sailwhorl','willowsnap_gharial','spoutling_gargoyle','rushclaw_grazer')
NAMES = ('Sailwhorl','Willowsnap Gharial','Spoutling Gargoyle','Rushclaw Grazer')
DESC = ('Ivory nautilus / sky-blue rotor', 'Willow moss / hinged needle jaws',
        'Fountain bronze / spring-loaded fins', 'Windblown rushes / fan-shaped rake')
DIRS = ('S','SE','E','NE','N','NW','W','SW')
SRC = Path(sys.argv[1])
OUT = Path(sys.argv[2])
OUT.mkdir(parents=True,exist_ok=True)
SZ = 128
def cell(im,d,c):
    return im.crop((c*SZ,d*SZ,(c+1)*SZ,(d+1)*SZ))
preview=[]
meta={'source':'tools/render_exclusive_wave02.py','facing_rows':DIRS,
      'columns':{'idle':[0,1,2,3],'move':[4,5,6,7,8,9],'tell':[10,11],'strike':[12],'recover':[13],'hurt':[14]},
      'art':{},'facing_contract':'model forward -Y, camera on -Y; positive Z turns yield the Bellroot row order'}
for slug,name in zip(IDS,NAMES):
    path = SRC / (slug+'.png')
    image = Image.open(path)
    assert image.mode=='RGBA' and image.size==(1920,1024),(slug,image.mode,image.size)
    preview.append(image)
    hashes={}; margins=[]
    for d in range(8):
        for c in range(15):
            frame=cell(image,d,c)
            alpha=frame.getchannel('A')
            b=alpha.getbbox()
            hist=alpha.histogram()
            assert b and hist[255]>190 and not sum(hist[1:255]),(slug,d,c,b)
            margin=min(b[0],b[1],SZ-b[2],SZ-b[3])
            assert margin>=2,(slug,d,c,b)
            margins.append(margin)
            hashes[d,c]=hashlib.sha256(frame.tobytes()).digest()
        assert len({hashes[d,c] for c in range(4,10)})==6,(slug,d,'walk')
        assert len({hashes[d,c] for c in range(10,14)})==4,(slug,d,'attack')
        assert hashes[d,14]!=hashes[d,0],(slug,d,'hurt')
    assert len({hashes[d,0] for d in range(8)})==8,(slug,'facing')
    meta['art'][slug]={'name':name,'atlas_px':[1920,1024],'cell_px':SZ,'anchor_px':[64,105],
                       'feet_padding_equivalent_96px':23*96/128,'minimum_transparent_margin_px':min(margins),
                       'binary_alpha':True,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'bytes':path.stat().st_size}
    shutil.copyfile(path,OUT/(slug+'.png'))
    print(slug,meta['art'][slug],flush=True)
(OUT/'exclusive_wave02_art_manifest.json').write_text(json.dumps(meta,indent=2)+'\n',encoding='utf-8')
def font(name, size):
    return ImageFont.truetype(str(Path(r'C:\Windows\Fonts')/name),size)
W,H=1430,1035
out=Image.new('RGBA',(W,H),'#f0e8d4'); d=ImageDraw.Draw(out)
d.rounded_rectangle((18,18,W-18,H-18),19,outline='#a98c66',width=2)
d.text((W//2,42),'B E L L R O O T   /   R E G I O N A L   B E S T I A R Y',font=font('segoeui.ttf',19),anchor='mt',fill='#745b3e')
d.text((W//2,79),'Four new regional encounters',font=font('georgiab.ttf',48),anchor='mt',fill='#44342b')
d.text((W//2,143),'Original Blender rigs, enlarged from the actual in-game atlases',font=font('segoeui.ttf',20),anchor='mt',fill='#6b543b')
colors=[('#dce7e7','#c6d9dc'),('#dfebcf','#cbd9b6'),('#e8dbcb','#d8c3ad'),('#ebe6c1','#ded6a2')]
for i,im in enumerate(preview):
    x=40+(i%2)*680; y=188+(i//2)*405
    bg,oval=colors[i]
    d.rounded_rectangle((x,y,x+663,y+389),18,fill=bg,outline='#af9a7b',width=2)
    d.text((x+332,y+15),NAMES[i],font=font('georgiab.ttf',30),anchor='mt',fill='#44342b')
    d.ellipse((x+35,y+70,x+363,y+327),fill=oval)
    def put(direction,c,wx,wy,size):
        p=cell(im,direction,c); p=p.crop(p.getbbox())
        ratio=min(size/p.width, size/p.height)
        p=p.resize((round(p.width*ratio),round(p.height*ratio)),Image.Resampling.NEAREST)
        out.alpha_composite(p,(wx-p.width//2,wy-p.height//2))
    put(1,0,x+199,y+197,303)
    for j,(direction,column,label) in enumerate([(7,0,'SW'),(2,0,'E'),(2,11,'TELL'),(2,12,'STRIKE'),(2,13,'RECOIL'),(4,0,'N')]):
        px=x+427+(j%2)*149; py=y+107+(j//2)*103
        put(direction,column,px,py,115)
        d.text((px,py+48),label,font=font('segoeui.ttf',13),anchor='mt',fill='#624a35')
    d.text((x+199,y+351),DESC[i],font=font('segoeui.ttf',17),anchor='mt',fill='#624a35')
out.convert('RGB').save(OUT/'Bellroot_Exclusive_Wave02_Actual_Sprites.png',optimize=True)
