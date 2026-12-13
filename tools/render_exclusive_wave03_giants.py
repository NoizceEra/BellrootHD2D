"""Bake two original Bellroot regional giants into native sprite atlases.

Run from the project checkout with Blender:
blender --background --factory-startup --python tools/render_exclusive_wave03_giants.py -- . art/enemies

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





def fossilfern_titan(root):
    basalt=[(80,100,105),(124,132,126),(48,68,76)]
    flint=(141,153,138); dark=(49,68,70); moss=(120,160,77); lime=(185,228,91); gleam=(233,255,143)
    body=pivot(root,(0,0,0))
    tube(body,[(0,-.70,1.02,.30,.31),(0,-.47,1.20,.42,.48),(0,-.04,1.40,.53,.56),(0,.53,1.32,.53,.49),(0,.91,1.15,.40,.35),(0,1.13,1.03,.23,.20)],basalt,16,'belly')
    head=pivot(body,(0,-.62,1.08))
    tube(head,[(0,.08,.08,.215,.248),(0,-.22,.024,.236,.206),(0,-.52,-.053,.24,.151),(0,-.77,-.087,.226,.111),(0,-.86,-.09,.168,.081)],basalt,14,'belly')
    ball(head,(0,-.72,-.17),(.196,.146,.092),dark)
    eye(head,.183,-.486,.052,.078,(217,234,91))
    for side in (-1,1):
        blade(head,(side*.082,-.34,.171),(side*.22,-.05,.31),.11,moss,basalt[2],.06)
        for i in range(4):
            ball(body,(side*(.455+.036*math.sin(i)),-.38+i*.32,1.34+.07*math.sin(i)),(.081,.128,.051),flint)
    tail=pivot(body,(0,.90,1.13))
    tube(tail,[(0,0,0,.251,.18),(.06,.38,-.069,.177,.12),(.19,.75,-.08,.125,.082),(.44,1.06,-.01,.071,.06),(.71,1.27,.11,.014,.017)],basalt)
    for i in range(4):
        s=(-1,1)[i%2]; j=i//2
        tooth(tail,(.19+j*.15+s*.055,.75+j*.19,-.017+j*.04),(.22+j*.16+s*.22,.85+j*.19,.225+j*.07),.086,flint)
    plates=[]; lights=[]
    for side in (-1,1):
        for i in range(5):
            y=-.53+i*.317+(side+1)*.076
            z=1.49+.30*math.sin(i*math.pi/5)
            h=(.56,.72,.79,.69,.47)[i]
            p=pivot(body,(side*(.187+.026*math.sin(i)),y,z)); plates.append(p)
            v=[]
            for t in (-1,1):
                x=t*.045
                v.extend([(x,-.242,0),(x,-.228,h*.29),(x,-.139,h*.70),(x+side*.056,.012,h),(x+side*.032,.227,h*.59),(x,.253,h*.19),(x,.144,-.04)])
            f=[tuple(range(6,-1,-1)),tuple(range(7,14))]+[(j,(j+1)%7,(j+1)%7+7,j+7) for j in range(7)]
            mesh(p,v,f,[basalt[0],basalt[2],flint],[0,0,1,1,2,2,1,1,2],name='chipped fossil plates',smooth=False)
            x=side*.054
            rod(p,(x,-.095,h*.11),(x+side*.036,.028,h*.83),.018,moss)
            for j in range(4):
                t=j/4
                z0=h*(.22+.118*j); y0=-.073+.031*j
                for s in (-1,1):
                    end=(x+side*.011,y0+s*(.083-.032*t),z0+h*(.08+.03*t))
                    rod(p,(x+side*.010,y0,z0),end,.013 if j<2 else .011,moss)
                    ball(p,end,(.015,.016,.015),lime)
            l=pivot(p,(0,0,0)); lights.append(l)
            rod(l,(x+side*.008,-.105,h*.097),(x+side*.047,.026,h*.844),.018,gleam)
            for j in range(3):
                z0=h*(.23+.151*j); y0=-.066+.026*j
                for t in (-1,1): rod(l,(x+side*.018,y0,z0),(x+side*.021,y0+t*(.096-.011*j),z0+h*.103),.013,gleam)
    legs=legs_four(root,.35,-.45,.63,.787,1.03,basalt,.185)
    for i,l in enumerate(legs):
        s=(-1,1)[i%2]; z=(.787,1.03)[i//2]
        for j in range(3): ball(l,(s*.069,-.101-j*.035,-z*(.36+j*.18)),(.115,.085,.073),flint)
    weakness=pivot(legs[3],(.095,.0,-.26))
    ball(weakness,(.09,-.015,-.035),(.072,.116,.139),dark)
    rod(weakness,(.145,-.101,-.09),(.151,.065,.058),.035,lime)
    rod(weakness,(.148,-.063,-.07),(.153,.019,.026),.017,gleam)
    return dict(body=body,head=head,tail=tail,plates=plates,lights=lights,legs=legs,weakness=weakness,
                feet=[(s*.077,-.105,-z+.07) for z in (.787,1.03) for s in (-1,1)])
def thistlebeard_bison(root):
    wool=[(93,65,75),(133,91,91),(58,48,69)]
    indigo=(64,58,89); dusty=(107,91,120); cream=(209,179,137); nose=(83,56,62)
    violet=(150,104,168); lilac=(210,164,223); deep=(113,75,146); grass=(102,132,107)
    body=pivot(root,(0,0,0))
    tube(body,[(0,-.77,1.29,.31,.33),(0,-.53,1.36,.52,.62),(0,-.15,1.31,.55,.52),(0,.27,1.19,.44,.403),(0,.64,1.13,.44,.38),(0,.91,1.10,.26,.224)],wool,16,'belly')
    ball(body,(0,-.39,1.50),(.55,.52,.44),indigo)
    flare=[]
    def tufts(p, arrays):
        for i,(x,y,z,w,h) in enumerate(arrays):
            k=(-1,1)[i%2]
            tooth(p,(x,y,z),(x+k*w*.45,y+.06,z-h),w,(indigo,dusty,wool[2],wool[0])[i%4])
    for s in (-1,1):
        p=pivot(body,(s*.10,-.28,1.43)); flare.append(p)
        tufts(p,[(s*(.28+.12*math.cos(i*.69)),.052*i-.46,.35-.041*i,.087+(i%3)*.021,.23+(i%3)*.061) for i in range(16)])
        tufts(p,[(s*(.35+.06*math.sin(i*.73)),.065*i-.42,.035-.027*i,.092+(i%3)*.022,.21+(i%4)*.039) for i in range(12)])
    head=pivot(body,(0,-.70,1.31))
    ball(head,(0,-.088,.06),(.381,.313,.317),indigo)
    ball(head,(0,-.273,-.175),(.321,.222,.142),wool[1])
    ball(head,(0,-.444,-.157),(.252,.093,.089),nose)
    for s in (-1,1):
        ball(head,(s*.106,-.523,-.139),(.057,.025,.036),wool[2])
        blade(head,(s*.278,-.02,.116),(s*.543,.105,.234),.083,wool[0],indigo,.045)
        tube(head,[(s*.286,-.078,.172,.115,.107),(s*.405,-.043,.228,.089,.087),(s*.517,.032,.308,.064,.065),(s*.559,.066,.443,.035,.041),(s*.535,.084,.548,.007,.009)],[cream,(171,135,104),(234,201,158)],11)
    eye(head,.270,-.296,.043,.067,(237,168,95))
    beard=pivot(head,(0,-.157,-.18))
    tufts(beard,[(s*(.052+.045*i),-.21+.04*i,.04-i*.014,.123-i*.012,.32-i*.026) for s in (-1,1) for i in range(5)])
    tufts(head,[(x,-.202+.06*math.cos(i),.263+.026*math.sin(i),.079+(i%3)*.016,.17+(i%4)*.024) for i,x in enumerate((-.245,-.162,-.082,0,.077,.158,.241))])
    tail=pivot(body,(0,.82,1.28))
    tube(tail,[(0,0,0,.06,.054),(.062,.17,-.03,.055,.05),(.131,.34,-.102,.042,.04),(.21,.44,-.185,.025,.03)],wool,8)
    ball(tail,(.229,.455,-.231),(.082,.089,.139),indigo)
    tufts(tail,[(.223+j*.036,.438,-.205,.047,.15) for j in (-1,0,1)])
    buds=[]
    for i,(x,y,z) in enumerate([(-.21,-.44,1.89),(.12,-.26,1.98),(.30,-.05,1.83),(-.42,-.08,1.66),(.41,.09,1.66),(-.23,.25,1.71),(.29,.34,1.58),(-.18,-.67,1.71)]):
        p=pivot(body,(x,y,z)); buds.append(p)
        ball(p,(0,0,.026),(.065,.066,.069),grass)
        ball(p,(0,0,.083),(.070,.069,.085),deep)
        for j in range(7):
            a=j*math.tau/7; u,v=math.cos(a),math.sin(a)
            tooth(p,(u*.035,v*.036,.069),(u*.100,v*.100,.146+j%2*.025),.031,lilac if (i+j)%3 else violet)
        ball(p,(0,0,.156),(.039,.042,.037),lilac)
    legs=legs_four(root,.32,-.49,.57,.865,.894,wool,.152)
    for i,l in enumerate(legs):
        z=(.865,.894)[i//2]; s=(-1,1)[i%2]
        ball(l,(s*.074,-.108,-z+.07),(.133,.147,.078),wool[2])
        rod(l,(s*.082,-.234,-z+.054),(s*.082,-.258,-z+.098),.011,dusty)
        if i<2: tufts(l,[(s*.026,.03,-.14,.13,.29),(s*.11,.06,-.17,.10,.32)])
    return dict(body=body,head=head,tail=tail,legs=legs,flare=flare,buds=buds,beard=beard,
                feet=[(s*.077,-.105,-z+.07) for z in (.865,.894) for s in (-1,1)])
BUILD={f.__name__:f for f in (fossilfern_titan,thistlebeard_bison)}
PIX=dict.fromkeys(BUILD,128)
PAD=dict.fromkeys(BUILD,23)
SCALE={'fossilfern_titan':4.95,'thistlebeard_bison':4.00}
def grounded_leg(l,rest,foot,dy,dz):
    loc,rot,_=rest[l]; foot=Vector(foot)
    l.rotation_euler.x+=dy/abs(foot.z)*.41
    correction=rot.to_matrix()@foot-l.rotation_euler.to_matrix()@foot
    l.location+=Vector((correction.x,dy+correction.y,dz+correction.z))
    actual=l.location+l.rotation_euler.to_matrix()@foot-loc-rot.to_matrix()@foot
    assert abs(actual.y-dy)<1e-5 and abs(actual.z-dz)<1e-5
def pose(name,r,rest,col):
    for o,(loc,rot,scale) in rest.items(): o.location,o.rotation_euler,o.scale=loc,rot,scale
    b=r['body']; a=(col-4)*math.tau/6 if 4<=col<10 else col*math.tau/4; k=col-10
    if 4<=col<10:
        amplitude=.41 if name=='fossilfern_titan' else .36
        for i,l in enumerate(r['legs']):
            phase=(col-4+(0,3,3,0)[i])%6
            grounded_leg(l,rest,r['feet'][i],(-.50,-1/6,1/6,.50,1/6,-1/6)[phase]*amplitude,(0,0,0,0,.13,.13)[phase])
        b.location.z+=abs(math.sin(a))*.035; b.rotation_euler.y+=math.sin(a)*.035
    if name=='fossilfern_titan':
        for i,p in enumerate(r['lights']):
            p.scale=(1,1,1) if col in (11,12) and (col==11 or i%2==0) else (0,0,0)
        r['weakness'].scale=(1,1,1) if col in (12,13,14) else (0,0,0)
        if col<10:
            r['tail'].rotation_euler.z+=.14*math.sin(a)
            r['head'].rotation_euler.x+=.088*math.sin(a+.26)
            for i,p in enumerate(r['plates']): p.rotation_euler.x+=.045*math.sin(a-i*.36)
        elif col<14:
            b.location.z+=(.03,.125,-.084,-.11)[k]
            b.rotation_euler.x+=(.03,.092,-.08,-.08)[k]; b.rotation_euler.y+=(.044,.13,-.16,-.21)[k]
            r['head'].rotation_euler.x+=(.078,.145,-.21,-.145)[k]
            r['tail'].rotation_euler.z+=(.10,-.18,.24,.38)[k]
            if col in (12,13): r['tail'].scale=(1,.83,1)
            for i,p in enumerate(r['plates']):
                p.rotation_euler.y+=(-1 if i<5 else 1)*(.057,.165,.22,.086)[k]
                p.rotation_euler.x+=(.08,.158,-.11,-.059)[k]
            if col in (12,13): grounded_leg(r['legs'][3],rest,r['feet'][3],(.14 if col==12 else .28),(.16 if col==12 else .09))
        else:
            b.location.z-=.11; b.rotation_euler.y-=.23
            r['head'].rotation_euler.z+=.24; r['tail'].rotation_euler.z-=.25
    else:
        if col<10:
            r['head'].rotation_euler.x+=.101*math.sin(a); r['tail'].rotation_euler.z+=.21*math.sin(a+.24)
            r['beard'].rotation_euler.x+=.15*math.sin(a+.7)
            for i,p in enumerate(r['buds']): p.rotation_euler.x+=.12*math.sin(a-i*.27)
        elif col<14:
            b.location.z+=(.018,.078,-.11,.026)[k]
            b.rotation_euler.x+=(-.04,-.14,.185,-.05)[k]
            r['head'].rotation_euler.x+=(-.11,-.19,.32,.055)[k]
            r['head'].rotation_euler.y+=(.06,-.09,.05,.17)[k]
            r['tail'].rotation_euler.x+=(.11,.38,-.33,.11)[k]
            r['beard'].rotation_euler.x+=(-.11,-.27,.44,-.16)[k]
            for i,p in enumerate(r['flare']): p.rotation_euler.y+=(-1,1)[i]*(.17,.37,.29,.04)[k]
            for i,p in enumerate(r['buds']):
                p.rotation_euler.x+=(-.145,-.26,.22,.075)[k]*math.cos(i*.58)
                p.location.z+=(.029,.083,.043,.022)[k]
            grounded_leg(r['legs'][1],rest,r['feet'][1],(.015,-.098,-.177,-.02)[k],(.11,.29,0,0)[k])
        else:
            b.rotation_euler.y+=.22; b.location.z-=.045
            r['head'].rotation_euler.z+=.26; r['beard'].rotation_euler.y-=.27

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
