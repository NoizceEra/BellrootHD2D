"""Bake four original Bellroot regional enemies into native sprite atlases.

Run from the project checkout with Blender:
blender --background --factory-startup --python tools/render_exclusive_wave02.py -- . art/enemies

Optional trailing IDs bake only those rigs; --quick emits sparse _test sheets.
Blender front is -Y. The camera is on -Y, so +Z turns from S to E.
Stance travel +Y cancels the actor's -Y world advance. Swing returns lifted.
"""
import bpy, math, os, sys, tempfile
from pathlib import Path
import numpy as np
from mathutils import Vector

def main_args():
    args=sys.argv[sys.argv.index('--')+1:]
    return Path(args[0]),Path(args[1]),args[2:]
REPO, DEST, options=main_args()
sys.path.insert(0,str(REPO/'tools'))
import render_heroes as h
from render_heroes import ball, rod, pivot, outline, setup_scene

def mesh(parent,vs,fs,colors,indices=None,name='carved mesh',smooth=True):
    m=bpy.data.meshes.new(name); m.from_pydata(vs,[],fs); m.update()
    o=bpy.data.objects.new(name,m); bpy.context.collection.objects.link(o); o.parent=parent
    for rgb in colors: m.materials.append(h.toon(rgb))
    for j,p in enumerate(m.polygons):
        p.use_smooth=smooth
        if indices is not None: p.material_index=indices[j]
    return o

def tube(p, chain, cols, sides=12, mode='grain'):
    vs=[]; fs=[]; mi=[]
    for i,(x,y,z,rx,rz) in enumerate(chain):
        t=(Vector(chain[min(i+1,len(chain)-1)][:3])-Vector(chain[max(i-1,0)][:3])).normalized()
        u=t.cross(Vector((0,0,1)))
        if u.length<0.08: u=Vector((1,0,0))
        else: u.normalize()
        v=u.cross(t).normalized()
        for k in range(sides):
            q=math.tau*k/sides
            f=1+.042*math.sin(k*4+i*.7)
            vs.append(Vector((x,y,z)) + (u*math.cos(q)*rx+v*math.sin(q)*rz)*f)
    for i in range(len(chain)-1):
        for k in range(sides):
            a=i*sides+k; b=i*sides+(k+1)%sides
            fs.append((a,a+sides,b+sides,b))
            if mode=='belly': mi.append(1 if k in (sides//2+1,sides//2+2,sides//2+3,sides//2+4) else (2 if k in (0,5) and i%3!=1 else 0))
            else: mi.append(1 if (k+i//2)%7==2 else (2 if (k-i//4)%9==5 else 0))
    fs.extend((tuple(range(sides)),tuple(range(len(vs)-1,len(vs)-sides-1,-1))))
    mi.extend((0,0))
    return mesh(p,vs,fs,cols,mi,name='continuous living bark')

def blade(p,a,b,width,col,dark,bulge=.09,vein=None):
    a,b=Vector(a),Vector(b); d=b-a
    u=d.cross(Vector((0,0,1)))
    if u.length<.05: u=Vector((1,0,0))
    else: u.normalize()
    m=a+d*.52; rise=Vector((0,0,bulge))
    vs=[a,m-u*width,m+rise,m+u*width,b,a+d*.27-u*width*.67,a+d*.29+u*width*.67,a+d*.73-u*width*.57,a+d*.74+u*width*.62]
    fs=[(0,5,1,2),(0,2,3,6),(2,1,7,4),(2,4,8,3)]
    fs=fs+[tuple(reversed(f)) for f in fs]
    o=mesh(p,vs,fs,[col,dark],[0,1,0,1,1,0,1,0],name='folded leaf',smooth=False)
    if vein: rod(p,a+d*.12+rise*.15,m+rise*.96,.012,vein)
    return o

def tooth(parent,a,b,r,c):
    a,b=Vector(a),Vector(b)
    o=h.cone(parent,(a+b)/2,r,.004,(b-a).length,c)
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return o

def eye(p,x,y,z,r=.065,iris=(238,167,43)):
    for s in [-1,1]:
        ball(p,(s*x,y,z),(r*1.3,r*1.2,r*1.1),(51,37,28))
        ball(p,(s*(x+r*.42),y-r*.25,z),(r*.92,r*.9,r*.82),iris,True)
        ball(p,(s*(x+r*.86),y-r*.52,z+.003),(r*.48,r*.46,r*.59),(35,24,29),True)
        ball(p,(s*(x+r*1.03),y-r*.67,z+r*.29),(r*.17,)*3,(254,236,179),True)

def legs_four(root,x,front,back,front_z,back_z,cols,width):
    legs=[]
    for y,z in [(front,front_z),(back,back_z)]:
        for s in [-1,1]:
            l=pivot(root,(s*x,y,z))
            tube(l,[(0,0,0,width,width),(s*.032,.015,-z*.30,width*.92,width*.88),(s*.055,.06,-z*.68,width*.70,width*.66),(s*.074,-.063,-z+.115,width*.70,width*.64),(s*.077,-.105,-z+.07,width*.65,width*.65)],cols)
            ball(l,(s*.075,-.11,-z+.085),(width*.76,width*.98,.091),cols[1])
            for m in (-1,0,1):
                ball(l,(s*.075+m*width*.39,-.11-width*.66,-z+.061),(width*.23,width*.30,.054),cols[2])
            legs.append(l)
    return legs




def sailwhorl(root):
    b=pivot(root,(0,0,1.10))
    ivory=(233,218,168); porcelain=(255,245,201); sky=(93,185,204); deep=(38,84,128)
    ball(b,(0,.025,.09),(.40,.39,.46),ivory)
    ball(b,(0,-.27,-.04),(.27,.19,.24),sky)
    eye(b,.18,-.397,.015,.065,(249,189,91))
    for s in (-1,1):
        chain=[]
        for i in range(46):
            t=i/45; a=t*math.tau*1.37; r=.022+.402*t
            x=s*(.424-.140*(r/.424)**1.75)
            chain.append((x,r*math.cos(a)+.026,r*math.sin(a)+.097,.018+.017*t,.017+.014*t))
        tube(b,chain,[deep,sky,porcelain],8)
        for j in range(7):
            a=.38+j*.68
            rod(b,(s*.247,.28*math.cos(a),.09+.35*math.sin(a)),(s*.205,.338*math.cos(a),.09+.423*math.sin(a)),.019,porcelain)
    rotors=[]
    for s in (-1,1):
        pin=pivot(b,(s*.28,.06,.32)); rotors.append(pin)
        ball(pin,(0,0,0),(.115,.101,.099),deep)
        for i in range(4):
            a=i*math.pi/2; x,y=.43*math.cos(a),.43*math.sin(a)
            blade(pin,(0,0,.03),(x,y,.065),.086,sky,deep,.046,porcelain)
    pennants=[]
    for i in range(5):
        x=(i-2)*.107; i2=abs(i-2)
        p=pivot(b,(x,-.29,-.17)); pennants.append(p)
        tube(p,[(0,0,0,.042,.044),(x*.22,.065,-.15,.034,.036),(x*.47,.144,-.30-i2*.013,.024,.03),(x*.60,.31,-.39,.008,.009)],[sky,deep,porcelain],8)
        blade(p,(x*.27,.11,-.233),(x*.67,.42,-.408),.080,sky,deep,.062,porcelain)
    return dict(body=b,rotors=rotors,pennants=pennants)
def willowsnap_gharial(root):
    c=[(78,99,53),(120,123,67),(49,68,51)]
    cream=(163,150,94); moss=(123,152,56); bark=(93,65,40); bone=(223,211,141); mouth=(105,54,51)
    b=pivot(root,(0,0,0))
    tube(b,[(0,-.52,.36,.19,.16),(0,-.32,.39,.36,.23),(0,.10,.405,.40,.245),(0,.48,.35,.30,.195),(0,.68,.31,.19,.14)],c,16,'belly')
    tail=pivot(b,(0,.52,.30))
    tube(tail,[(0,0,0,.20,.125),(-.021,.25,-.01,.185,.095),(-.08,.51,-.07,.13,.081),(-.18,.73,-.10,.088,.062),(-.31,.94,-.116,.04,.035),(-.47,1.12,-.106,.004,.009)],c)
    for j in range(7):
        y=-.36+j*.14
        for s in (-1,1):
            ball(b,(s*(.19+.02*math.sin(j)),y,.575-.04*abs(j-2)),(.111,.122,.069),bark)
            blade(b,(s*.19,y-.045,.631-.037*abs(j-2)),(s*(.28+.065*math.cos(j)),y+.20,.638-.035*abs(j-2)),.09,moss,c[2],.025,cream)
    for j in range(4):
        y=j*.23+.14
        blade(tail,(0,y,.071),(-.12-j*.05,y+.22,.125-j*.01),.093-j*.01,moss,c[2],.037)
    neck=pivot(b,(0,-.46,.40))
    tube(neck,[(0,.11,.013,.23,.145),(0,-.10,.017,.24,.148),(0,-.30,-.012,.168,.102),(0,-.58,-.027,.101,.078),(0,-.92,-.040,.077,.056),(0,-1.02,-.047,.085,.054)],c,14,'belly')
    eye(neck,.172,-.153,.115,.075,(241,191,72))
    jaw=pivot(neck,(0,-.13,-.054))
    tube(jaw,[(0,.019,-.012,.195,.059),(0,-.27,-.019,.115,.049),(0,-.57,-.027,.083,.04),(0,-.86,-.028,.079,.035)],[cream,mouth,c[2]],12)
    for i in range(9):
        y=-.267-i*.077; w=.155-i*.009
        for s in (-1,1):
            tooth(neck,(s*w,y,-.064),(s*(w-.008),y-.015,-.118),.018,bone)
            if i%2!=0: tooth(jaw,(s*(w-.018),y+.12,.012),(s*(w-.016),y+.13,.056),.014,bone)
    for i in range(5):
        s=(-1,1)[i%2]; y=i*.155-.37
        blade(b,(s*.16,y,.59),(s*(.36+i*.018),y+.35,.66-i*.04),.046,moss,c[1],.045)
    legs=legs_four(root,.253,-.266,.39,.305,.288,c,.113)
    wake=[]
    for side in (-1,1):
        for i in range(3):
            w=pivot(root,(side*(.40+i*.070),.10+i*.19,.057))
            blade(w,(-side*.10,-.155,0),(side*.10,.25,0),.035,(125,181,151),(69,122,110),.014)
            wake.append(w)
    return dict(body=b,head=neck,jaw=jaw,tail=tail,legs=legs,wake=wake,feet=[(s*.077,-.105,-z+.07) for z in (.305,.288) for s in (-1,1)])
def spoutling_gargoyle(root):
    pat=[(71,125,110),(111,154,130),(52,77,74)]
    stone=(155,143,122); shadow=(98,91,82); brass=(162,108,65); gold=(231,182,111)
    b=pivot(root,(0,0,0)); quads=legs_four(root,.255,-.30,.345,.40,.425,pat,.124)
    ball(b,(0,.13,.47),(.43,.46,.34),pat[0])
    ball(b,(0,.17,.56),(.455,.43,.181),stone)
    for j in range(11):
        a=j*math.tau/11
        ball(b,(.418*math.cos(a),.15+.382*math.sin(a),.553),(.076,.069,.056),shadow)
    h=pivot(b,(0,-.29,.49))
    ball(h,(0,-.09,.0),(.353,.29,.194),pat[0])
    ball(h,(0,-.186,-.084),(.292,.22,.092),pat[2])
    ball(h,(0,-.255,-.068),(.174,.119,.083),brass)
    for s in (-1,1):
        x=s*.237
        ball(h,(x,-.105,.123),(.141,.147,.149),pat[1])
        ball(h,(x,-.223,.131),(.101,.061,.073),shadow)
        ball(h,(x,-.269,.125),(.068,.033,.056),gold,True)
        ball(h,(x-s*.009,-.295,.127),(.034,.021,.032),(38,48,44),True)
        ball(h,(s*.084,-.344,-.058),(.073,.025,.057),shadow)
    fins=[]
    for i,y in enumerate((-.181,.114,.381)):
        p=pivot(b,(0,y,.68)); fins.append(p)
        height=.37-i*.037
        a=[(-.085,-.03,0),(.085,-.03,0),(.061,.082,height*.63),(0,.225,height*.98),(-.061,.082,height*.63),(0,.28,.031)]
        f=[(0,1,2,4),(4,2,3),(4,3,5,0),(2,1,5,3),(1,0,5)]
        mesh(p,a,f,[pat[0],pat[1],brass],[0,1,2,2,0],name='cast copper crested fin',smooth=False)
        rod(p,(0,.214,height*.88),(0,.277,.043),.026,stone)
    for s in (-1,1):
        for i in range(3):
            y=.03+i*.12
            rod(b,(s*.39,y,.485),(s*.421,y+.05,.42),.029,brass)
    return dict(body=b,head=h,fins=fins,legs=quads,feet=[(s*.077,-.105,-z+.07) for z in (.40,.425) for s in (-1,1)])
def rushclaw_grazer(root):
    c=[(113,132,55),(180,165,78),(72,95,51)]
    straw=(208,192,93); lime=(172,208,78); shade=(79,126,61); copper=(161,109,65); cream=(225,202,122)
    b=pivot(root,(0,0,0))
    tube(b,[(0,-.59,1.01,.32,.33),(0,-.39,1.12,.42,.42),(0,.10,1.20,.51,.58),(0,.66,1.17,.47,.46),(0,1.02,1.03,.27,.24)],c,16,'belly')
    t=pivot(b,(0,.86,1.10))
    tube(t,[(0,0,0,.265,.23),(.12,.39,-.095,.22,.16),(.31,.68,-.111,.15,.099),(.58,.90,-.051,.084,.062),(.83,.98,.15,.015,.017)],c)
    h=pivot(b,(0,-.51,1.12))
    tube(h,[(0,.15,-.05,.22,.238),(0,-.14,.065,.276,.248),(0,-.47,.12,.31,.24),(0,-.78,.085,.261,.158),(0,-.854,.059,.203,.128)],c,14,'belly')
    ball(h,(0,-.79,.005),(.237,.164,.129),copper)
    eye(h,.233,-.53,.193,.094,(247,179,78))
    for s in (-1,1):
        blade(h,(s*.11,-.28,.24),(s*.25,.19,.63),.119,lime,shade,.090,straw)
    legs=legs_four(root,.34,-.42,.553,.73,.91,c,.178)
    cl=pivot(b,(.36,-.35,1.15))
    tube(cl,[(0,0,0,.146,.154),(.16,-.11,-.235,.142,.123),(.27,-.27,-.45,.112,.111),(.29,-.48,-.46,.10,.09)],c)
    rake=pivot(cl,(.29,-.45,-.476))
    ball(rake,(.08,-.106,0),(.279,.158,.098),shade)
    for i in range(6):
        x=-.159+i*.103; end=(x*1.40,-.576+.049*abs(i-2),-.075-.02*abs(i-2))
        blade(rake,(x,-.078,.035),end,.078,lime,shade,.12,straw)
    crest=pivot(b,(0,0,0))
    for i in range(23):
        y=-.55+(i%10)*.18; s=(-1,1)[i%2]; x=s*(.14+.092*(i//10))
        z=1.52+.21*math.sin((y+.48)*1.89)-abs(x)*.12
        blade(crest,(x,y,z),(x+s*(.13+.09*math.sin(i)),y+.32+.18*math.cos(i*.57),z+.27+.16*math.sin(i*1.14)),.059+(i%3)*.012,(lime,straw,c[0])[i%3],shade,.081,cream if i%4==0 else None)
    return dict(body=b,head=h,tail=t,cl=cl,rake=rake,crest=crest,legs=legs,feet=[(s*.077,-.105,-z+.07) for z in (.73,.91) for s in (-1,1)])
BUILD={f.__name__:f for f in (sailwhorl,willowsnap_gharial,spoutling_gargoyle,rushclaw_grazer)}
PIX=dict.fromkeys(BUILD,128)
PAD=dict.fromkeys(BUILD,23)
SCALE={'sailwhorl':3.58,'willowsnap_gharial':4.18,'spoutling_gargoyle':2.6,'rushclaw_grazer':4.68}
def pose(name,r,rest,col):
    for o,(loc,rot,scale) in rest.items(): o.location,o.rotation_euler,o.scale=loc,rot,scale
    b=r['body']; a=col*math.tau/(6 if 4<=col<10 else 4); k=col-10
    if 4<=col<10 and 'legs' in r:
        amplitude={'willowsnap_gharial':.24,'spoutling_gargoyle':.20,'rushclaw_grazer':.39}[name]
        for i,l in enumerate(r['legs']):
            phase=(col-4+(0,3,3,0)[i])%6
            dy=(-.50,-1/6,1/6,.50,1/6,-1/6)[phase]*amplitude
            dz=(0,0,0,0,.104,.104)[phase]
            foot=Vector(r['feet'][i]); loc,rot,_=rest[l]
            l.rotation_euler.x+=dy/abs(foot.z)*.37
            delta=rot.to_matrix()@foot-l.rotation_euler.to_matrix()@foot
            l.location+=Vector((delta.x,dy+delta.y,dz+delta.z))
            actual=l.location+l.rotation_euler.to_matrix()@foot-loc-rot.to_matrix()@foot
            assert abs(actual.y-dy)<1e-5 and abs(actual.z-dz)<1e-5
        b.location.z+=abs(math.sin(a))*.035; b.rotation_euler.y+=math.sin(a)*.039
    if name=='willowsnap_gharial':
        for i,p in enumerate(r['wake']):
            if 4<=col<10:
                w=(col-4+i*2)%6
                p.location.y+=w*.032
                p.scale=(.55+w*.10,.44+w*.13,1)
            else:
                p.scale=(0,0,0)
    if name=='sailwhorl':
        for i,p in enumerate(r['rotors']): p.rotation_euler.z+=(.33*col if col<10 else .51*col)*(-1,1)[i]
        if col<10:
            b.location.z+=.072*math.sin(a); b.rotation_euler.y+=.106*math.sin(a)
            if col>=4: b.rotation_euler.x-=.21
            for i,p in enumerate(r['pennants']):
                p.rotation_euler.x+=.25*math.sin(a-i*.57)+(.24 if col>=4 else 0)
                p.rotation_euler.z+=.15*math.cos(a-i*.61)
        elif col<14:
            b.location.z+=(.10,.22,-.37,-.13)[k]; b.rotation_euler.x+=(.19,.29,-.53,-.16)[k]
            b.location.y+=(.05,.10,-.15,-.025)[k]; b.rotation_euler.y+=(.065,-.08,.05,.15)[k]
            for i,p in enumerate(r['pennants']): p.rotation_euler.x+=(-.47,-.53,.62,.19)[k]+i*.019
        else:
            b.location.z-=.27; b.rotation_euler.y+=.43
    elif col<10:
        if name=='willowsnap_gharial':
            r['tail'].rotation_euler.z+=.21*math.sin(a); r['jaw'].rotation_euler.x-=.046+.045*math.sin(a)
            r['head'].rotation_euler.z+=.075*math.sin(a)
        elif name=='spoutling_gargoyle':
            r['head'].rotation_euler.x+=.09*math.sin(a)
            for i,p in enumerate(r['fins']): p.rotation_euler.x+=(-.38 if col<4 else -.44)+.07*math.sin(a-i*.8)
        else:
            r['tail'].rotation_euler.z+=.23*math.sin(a); r['cl'].rotation_euler.x+=.21*math.sin(a)
            r['crest'].rotation_euler.y+=.10*math.sin(a+.7); r['head'].rotation_euler.x+=.071*math.sin(a)
    elif col<14:
        if name=='willowsnap_gharial':
            r['jaw'].rotation_euler.x+=(.32,.44,.009,.075)[k]
            r['head'].rotation_euler.x+=(.085,.13,-.12,.10)[k]
            r['tail'].rotation_euler.z+=(-.12,-.32,.26,-.16)[k]
            b.location.y+=(.046,.188,-.155,-.02)[k]
        elif name=='spoutling_gargoyle':
            for i,p in enumerate(r['fins']):
                p.rotation_euler.x+=(.17,.43,.61,-.85)[k]-i*.05
                p.location.z+=(.015,.081,.105,-.14)[k]
            b.location.z+=(.026,.103,.095,-.14)[k]; b.rotation_euler.x+=(.08,.14,-.11,-.065)[k]
            r['head'].rotation_euler.x+=(-.09,-.17,.27,-.08)[k]
        else:
            b.rotation_euler.y+=(.055,.199,-.12,.045)[k]; b.location.y+=(.017,.102,-.07,-.02)[k]
            r['head'].rotation_euler.x+=(-.073,-.18,.19,-.09)[k]
            r['cl'].rotation_euler.x+=(-.34,-.61,.49,.22)[k]
            r['cl'].rotation_euler.z+=(.17,.27,-.14,.06)[k]
            r['rake'].rotation_euler.x+=(-.19,-.29,.46,.11)[k]
            r['crest'].rotation_euler.y+=(-.08,-.19,.16,-.11)[k]
    else:
        b.rotation_euler.y+=.17; b.location.z-=.068
        if 'head' in r: r['head'].rotation_euler.z-=.16

def render(name,quick=False):
    h.W=h.H=96
    scene=setup_scene(); pix=PIX[name]
    scene.render.resolution_x=scene.render.resolution_y=pix
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG'; scene.render.image_settings.color_depth='8'
    if hasattr(scene.eevee,'taa_render_samples'): scene.eevee.taa_render_samples=1
    scene.camera.data.ortho_scale=SCALE[name]
    new_center=Vector((0,0,(.5-PAD[name]/pix)*SCALE[name]/math.cos(math.radians(24))))
    scene.camera.location=new_center+Vector((0,-math.cos(math.radians(24)),math.sin(math.radians(24))))*13
    root=pivot(None,(0,0,0)); r=BUILD[name](root)
    rest={o:(o.location.copy(),o.rotation_euler.copy(),o.scale.copy()) for o in bpy.data.objects if o.type=='EMPTY' and o!=root}
    sheet=np.zeros((pix*8,pix*15,4),dtype=np.float32)
    DEST.mkdir(parents=True,exist_ok=True)
    tmp=Path(tempfile.gettempdir())/f'_tmp_{name}_{os.getpid()}.png'
    scene.render.filepath=str(tmp)
    dirs=range(8) if not quick else [0,1,2,4]
    cols=range(15) if not quick else [0,6,11,12,14]
    if edit := next((opt for opt in options if opt.startswith('--columns=')), None):
        cols = [int(c) for c in edit.split('=', 1)[1].split(',')]
    for d in dirs:
        root.rotation_euler.z=d*math.pi/4
        for c in cols:
            pose(name,r,rest,c)
            bpy.ops.render.render(write_still=True)
            img=bpy.data.images.load(str(tmp),check_existing=False)
            px=np.empty(pix*pix*4,dtype=np.float32)
            img.pixels.foreach_get(px); bpy.data.images.remove(img)
            yy=(7-d)*pix
            sheet[yy:yy+pix,c*pix:(c+1)*pix]=outline(px.reshape(pix,pix,4))
        print(f'BAKED {name} facing {d+1}/8',flush=True)
    out=bpy.data.images.new(name,pix*15,pix*8,alpha=True)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw=str(DEST/(name+('_test' if quick else '')+'.png'))
    out.file_format='PNG'; out.save()
    tmp.unlink(missing_ok=True)
    print(f'SHEET {name}',flush=True)

if __name__=='__main__':
    picked=[x for x in options if x in BUILD]
    for n in picked or BUILD: render(n,'--quick' in options)
