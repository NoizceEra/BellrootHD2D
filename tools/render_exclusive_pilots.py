"""Build original Bellroot Ancient Boughs enemy art with the game's native renderer."""
import bpy, math, os, sys, tempfile, json
from pathlib import Path
import numpy as np
from mathutils import Vector, Matrix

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


def flourpuffmarmot(root):
    russet,shade,dark=(173,107,55),(113,67,47),(79,54,48)
    fur,honey,dough=(207,143,68),(218,174,88),(230,205,157)
    cream,flour,pale=(247,227,186),(253,241,220),(255,248,232)
    walnut,berry=(70,41,39),(171,94,81)
    body=pivot(root,(0,.14,.70))
    ball(body,(0,.10,.02),(.55,.60,.57),russet)
    ball(body,(0,-.20,-.097),(.446,.366,.401),dough)
    ball(body,(0,.37,-.207),(.46,.43,.334),shade)
    for s in [-1,1]:
        for j in range(4):
            ball(body,(s*(.46-.018*j),.08+j*.105,.055-.062*j),(.092,.14,.101),fur if j%2 else russet)
    head=pivot(body,(0,-.398,.313))
    ball(head,(0,-.15,.045),(.455,.435,.362),fur)
    ball(head,(0,-.335,.185),(.376,.246,.21),russet)
    eye(head,.220,-.493,.13,.083,(91,56,35))
    cheeks=[]
    for s in [-1,1]:
        ear=ball(head,(s*.31,.035,.303),(.175,.136,.196),russet)
        ear.rotation_euler.y=s*.18
        ball(head,(s*.322,-.055,.324),(.112,.071,.116),shade)
        ball(head,(s*.334,-.087,.322),(.079,.047,.088),berry)
        c=pivot(head,(s*.261,-.43,-.078))
        ball(c,(0,-.021,0),(.234,.222,.193),flour)
        ball(c,(s*.070,-.178,.057),(.110,.070,.079),cream)
        ball(c,(s*.054,-.189,-.035),(.030,.028,.022),dough)
        ball(c,(s*.102,-.162,-.060),(.022,.027,.022),dough)
        cheeks.append(c)
    nose=pivot(head,(0,-.600,-.005))
    ball(nose,(0,-.030,.033),(.171,.139,.104),walnut)
    ball(nose,(-.042,-.129,.069),(.073,.029,.031),berry)
    mouth=pivot(head,(0,-.554,-.116))
    ball(mouth,(0,-.029,-.031),(.11,.085,.065),dark)
    for s in [-1,1]: ball(mouth,(s*.036,-.089,-.054),(.030,.027,.047),pale)
    ruff=pivot(body,(0,-.291,.299))
    for i in range(10):
        a=math.tau*i/10
        s=math.cos(a); z=math.sin(a)
        base=(.263*s,-.111,.202*z); end=(.566*s,-.192,.37*z-.039)
        rod(ruff,base,end,.024,honey)
        for j,d in enumerate((.39,.60,.80)):
            x,y,zz=[base[k]+(end[k]-base[k])*d for k in range(3)]
            blade(ruff,(x,y,zz),(x+.092*s,y-.063,zz+.089*z+(j%2-.5)*.072),.048,honey,russet,.025)
            ball(ruff,(x+.012*s,y-.021,zz),(.046,.031,.049),dough)
    tail=pivot(body,(0,.612,-.109))
    ball(tail,(.026,.194,.008),(.193,.308,.187),shade)
    ball(tail,(.048,.384,.066),(.156,.23,.145),russet)
    ball(tail,(.063,.503,.082),(.115,.12,.1),fur)
    legs=[]; arms=[]
    for s in [-1,1]:
        l=pivot(root,(s*.291,.19,.353))
        ball(l,(s*.015,.032,-.121),(.189,.219,.235),russet)
        ball(l,(s*.044,-.105,-.263),(.147,.205,.095),shade)
        for j in (-1,0,1):
            ball(l,(s*.044+j*.066,-.254,-.276),(.037,.073,.044),dark)
        legs.append(l)
        a=pivot(body,(s*.324,-.218,.076))
        rod(a,(0,0,0),(s*.102,-.124,-.257),.100,shade)
        ball(a,(s*.104,-.161,-.269),(.109,.147,.100),russet)
        for j in [-1,1]:
            ball(a,(s*.105+j*.043,-.251,-.267),(.037,.062,.049),dark)
        arms.append(a)
    # Airborne flour only in the strike cell, close to the nose. No persistent cone.
    puff=pivot(nose,(0,-.21,-.01))
    for i,(x,y,z,s) in enumerate([(.04,-.03,.03,.16),(-.14,-.10,-.018,.13),(.15,-.12,.12,.109),(-.041,-.18,.149,.117),(.002,-.23,-.043,.126),(.22,-.223,.059,.068),(-.234,-.22,.039,.074)]):
        ball(puff,(x,y,z),(s,s*.70,s*.75),pale if i%2 else flour)
    puff.scale=(.00001,)*3
    return dict(body=body,head=head,legs=legs,arms=arms,tail=tail,nose=nose,cheeks=cheeks,ruff=ruff,mouth=mouth,puff=puff)
def crystalbell(parent,size,colors):
    dark,low,medium,bright,rim,clap=colors
    n=7
    rings=[(.075,.269),(.16,.137),(.176,.040),(.27,-.224),(.297,-.310),(.228,-.273),(.132,-.087),(.079,.071)]
    vs=[]; fs=[]; mi=[]
    for j,(r,z) in enumerate(rings):
        for k in range(n):
            a=math.tau*k/n
            q=r*(1+.11*math.sin(k*4.9+j*.41))
            vs.append((q*math.cos(a)*size,q*math.sin(a)*size,z*size+(k%3-1)*.015*size))
    for j in range(len(rings)-1):
        for k in range(n):
            a=j*n+k; c=j*n+(k+1)%n
            fs.append((a,c,c+n,a+n))
            if j>=5: mi.append(0 if j>5 else 1)
            elif j in [3,4]: mi.append(4)
            else: mi.append([2,1,2,3,2,1,3][k])
    fs.append(tuple(reversed(range(n)))); mi.append(1)
    mesh(parent,vs,fs,colors[:5],mi,'angular hollow quartz bell',False)
    weight=pivot(parent,(0,0,.057*size))
    rod(weight,(0,0,0),(.013*size,-.025*size,-.351*size),.024*size,low)
    ball(weight,(.013*size,-.027*size,-.378*size),(.065*size,.057*size,.073*size),clap,True)
    for j in range(3):
        a=[.39,2.47,4.53][j]
        # Hard-edged lengths catch the light differently from each atlas row.
        x,y=.278*size*math.cos(a),.278*size*math.sin(a)
        tooth(parent,(x*.64,y*.64,-.095*size),(x,y,-.24*size),.024*size,bright)
    return weight
def dripglass_choir(root):
    bark,shadow,grain=(57,48,64),(42,35,54),(94,74,106)
    cool,glow,white=(93,198,212),(162,249,242),(239,242,244)
    body=pivot(root,(0,.035,1.11))
    tube(body,[(-1.14,.01,.37,.055,.070),(-.89,.10,.23,.096,.10),(-.56,.23,.311,.115,.093),(-.25,.205,.422,.121,.129),(.08,.18,.455,.130,.117),(.44,.26,.396,.123,.10),(.77,.32,.24,.085,.099),(1.042,.38,.313,.065,.071),(1.198,.42,.519,.027,.032)],[bark,shadow,grain])
    tooth(body,(-.62,.20,.31),(-.72,.42,.68),.075,bark)
    tooth(body,(-.66,.36,.53),(-.96,.44,.621),.039,grain)
    tooth(body,(.36,.24,.403),(.52,.23,.74),.074,bark)
    tooth(body,(.489,.23,.64),(.66,.45,.83),.035,grain)
    tooth(body,(.09,.20,.46),(.21,.50,.674),.064,grain)
    for i,(x,y,z) in enumerate([(-.73,.033,.28),(-.27,.094,.42),(.44,.13,.39),(.76,.21,.225)]):
        ball(body,(x,y,z),(.041,.038,.042),glow if i%2 else cool,True)
    bellpoints=[(-.743,-.103,.232,.80),(.033,-.393,.362,1.21),(.729,.329,.222,.98)]
    colors=[((48,47,88),(91,78,152),(136,108,192),(191,172,236),(130,121,206),(178,236,250)),
            ((34,79,107),(62,124,146),(81,184,200),(175,231,234),(106,204,215),(203,253,231)),
            ((49,44,88),(96,77,169),(153,123,222),(221,175,250),(151,129,227),(187,225,248))]
    bells=[]; weights=[]
    for i,(x,y,z,s) in enumerate(bellpoints):
        a=(x,.159 if i<2 else .37,z+.067)
        top=(x,y,z)
        rod(body,a,top,.050,bark)
        p=pivot(body,(x,y,z-.283*s))
        p.rotation_euler.y=[-.11,.065,.16][i]
        p.rotation_euler.x=[.08,-.06,.13][i]
        ball(p,(0,0,.279*s),(.074*s,.078*s,.061*s),grain)
        w=crystalbell(p,s,colors[i]); bells.append(p); weights.append(w)
    drops=[]
    for i,(x,y,z,s) in enumerate([(-.81,-.173,-.51,.052),(.059,-.496,-.711,.071),(.78,.141,-.548,.063),(.46,.15,-.63,.036)]):
        p=pivot(body,(x,y,z))
        tooth(p,(0,0,0),(0,0,.137*s/.06),s*.78,cool)
        ball(p,(0,0,0),(s*.79,s*.81,s*1.06),glow,True)
        ball(p,(-s*.16,-s*.70,s*.17),(s*.25,s*.29,s*.33),white,True)
        drops.append(p)
    return dict(body=body,bells=bells,weights=weights,drops=drops)
BUILD={'flourpuffmarmot':flourpuffmarmot,'dripglass_choir':dripglass_choir}
PIX={'flourpuffmarmot':128,'dripglass_choir':128}
SCALE={'flourpuffmarmot':3.65,'dripglass_choir':3.77}
PAD={'flourpuffmarmot':23,'dripglass_choir':25}
def pose(name,r,rest,col):
    for o,(loc,rot,scale) in rest.items(): o.location,o.rotation_euler,o.scale=loc,rot,scale
    b=r['body']
    if name=='flourpuffmarmot':
        h=r['head']
        if col<4:
            wave=math.sin(col*math.pi/2)
            b.location.z+=.033*wave
            h.rotation_euler.x+=.056*wave
            r['tail'].rotation_euler.y+=.083*wave
            for c in r['cheeks']: c.scale=(1+.048*wave,1+.05*wave,1+.03*wave)
        elif col<10:
            f=col-4; a=f*math.tau/6
            for i,l in enumerate(r['legs']):
                k=(f+3*i)%6
                travel=(-.50,-1/6,1/6,.50,1/6,-1/6)[k]*.283
                lift=(0,0,0,0,.082,.082)[k]
                loc,rot,_=rest[l]
                foot=Vector(((-1,1)[i]*.044,-.105,-.263))
                l.rotation_euler.x+=travel/abs(foot.z)*.41
                delta=rot.to_matrix()@foot-l.rotation_euler.to_matrix()@foot
                l.location.y+=travel+delta.y; l.location.z+=lift+delta.z
                assert abs((l.location+l.rotation_euler.to_matrix()@foot-loc-rot.to_matrix()@foot).y-travel)<1e-5
            b.location.z+=abs(math.cos(a))*.038; b.rotation_euler.y+=math.sin(a)*.095
            h.rotation_euler.x+=math.cos(a)*.126
            r['tail'].rotation_euler.z+=math.sin(a)*.32
            for i,p in enumerate(r['arms']): p.rotation_euler.x+=math.sin(a+i*math.pi)*.55
        elif col<14:
            k=col-10
            b.location.y+=(.037,.109,-.13,-.007)[k]; b.rotation_euler.x+=(-.034,-.23,.26,-.07)[k]
            h.rotation_euler.x+=(-.101,-.24,.36,-.14)[k]
            h.rotation_euler.y+=(.016,-.02,.053,-.13)[k]
            for c in r['cheeks']:
                c.scale=[(1.10,1.14,1.12),(1.27,1.25,1.24),(.89,.87,.89),(1.02,.99,1.02)][k]
            r['nose'].scale=[(1.06,1.10,1.08),(1.16,1.11,1.18),(1.09,1.24,1.07),(1,1,1)][k]
            r['mouth'].rotation_euler.x+=(.13,.23,.53,.07)[k]
            if k==2: r['puff'].scale=(1,1,1)
            if k==3:
                r['arms'][1].rotation_euler.x=-1.06; r['arms'][1].rotation_euler.y=-.62
                r['arms'][1].location+=Vector((-.115,-.225,.178))
            r['ruff'].rotation_euler.x+=(.09,.14,-.22,.11)[k]
        else:
            b.rotation_euler.x-=.29; b.rotation_euler.y+=.129
            h.rotation_euler.y-=.22; h.location.y+=.06
            r['tail'].rotation_euler.x+=.36
    else:
        if col<4:
            a=col*math.tau/4
            b.location.z+=.083*math.sin(a); b.rotation_euler.y+=.075*math.sin(a)
            weights=(.12,.17,.11)
        elif col<10:
            a=(col-4)*math.tau/6
            b.location.z+=.087*math.sin(a); b.rotation_euler.x+=.093+.051*math.cos(a); b.rotation_euler.y+=.085*math.sin(a)
            weights=(.18,.21,.15)
        elif col<14:
            i=col-10
            a=(1.0,2.21,4.5,5.71)[i]
            b.rotation_euler.x+=(-.049,-.193,.196,-.085)[i]
            b.rotation_euler.y+=(.126,-.14,.209,-.09)[i]; b.location.z+=(.03,.109,.084,-.042)[i]
            weights=(.23,.42,.29)
        else:
            a=-.4; weights=(.3,.25,.47)
            b.rotation_euler.z+=.227; b.rotation_euler.y+=.29; b.location.z-=.136
        for i,p in enumerate(r['bells']):
            p.rotation_euler.x+=weights[i]*math.sin(a+i*.56)
            p.rotation_euler.y+=weights[i]*math.cos(a+i*.82)
            p.rotation_euler.z+=weights[i]*.61*math.sin(a*.7+i*.89)
            r['weights'][i].rotation_euler.x-=weights[i]*.77*math.sin(a+i*.63)
        for i,p in enumerate(r['drops']):
            p.location.z+=.082*math.sin(a-i*.91)
            p.scale=(1+.12*math.sin(a-i*.8),)*3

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
    tmp=DEST/f'_tmp_{name}_{os.getpid()}.png'
    scene.render.filepath=str(tmp)
    dirs=range(8) if not quick else [0,1,2,4]
    cols=range(15) if not quick else [0,6,11,12,14]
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
