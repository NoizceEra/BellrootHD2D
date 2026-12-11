"""Original Living World creature rigs. Uses Bellroot's toon shader, pose contract
and 8-up renderer from render_chorling_renewal.py. No external art or API.
Run Blender -b --factory-startup -P tools/render_living_world.py -- output [ids].
"""
import bpy, math, os, sys, tempfile
sys.dont_write_bytecode=True
from pathlib import Path
import numpy as np
from mathutils import Vector, Matrix
sys.path.insert(0,str(Path(__file__).resolve().parent))
import render_heroes as h
import render_enemies as e
B=h.ball; C=h.cone; R=h.rod; X=h.box; P=h.pivot
WOOD=(116,75,49); BARK=(76,50,40); LIGHT=(172,122,68); LEAF=(86,144,65); MOSS=(137,181,82); GOLD=(231,182,72); GLOW=(255,227,126); DARK=(36,28,40)
def mossbound(root):
    b=P(root,(0,0,1.15))
    B(b,(0,.08,.45),(.53,.39,.72),WOOD)
    B(b,(0,-.05,1.12),(.40,.33,.36),BARK)
    for x in (-1,1):
        B(b,(x*.27,-.19,1.21),(.24,.18,.21),LIGHT)
        B(b,(x*.15,-.335,1.15),(.075,.045,.065),GLOW,True)
        R(b,(x*.20,-.30,1.31),(x*.32,-.26,1.36),.054,BARK)
        # Irregular crown branches, capped with living moss and blossoms.
        R(b,(x*.26,.05,1.34),(x*.51,.11,1.78),.105,WOOD)
        R(b,(x*.45,.11,1.65),(x*.71,.14,1.83),.055,LIGHT)
        B(b,(x*.49,.12,1.60),(.25,.21,.13),LEAF)
        B(b,(x*.28,.02,1.46),(.25,.18,.09),MOSS)
        B(b,(x*.49,-.05,1.65),(.06,.045,.055),(241,175,158))
        # Layered bark ridges on both sides, open bell recess in chest.
        for i in range(3):
            C(b,(x*(.34+.04*i),-.23,.03+.29*i),.13,.065,.43,LIGHT if i%2==0 else WOOD,(0,x*.22,0))
        B(b,(x*.37,.08,.78),(.29,.26,.17),LEAF)
    B(b,(0,-.34,.51),(.32,.12,.35),DARK)
    C(b,(0,-.45,.54),.25,.14,.38,GOLD)
    B(b,(0,-.45,.76),(.14,.14,.11),GOLD)
    C(b,(0,-.45,.32),.30,.24,.095,(177,123,52))
    B(b,(0,-.47,.25),(.085,.085,.085),GLOW,True)
    for i in range(5):
        a=i*math.tau/5
        B(b,(.32*math.cos(a),.19+.23*math.sin(a),.94),(.14,.12,.075),MOSS)
    arms=[]
    for side in (-1,1):
        a=P(b,(side*.54,.03,.80));arms.append(a)
        B(a,(side*.14,0,-.05),(.30,.29,.27),BARK)
        B(a,(side*.14,.025,.12),(.29,.26,.12),LEAF)
        R(a,(0,0,0),(side*.30,-.02,-.53),.17,WOOD)
        B(a,(side*.33,-.05,-.58),(.23,.22,.27),LIGHT)
        for j in range(3):
            R(a,(side*.32+(j-1)*.115,-.12,-.62),(side*.37+(j-1)*.14,-.27,-.87),.065,BARK)
        B(a,(side*.34,.06,-.47),(.16,.15,.09),MOSS)
    legs=[]
    for side in (-1,1):
        a=P(root,(side*.30,.05,1.17));legs.append(a)
        R(a,(0,0,0),(side*.16,-.02,-.56),.21,BARK)
        R(a,(side*.16,-.02,-.56),(side*.12,-.10,-1.01),.17,WOOD)
        B(a,(side*.15,-.20,-1.00),(.25,.34,.17),LIGHT)
        for j in range(3):R(a,(side*.15+(j-1)*.12,-.23,-1.02),(side*.17+(j-1)*.16,-.42,-1.08),.067,BARK)
        B(a,(side*.15,.03,-.58),(.19,.14,.075),LEAF)
    return {"body":b,"arms":arms,"legs":legs,"wings":[]}

def skyglass(root):
    teal=(65,132,148);deep=(43,67,98);ice=(139,210,219);cream=(240,232,199);gold=(221,168,75)
    b=P(root,(0,0,1.05))
    B(b,(0,.12,.28),(.47,.59,.58),deep);B(b,(0,-.21,.32),(.33,.29,.44),ice)
    B(b,(0,-.24,.91),(.35,.34,.33),cream)
    C(b,(0,-.62,.80),.18,0,.39,gold,(math.pi/2,0,0))
    for s in (-1,1):
        B(b,(s*.18,-.51,.99),(.077,.049,.07),DARK,True)
        B(b,(s*.17,-.553,1.01),(.025,.02,.025),GLOW,True)
        C(b,(s*.21,-.03,1.21),.13,.01,.47,ice,(0,s*.5,0))
    wings=[]
    for s in (-1,1):
        w=P(b,(s*.40,.04,.56));wings.append(w)
        B(w,(s*.35,.05,.03),(.53,.29,.14),teal)
        for j in range(6):
            px=s*(.30+j*.17);py=.15+j*.055
            feather=B(w,(px,py,.015-j*.035),(.16,.43,.065),ice if j%2==0 else teal)
            feather.rotation_euler.z=-s*(.45+j*.10)
            C(w,(px,py+.20,.06-j*.035),.10,0,.26,cream,(math.pi/2,0,0))
        B(w,(s*.28,-.07,.13),(.24,.18,.07),gold)
    for j in range(5):
        f=B(b,((j-2)*.125,.65,-.15),(.12,.52,.085),ice if j%2==0 else teal)
        f.rotation_euler.z=(j-2)*.18
    legs=[]
    for s in (-1,1):
        a=P(root,(s*.21,-.02,1.04));legs.append(a)
        R(a,(0,0,0),(s*.035,-.01,-.68),.075,gold)
        R(a,(s*.035,-.01,-.68),(s*.05,-.09,-.89),.055,gold)
        for j in (-1,0,1):R(a,(s*.05,-.09,-.89),(s*.05+j*.13,-.32,-.97),.045,gold)
    return {"body":b,"arms":[],"legs":legs,"wings":wings}

def hollow(root):
    bronze=(155,105,71); patina=(70,141,134); ivory=(209,209,184); vio=(134,105,183); light=(174,230,220)
    b=P(root,(0,0,.85))
    # Ancient hollow bell, shattered crown and floating spectral clapper.
    C(b,(0,0,.52),.60,.37,.94,bronze)
    C(b,(0,0,.10),.73,.61,.16,patina)
    B(b,(0,0,1.05),(.37,.36,.23),bronze)
    C(b,(0,0,.78),.44,.41,.085,patina)
    for j in range(9):
        a=j*math.tau/9
        C(b,(.37*math.cos(a),.37*math.sin(a),1.25),.085,.01,.36+(j%3)*.06,ivory,(.25*math.sin(a),.25*math.cos(a),0))
        B(b,(.53*math.cos(a),.53*math.sin(a),.18),(.078,.078,.09),light,True)
    X(b,(0,-.53,.55),(.40,.055,.23),DARK)
    for s in (-1,1):
        B(b,(s*.13,-.58,.57),(.065,.035,.07),light,True)
        R(b,(s*.14,-.46,.91),(s*.31,-.55,.56),.024,DARK)
        R(b,(s*.31,-.55,.56),(s*.20,-.61,.23),.024,DARK)
    B(b,(0,-.02,-.16),(.21,.21,.30),vio,True)
    arms=[]
    for s in (-1,1):
        a=P(b,(s*.45,.03,.69));arms.append(a)
        B(a,(s*.18,0,-.06),(.27,.19,.16),patina)
        R(a,(s*.15,0,-.06),(s*.46,.02,-.43),.105,bronze)
        B(a,(s*.48,-.03,-.48),(.18,.14,.19),ivory)
        for j in range(3):C(a,(s*.48+(j-1)*.11,-.09,-.68),.055,0,.27,vio,(0,(j-1)*.22,0))
    legs=[]
    for s in (-1,1):
        a=P(root,(s*.26,.05,.72));legs.append(a)
        R(a,(0,0,0),(s*.10,.04,-.44),.13,patina)
        B(a,(s*.13,-.08,-.56),(.21,.25,.13),bronze)
        B(a,(s*.13,-.16,-.67),(.15,.16,.10),vio,True)
    return {"body":b,"arms":arms,"legs":legs,"wings":[]}

def evolved(root,kind):
    import render_chorling_renewal as cr
    rig=cr.lilychime(root) if kind=="lilychime" else e.mossbell(root)
    cr.details(kind,rig)
    b=rig["body"]
    # Transform existing identity rather than reskin a different species.
    if kind=="mossbell":
        for j in range(7):
            a=j*math.tau/7
            o=B(b,(.28*math.cos(a),.23*math.sin(a),.61),(.17,.075,.045),(119,183,83));o.rotation_euler.z=a
            B(b,(.23*math.cos(a),.20*math.sin(a),.69),(.048,.047,.045),GLOW,True)
        C(b,(0,.04,.84),.07,0,.23,GOLD)
    else:
        for j in range(7):
            a=j*math.tau/7
            o=B(b,(.36*math.cos(a),.08+.28*math.sin(a),.63),(.17,.072,.06),(248,207,222));o.rotation_euler.z=a
        B(b,(0,.03,.80),(.10,.10,.065),GLOW,True)
    return rig

BUILDERS={"mossbound_colossus":mossbound,"skyglass_roc":skyglass,"hollow_toll":hollow,
          "mossbell_crown":lambda r:evolved(r,"mossbell"),"lilychime_bloom":lambda r:evolved(r,"lilychime")}
def render(name,out):
    size=192 if name in ("mossbound_colossus","skyglass_roc","hollow_toll") else 96
    h.W=h.H=size
    sc=h.setup_scene()
    root=P(None,(0,0,.33 if name=="skyglass_roc" else (.17 if size==192 else .14)))
    fit={"mossbound_colossus":.94,"skyglass_roc":.83,"hollow_toll":1.16,"mossbell_crown":.82,"lilychime_bloom":.78}[name]
    root.scale=(fit,)*3
    rig=BUILDERS[name](root);bpy.context.view_layer.update()
    rest={o:(o.location.copy(),o.rotation_euler.copy()) for o in bpy.data.objects if o.type=="EMPTY" and o!=root}
    source=[o for o in bpy.data.objects if o.type=="MESH"]
    for o in source:o.hide_render=True
    cam=sc.camera;axes=cam.rotation_euler.to_matrix();right=axes@Vector((1,0,0));up=axes@Vector((0,1,0))
    pad=8;tile=size+2*pad;nc=4;nr=2;step=cam.data.ortho_scale*tile/size
    cam.data.ortho_scale=step*nc;sc.render.resolution_x=tile*nc;sc.render.resolution_y=tile*nr
    slots=[]
    for i in range(8):
        row,col=divmod(i,nc);shift=Matrix.Translation(right*(step*(col+.5-nc/2))+up*(step*(nr/2-row-.5)))
        clones=[]
        for o in source:
            cp=o.copy();cp.parent=None;cp.hide_render=False;sc.collection.objects.link(cp);clones.append((o,cp))
        slots.append((row,col,shift,clones))
    sheet=np.zeros((size*8,size*15,4),dtype=np.float32);frames=[(d,c) for d in range(8) for c in range(15)]
    with tempfile.TemporaryDirectory(prefix="bellroot_lw_") as td:
        tmp=str(Path(td)/"tile.png");sc.render.filepath=tmp
        for base in range(0,120,8):
            for i,(d,c) in enumerate(frames[base:base+8]):
                root.rotation_euler=(0,0,d*math.pi/4);e.pose(rig,rest,c);bpy.context.view_layer.update()
                for o,cp in slots[i][3]:cp.matrix_world=slots[i][2]@o.matrix_world
            bpy.ops.render.render(write_still=True)
            im=bpy.data.images.load(tmp,check_existing=False);raw=np.empty(tile*nc*tile*nr*4,dtype=np.float32);im.pixels.foreach_get(raw);bpy.data.images.remove(im)
            raw=raw.reshape(tile*nr,tile*nc,4)
            for i,(d,c) in enumerate(frames[base:base+8]):
                row,col=slots[i][:2];v=raw[(nr-1-row)*tile:(nr-row)*tile,col*tile:(col+1)*tile].copy()
                yy,xx=np.nonzero(v[:,:,3]>.5)
                if not len(xx) or min(xx.min(),yy.min())<=pad or xx.max()>=pad+size-1 or yy.max()>=pad+size-1:
                    raise ValueError(f"Empty/clipped {name} {d} {c}: {xx.min() if len(xx) else -1},{yy.min() if len(yy) else -1}")
                sheet[(7-d)*size:(8-d)*size,c*size:(c+1)*size]=h.outline(v[pad:pad+size,pad:pad+size])
            print("LW_RENDER",name,base+8,flush=True)
    im=bpy.data.images.new(name,size*15,size*8,alpha=True);im.pixels.foreach_set(sheet.ravel());im.filepath_raw=str(out/(name+".png"));im.file_format="PNG";im.save()
    print("LW_SHEET_PASS",name,120,flush=True)

if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:];out=Path(args[0]).resolve();out.mkdir(parents=True,exist_ok=True)
    for name in args[1:] or BUILDERS:render(name,out)
