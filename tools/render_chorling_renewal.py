"""Upgrade all eight companions on their original animated creature rig.
Render eight registered frames per batch, in an isolated folder."""
import bpy, sys, os, math, tempfile
from pathlib import Path
import numpy as np
from mathutils import Vector,Matrix
sys.path.insert(0,str(Path(__file__).resolve().parent))
import render_enemies as e
import render_heroes as h
IDS=("drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime")
def lilychime(root):
    # A fresh water-lily silhouette on the compatible Chorling body rig.
    b,rig=e._chorling(root,(114,187,151),(225,242,181),(48,119,104))
    for j in range(7):
        a=j*math.tau/7
        petal=h.ball(b,(.23*math.cos(a),.04+.22*math.sin(a),.57),(.15,.08,.105),(240,170,191))
        petal.rotation_euler.z=a
    h.ball(b,(0,.04,.65),(.11,.10,.075),(248,219,108),True)
    for x in (-1,1):
        wing=h.pivot(b,(x*.29,.035,.27))
        leaf=h.ball(wing,(x*.16,.015,.075),(.20,.055,.13),(73,151,101))
        leaf.rotation_euler.y=x*.35
        h.rod(wing,(x*.04,-.025,.07),(x*.25,-.025,.12),.015,(199,232,150))
        rig["wings"].append(wing)
    return rig
FEN_ART={"fen_rainwick":"rainwick","fen_echoburl":"echoburl","fen_lanternsnail":"lanternsnail"}
def fen_creature(id,root):
    kind=FEN_ART[id]
    fit=.82 if kind=="lanternsnail" else .78
    root.scale=(fit,fit,fit)
    root.location.z={"rainwick":.41,"echoburl":.44,"lanternsnail":.25}[kind]
    rig=e.KINDS[kind](root)
    b=rig["body"]
    ball,cone,rod=h.ball,h.cone,h.rod
    if kind=="rainwick":
        crown=rig["arms"][-1]
        for j in range(6):
            a=j*math.tau/6
            leaf=ball(crown,(.29*math.cos(a),.08+.22*math.sin(a),.13),(.14,.065,.04),(225,171,193))
            leaf.rotation_euler.z=a
        ball(crown,(0,.05,.16),(.10,.10,.065),(249,222,112),True)
        for side in (-1,1):
            ball(b,(side*.26,-.12,.22),(.065,.06,.07),(133,214,194),True)
    elif kind=="echoburl":
        for side in (-1,1):
            for j in range(3):
                leaf=ball(b,(side*(.24+.038*j),.18,.44+.10*j),(.14,.06,.04),(117,185,116))
                leaf.rotation_euler.y=side*.42
            ball(b,(side*.20,-.40,.33),(.047,.035,.07),(247,210,121),True)
        for j in range(3):
            ball(b,(.1*(j-1),.26,.58),(.085,.075,.05),(235,169,199))
    elif kind=="lanternsnail":
        for j in range(6):
            a=j*math.tau/6
            leaf=ball(b,(.24*math.cos(a),.21+.24*math.sin(a),.80),(.12,.06,.055),(137,190,127))
            leaf.rotation_euler.z=a
        ball(b,(0,.21,.91),(.12,.10,.085),(231,161,192))
        ball(b,(0,.21,.97),(.052,.045,.038),(251,220,111),True)
    return rig
def details(id,r):
    b=r["body"]
    gold=(228,177,82); cream=(250,236,188); dark=(63,49,56)
    ball,cone,rod=h.ball,h.cone,h.rod
    # A tiny chest chime ties each companion to the Tree's song.
    c=(155,205,232) if id=="drizzlet" else gold
    cone(b,(0,-.32,.13),.073,.045,.105,c)
    ball(b,(0,-.33,.065),(.032,.032,.03),cream,True)
    if id=="drizzlet":
        for x in (-1,1):
            for j in range(3):
                ball(b,(x*(.15+.057*j),.04,.49-j*.045),(.055,.11,.065),(99,195,232))
        ball(b,(0,.10,.66),(.07,.065,.08),(194,242,255),True)
    elif id=="puffernote":
        for j in range(5):
            a=j*math.tau/5
            ball(b,(.22*math.cos(a),.20*math.sin(a),.53),(.10,.09,.08),cream)
        for w in r["wings"]:
            ball(w,(0,0,.10),(.09,.04,.07),(188,246,210))
    elif id=="mossbell":
        for j in range(5):
            a=j*math.tau/5
            leaf=ball(b,(.21*math.cos(a),.19*math.sin(a),.48),(.12,.065,.05),(100,153,69))
            leaf.rotation_euler.z=a
        for x in (-.13,.13):
            ball(b,(x,-.08,.71),(.055,.055,.045),(255,211,106),True)
    elif id=="hushcap":
        for j in range(8):
            a=j*math.tau/8
            ball(b,(.33*math.cos(a),.29*math.sin(a),.60),(.045,.045,.025),(232,200,255),True)
        for x in (-1,1):rod(b,(x*.21,-.18,.48),(x*.29,-.22,.40),.022,(157,118,211))
    elif id=="cindersong":
        for x in (-1,1):
            for j in range(3):
                cone(b,(x*(.20+.04*j),.06,.37+.04*j),.065,.008,.15,(246,165,65),(0,x*.6,0))
        ball(b,(0,-.23,.43),(.062,.035,.07),(255,217,104),True)
    elif id=="knockroot":
        for x in (-1,1):
            for z in (.18,.31,.44):
                rod(b,(x*.24,-.05,z),(x*.29,.10,z+.03),.032,(110,72,44))
            ball(b,(x*.25,.07,.62),(.09,.07,.055),(148,190,77))
    elif id=="thundersnoot":
        for x in (-1,1):
            ball(b,(x*.25,-.11,.39),(.075,.045,.075),(255,241,150),True)
            rod(b,(x*.22,.06,.47),(x*.31,.06,.58),.035,(236,193,65))
    elif id=="glimmermoth":
        for w in r["wings"]:
            for z in (.06,.18):
                ball(w,(.0,-.035,z),(.065,.025,.055),(255,225,146),True)
        for x in (-1,1):
            ball(b,(x*.17,.03,.49),(.12,.10,.08),(229,199,250))
def render(id,out):
    h.W=h.H=96
    sc=h.setup_scene();root=h.pivot(None,(0,0,0));rig=lilychime(root) if id=="lilychime" else (fen_creature(id,root) if id in FEN_ART else e.KINDS[id](root))
    if id not in FEN_ART:details(id,rig)
    bpy.context.view_layer.update()
    rest={o:(o.location.copy(),o.rotation_euler.copy()) for o in bpy.data.objects if o.type=="EMPTY" and o!=root}
    source=[o for o in bpy.data.objects if o.type=="MESH"]
    for o in source:o.hide_render=True
    cam=sc.camera;axes=cam.rotation_euler.to_matrix();right=axes@Vector((1,0,0));up=axes@Vector((0,1,0))
    size=96;pad=5;tile=size+2*pad;nc=4;nr=2;step=cam.data.ortho_scale*tile/size
    cam.data.ortho_scale=step*nc;sc.render.resolution_x=tile*nc;sc.render.resolution_y=tile*nr
    slots=[]
    for i in range(8):
        row,col=divmod(i,nc)
        shift=Matrix.Translation(right*(step*(col+.5-nc/2))+up*(step*(nr/2-row-.5)))
        clones=[]
        for o in source:
            cp=o.copy();cp.parent=None;cp.hide_render=False;sc.collection.objects.link(cp);clones.append((o,cp))
        slots.append((row,col,shift,clones))
    sheet=np.zeros((size*8,size*15,4),dtype=np.float32);frames=[(d,c) for d in range(8) for c in range(15)]
    with tempfile.TemporaryDirectory(prefix="chorling_") as td:
        tmp=str(Path(td)/"tile.png");sc.render.filepath=tmp
        for base in range(0,120,8):
            for i,(d,c) in enumerate(frames[base:base+8]):
                root.rotation_euler=(0,0,d*math.pi/4);e.pose(rig,rest,c);bpy.context.view_layer.update()
                for o,cp in slots[i][3]:cp.matrix_world=slots[i][2]@o.matrix_world
            bpy.ops.render.render(write_still=True)
            im=bpy.data.images.load(tmp,check_existing=False)
            raw=np.empty(tile*nc*tile*nr*4,dtype=np.float32);im.pixels.foreach_get(raw);bpy.data.images.remove(im)
            raw=raw.reshape(tile*nr,tile*nc,4)
            for i,(d,c) in enumerate(frames[base:base+8]):
                row,col=slots[i][:2];v=raw[(nr-1-row)*tile:(nr-row)*tile,col*tile:(col+1)*tile].copy()
                yy,xx=np.nonzero(v[:,:,3]>.5)
                if not len(xx) or min(xx.min(),yy.min())<pad or xx.max()>=pad+size or yy.max()>=pad+size:
                    raise ValueError(f"Empty/clipped {id} {d} {c}")
                sheet[(7-d)*size:(8-d)*size,c*size:(c+1)*size]=h.outline(v[pad:pad+size,pad:pad+size])
    img=bpy.data.images.new("chorling",size*15,size*8,alpha=True);img.pixels.foreach_set(sheet.ravel());img.filepath_raw=str(out/(id+".png"));img.file_format="PNG";img.save()
    print("CHORLING_RENDER_OK",id,120,flush=True)
if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:]
    out=Path(args[0]).resolve();out.mkdir(parents=True,exist_ok=True)
    for id in args[1:] or IDS:render(id,out)
