"""Bake an original Bellroot roc and borewyrm into native sprite atlases.

Run from the project checkout with Blender:
blender --background --factory-startup --python tools/render_exclusive_wave04_skyroot.py -- . art/enemies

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






def thundercomb_roc(root):
    c=[(54,75,145),(81,117,184),(42,53,104)]
    navy=(34,49,93); mist=(124,164,204); white=(185,211,221); gold=(243,181,67); amber=(185,123,48)
    b=pivot(root,(0,0,1.12))
    tube(b,[(0,-.53,.10,.195,.234),(0,-.37,.02,.38,.39),(0,.05,.02,.40,.40),(0,.49,.085,.24,.25),(0,.65,.13,.14,.18)],c,16,'belly')
    ball(b,(0,-.34,-.12),(.307,.307,.257),c[1])
    h=pivot(b,(0,-.456,.218))
    ball(h,(0,-.17,.02),(.296,.298,.264),c[0])
    ball(h,(0,-.326,-.041),(.245,.156,.161),mist)
    eye(h,.192,-.303,.029,.082,(253,191,60))
    tube(h,[(0,-.392,-.052,.126,.091),(0,-.51,-.072,.117,.097),(0,-.627,-.106,.082,.078),(0,-.673,-.164,.04,.05),(0,-.66,-.221,.014,.014)],[amber,gold,(107,72,40)],12,'belly')
    crest=pivot(h,(0,-.12,.201))
    for i in range(7):
        x=(i-3)*.045
        blade(crest,(x,i*.021,0),(x*2.03,.24+i*.024,.36-.043*abs(i-2)),.052,gold,amber,.060,white if i in (2,3) else None)
    tail=pivot(b,(0,.417,.106))
    for i in range(7):
        x=(i-3)*.074
        blade(tail,(x*.52,0,0),(x*2.05,.78-.048*abs(i-3),-.18-.028*abs(i-3)),.100,c[1] if i%2 else c[0],navy,.071,mist if i%2 else None)
    wings=[]; wrists=[]; sparks=[]
    for s in (-1,1):
        w=pivot(b,(s*.275,-.11,.134)); wings.append(w)
        tube(w,[(0,0,0,.219,.164),(s*.28,-.123,.034,.29,.14),(s*.66,-.125,.064,.29,.11),(s*.85,-.035,.078,.257,.091)],c,14,'belly')
        for i in range(6):
            x=s*(.077+i*.131)
            blade(w,(x,-.156,.024),(x+s*.27,.62-i*.019,-.107+.008*i),.128,c[i%2],navy,.075,mist if i<4 else None)
        w2=pivot(w,(s*.76,-.103,.081)); wrists.append(w2)
        for i in range(7):
            x=s*(.02+.106*i)
            blade(w2,(x,-.017,.005),(x+s*(.42+.048*i),.673-.091*i,-.055+.025*i),.131,c[i%2],navy,.066,mist if i in (1,3,5) else None)
            if i<6: blade(w2,(x,.018,.058),(x+s*(.27+.034*i),.27-.035*i,.097),.072,c[1] if i%2 else mist,c[0],.057)
        # Bright edge on an existing wing feather, never an extra area-of-effect.
        sp=pivot(w2,(0,0,0)); sparks.append(sp)
        for j in range(4):
            x=s*(.087+.11*j)
            blade(sp,(x,.035,.102),(x+s*.258,.235-.023*j,.123),.030,white,mist,.039)
    legs=[]
    for s in (-1,1):
        l=pivot(root,(.242*s,-.252,1.04)); legs.append(l)
        tube(l,[(0,0,0,.135,.123),(s*.04,.048,-.364,.102,.088),(s*.05,.11,-.648,.074,.078),(s*.047,.011,-.91,.071,.075),(s*.052,-.083,-.966,.079,.074)],[amber,gold,(119,85,48)],10)
        for f in (-1,0,1):
            x=s*.052+f*.071
            tube(l,[(s*.052,-.065,-.964,.062,.042),(x,-.207-abs(f)*.028,-.985,.043,.036),(x+f*.037,-.282+abs(f)*.018,-.982,.018,.023)],[(186,129,56),gold,navy],8)
    return dict(body=b,head=h,crest=crest,tail=tail,wings=wings,wrists=wrists,sparks=sparks,legs=legs)

def veinlight_borewyrm(root):
    c=[(55,72,87),(95,113,130),(34,52,66)]
    shale=(72,94,110); shadow=(23,42,55); blue=(58,145,153); sea=(88,211,188); jade=(106,238,196); white=(178,255,227)
    b=pivot(root,(0,0,0))
    coiled=[(.02,-.64,1.38,.257,.235),(.27,-.38,1.30,.29,.28),(.54,-.04,1.12,.342,.32),(.60,.38,.83,.352,.34),(.38,.77,.54,.312,.30),(.00,.92,.33,.268,.263),(-.41,.79,.22,.235,.20),(-.65,.55,.20,.182,.163),(-.71,.28,.25,.136,.132),(-.63,.067,.29,.10,.09),(-.52,-.02,.36,.042,.056)]
    raised=[(.00,-1.13,1.88,.257,.235),(.24,-.80,1.67,.29,.28),(.48,-.35,1.39,.342,.32),(.63,.15,1.03,.352,.34),(.43,.61,.65,.312,.30),(.02,.87,.33,.268,.263),(-.40,.76,.22,.235,.20),(-.65,.54,.21,.182,.163),(-.73,.27,.26,.136,.132),(-.73,.05,.36,.10,.09),(-.63,-.08,.50,.042,.056)]
    recoil=[(.05,-.75,.95,.257,.235),(.24,-.38,.96,.29,.28),(.38,-.01,.96,.342,.32),(.40,.43,.72,.352,.34),(.25,.81,.49,.312,.30),(-.12,.89,.32,.268,.263),(-.50,.71,.23,.235,.20),(-.69,.51,.22,.182,.163),(-.72,.24,.24,.136,.132),(-.60,.015,.25,.10,.09),(-.49,-.08,.30,.042,.056)]
    rings=[]; gills=[]; underside=[]
    for i,(x,y,z,w,v) in enumerate(coiled):
        p=pivot(b,(x,y,z)); rings.append(p)
        thickness=.232 if i<6 else .191 if i<9 else .124
        tube(p,[(0,-thickness,.0,w*.82,v*.82),(0,-thickness*.68,.0,w,v),(0,.053,.0,w*.99,v*.98),(0,thickness*.80,.0,w*.91,v*.93),(0,thickness,.0,w*.72,v*.73)],c,12,'belly')
        for side in (-1,1):
            for k in range(2):
                xx=side*(.48+.15*k)*w; zz=v*(.74-.145*k)
                blade(p,(xx,-thickness*.75,zz),(xx+side*.11,thickness*.38,zz+v*.14),max(.029,w*.184),shale,c[2],.055)
        for side in (-1,1):
            tube(p,[(side*w*.947,-.122,-.02,.027,.045),(side*w*.995,-.044,-.010,.033,.045),(side*w*.951,.048,.0,.022,.030)],[blue,c[2],sea],8)
        g=pivot(p,(0,0,0)); gills.append(g)
        for side in (-1,1):
            rod(g,(side*w*.98,-.113,-.014),(side*w*1.00,.041,.008),min(.034,w*.25),jade)
        u=pivot(p,(0,0,0)); underside.append(u)
        rod(u,(-w*.73,-.09,-v*.64),(w*.75,-.08,-v*.62),min(.039,w*.21),sea)
        if i<6: rod(u,(-w*.41,-.127,-v*.75),(w*.40,-.113,-v*.75),.025,white)
    h=pivot(rings[0],(0,-.145,.002))
    ball(h,(0,-.10,.025),(.237,.22,.219),c[0])
    ball(h,(0,-.279,-.007),(.159,.068,.151),shadow)
    for s in (-1,1):
        blade(h,(s*.115,-.08,.096),(s*.311,-.24,.154),.084,shale,shadow,.044,blue)
        for j in range(3):
            a=.48+j*.68
            x,z=s*.141*math.cos(a),.161*math.sin(a)
            tooth(h,(x,-.308,z),(x*.51,-.367,z*.5),.037,sea if j==1 else c[1])
    eye(h,.172,-.172,.086,.063,(141,230,184))
    jaws=[]
    for s in (-1,1):
        p=pivot(h,(s*.098,-.244,-.06)); jaws.append(p)
        tube(p,[(0,0,0,.070,.076),(s*.113,-.104,-.038,.062,.058),(s*.128,-.20,-.061,.045,.04),(s*.056,-.226,-.066,.012,.012)],[shale,c[2],blue],9)
    return dict(body=b,head=h,rings=rings,gills=gills,underside=underside,jaws=jaws,poses=(coiled,raised,recoil))

BUILD={f.__name__:f for f in (thundercomb_roc,veinlight_borewyrm)}
PIX=dict.fromkeys(BUILD,128); PAD=dict.fromkeys(BUILD,23)
SCALE={'thundercomb_roc':5.28,'veinlight_borewyrm':3.65}

def pose(name,r,rest,col):
    for o,(loc,rot,scale) in rest.items(): o.location,o.rotation_euler,o.scale=loc,rot,scale
    b=r['body']; a=(col-4)*math.tau/6 if 4<=col<10 else col*math.tau/4; k=col-10
    if name=='thundercomb_roc':
        if col<10:
            b.location.z+=(.057 if col<4 else .30)*math.sin(a)+(.34 if col>=4 else .07)
            b.rotation_euler.x+=(-.085 if col>=4 else .0)+.095*math.cos(a)
            span=(.67+.19*math.sin(a)) if col<4 else (.10+.71*math.sin(a))
            forefold=.49 if col<4 else .12
            light=False; tuck=(.15 if col<4 else .39)
            r['head'].rotation_euler.x+=.082*math.cos(a)
        elif col<14:
            b.location.z+=(.17,.37,.44,-.067)[k]; b.rotation_euler.x+=(-.08,-.32,.29,.095)[k]
            span=(-.46,-.97,.215,.61)[k]; forefold=(.61,.69,-.18,.54)[k]
            light=col in (11,12); tuck=(.27,.40,.38,0.0)[k]
            r['crest'].rotation_euler.x+=(.24,.47,-.19,-.11)[k]
            r['head'].rotation_euler.x+=(-.06,-.18,.22,.10)[k]
            r['tail'].rotation_euler.x+=(-.065,-.21,.39,.58)[k]
            if col==13: r['tail'].scale=(1.18,1.04,1.0)
        else:
            b.location.z+=.18; b.rotation_euler.y+=.155; r['head'].rotation_euler.z-=.20
            span=.43; forefold=.45; light=False; tuck=.034
        for i,w in enumerate(r['wings']):
            s=(-1,1)[i]
            w.rotation_euler.y+=s*span
            w.rotation_euler.z+=s*forefold
            r['wrists'][i].rotation_euler.y+=s*(span*.50+(.12*math.sin(a-.55) if col<10 else .03))
            r['wrists'][i].rotation_euler.z+=s*(forefold*.74)
            r['sparks'][i].scale=(1,1,1) if light else (0,0,0)
        for i,l in enumerate(r['legs']):
            # Legs tuck during airborne movement. Recovery is deliberately stationary.
            l.location.z+=tuck; l.rotation_euler.x-=tuck*.88
            if col==13: l.location.x+=(-1,1)[i]*.079
    else:
        coiled,raised,recoil=r['poses']
        if col<10:
            power=.038 if col<4 else .13
            rise=0; slump=0; burrow=-.15 if col>=4 else 0
            belly=0
        elif col<14:
            power=(.02,.045,.0,.005)[k]; rise=(-.10,.23,1,.0)[k]; slump=(.02,.0,.0,1)[k]; burrow=(-.138,-.091,.0,-.052)[k]
            belly=(.04,.10,.23,.63)[k]
            if col==12: b.location.y+=.187
        else:
            power=.018; rise=0; slump=.50; burrow=-.09; belly=.43
        for i,p in enumerate(r['rings']):
            here=Vector(coiled[i][:3]); shift=Vector(raised[i][:3])-here; drop=Vector(recoil[i][:3])-here
            p.location=here+shift*rise+drop*slump
            p.location+=Vector((math.sin(a+i*.57)*power,math.sin(a-i*.49)*power*.54,burrow+math.sin(a-i*.52)*power*.42))
            this=Vector(coiled[min(i+1,len(coiled)-1)][:3])-Vector(coiled[max(i-1,0)][:3])
            theta=0 if i==0 else math.atan2(-this.x,this.y)
            p.rotation_euler.z=theta+.19*math.sin(a-i*.43)*power*4
            p.rotation_euler.y=belly*(.41+.50*math.sin(i*.37))+.11*math.sin(a+i*.4)*power*4
            p.rotation_euler.x=.19*math.sin(i*.36)-.255*rise+.12*slump
            r['gills'][i].scale=(1,1,1) if col in (11,12) or (4<=col<10 and (i+col)%6<2) else (0,0,0)
            r['underside'][i].scale=(1,1,1) if col==13 and i<8 else (0,0,0)
        for i,j in enumerate(r['jaws']):
            s=(-1,1)[i]
            j.rotation_euler.z+=s*(-.17 if col<10 else (.18,-.44,-.69,-.24)[min(k,3)])
        if col==13: r['head'].rotation_euler.y+=.47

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
