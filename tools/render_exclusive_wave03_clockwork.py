"""Bake the Reedglass Strider and Marchbox using the Wave II atlas contract.

blender --background --factory-startup --python tools/render_exclusive_wave03_clockwork.py -- . art/enemies
"""
import math, sys
from pathlib import Path

root = Path(sys.argv[sys.argv.index('--') + 1])
sys.path.insert(0, str(root / 'tools'))
import render_exclusive_wave02 as w
from render_exclusive_wave02 import ball, rod, pivot, blade, tube, tooth, eye
from mathutils import Vector

JADE = (71, 167, 139)
MINT = (145, 232, 181)
INK = (29, 78, 78)
AMBER = (239, 161, 58)
GOLD = (252, 216, 113)

def reedglass_strider(root):
    b = pivot(root, (0, 0, 0))
    ball(b, (0, .01, .88), (.255, .43, .194), JADE)
    ball(b, (0, .23, .99), (.22, .37, .166), (98, 195, 151))
    for i in range(6):
        blade(b, (0, .13+i*.051, 1.024), ((i%2-.5)*.27,.53+i*.048,1.055+i*.024), .075, MINT, JADE, .042)
    mask = pivot(b, (0, -.30, .927))
    ball(mask, (0, -.104, 0), (.204,.20,.132), INK)
    ball(mask, (0, -.15, .028), (.152,.165,.102), JADE)
    eye(mask,.12,-.218,.005,.045,(248,210,103))
    for s in (-1,1):
        tooth(mask, (s*.09,-.21,.09), (s*.163,-.39,.36), .042, MINT)
        rod(mask, (s*.10,-.19,-.048),(s*.207,-.36,-.096),.025,INK)
    feet, legs = [], []
    for j,y in enumerate((-.263,.04,.31)):
        for s in (-1,1):
            q = pivot(root,(s*.173,y,.87-.05*abs(j-1)))
            ex=s*(.58 + (.13 if j==1 else 0))
            ey=(-.59,.045,.52)[j]
            z=(.87-.05*abs(j-1))
            leg=[(0,0,0,.067,.063),(s*.25,ey*.48,.22,.046,.05),
                 (s*.37,ey*.73,.115,.035,.039),(s*.485,ey*.92,-.44,.027,.037),
                 (ex,ey,-z+.03,.049,.045)]
            tube(q,leg,[JADE,MINT,INK],8)
            ball(q,(s*.25,ey*.48,.22),(.065,.05,.061),MINT)
            ball(q,(ex,ey,-z+.03),(.067,.073,.035),INK)
            blade(q,(s*.12,ey*.2,.12),(s*.31,ey*.56,.29),.036,MINT,JADE,.034)
            legs.append(q); feet.append(Vector((ex,ey,-z+.03)))
    cage = pivot(b,(0,-.26,.805))
    rod(cage,(0,0,0),(0,-.056,-.255),.025,MINT)
    orb = pivot(cage,(0,-.116,-.35))
    ball(orb,(0,0,0),(.179,.18,.214),AMBER,True)
    ball(orb,(.012,-.012,-.053),(.143,.142,.143),AMBER)
    ball(orb,(-.064,-.125,.074),(.049,.035,.048),GOLD,True)
    ribs=[]
    for i in range(6):
        a=math.tau*i/6
        q=pivot(cage,(math.cos(a)*.048,-.116+math.sin(a)*.048,-.17))
        ribs.append(q)
        ribbon=[]
        for k in range(8):
            t=k/7; r=.068+.137*math.sin(math.pi*t)
            ribbon.append((math.cos(a)*r,math.sin(a)*r,-.057-.366*t,.018,.022))
        tube(q,ribbon,[INK,JADE,MINT],8)
    return dict(body=b, head=mask, legs=legs,feet=feet,cage=cage,orb=orb,ribs=ribs)

LAPIS=(47,76,147)
AZURE=(93,126,197)
TINT=(159,188,230)
BRONZE=(156,104,51)
BRASS=(223,172,87)
HIDE=(249,217,155)
FELT=(178,82,72)
PLUM=(64,44,66)

def disk(parent,radius,z,depth,col):
    return w.h.cone(parent,(0,0,z),radius,radius,depth,col)

def marchbox(root):
    b=pivot(root,(0,0,0))
    disk(b,.474,.638,.47,LAPIS)
    disk(b,.51,.433,.077,BRONZE)
    disk(b,.516,.837,.077,BRASS)
    disk(b,.45,.887,.056,HIDE)
    disk(b,.379,.915,.018,(230,199,150))
    for j in range(12):
        a=j*math.tau/12
        x,y=.487*math.cos(a),.487*math.sin(a)
        a2=a+math.tau/24
        rod(b,(x,y,.808),(.469*math.cos(a2),.469*math.sin(a2),.457),.023,TINT)
        ball(b,(x,y,.433),(.037,.037,.037),BRASS)
        ball(b,(x,y,.847),(.041,.041,.036),GOLD)
    plate=pivot(b,(0,-.458,.666))
    ball(plate,(0,0,0),(.238,.081,.151),PLUM)
    ball(plate,(0,-.039,.012),(.195,.051,.109),BRONZE)
    eye(plate,.102,-.079,.026,.048,(245,217,138))
    for i in (-1,0,1):
        ball(plate,(i*.044,-.089,-.061),(.017,.013,.014),PLUM)
    flag=pivot(b,(.116,.25,.88))
    rod(flag,(0,0,0),(0,.018,.548),.024,BRONZE)
    ball(flag,(0,.018,.55),(.047,.043,.043),BRASS)
    # Back-left-facing offset pennant breaks the cylinder's symmetry.
    coords=[(0,.011,.49),(.29,.017,.45),(.197,.019,.354),(.29,.022,.281),(0,.013,.322),
            (0,.038,.49),(.29,.044,.45),(.197,.046,.354),(.29,.049,.281),(0,.04,.322)]
    w.mesh(flag,coords,[(0,1,2,3,4),(9,8,7,6,5),(0,5,6,1),(1,6,7,2),(2,7,8,3),(3,8,9,4),(4,9,5,0)],
          [FELT,PLUM],[0,0,1,1,1,1,1],'stitched double sided pennant',False)
    rod(flag,(.043,-.003,.391),(.169,.009,.376),.015,HIDE)
    arms=[]
    for s in (-1,1):
        arm=pivot(b,(s*.441,-.047,.677))
        arms.append(arm)
        ball(arm,(s*.052,0,0),(.112,.087,.098),BRONZE)
        rod(arm,(s*.05,0,.006),(s*.179,-.25,.20),.064,BRASS)
        ball(arm,(s*.179,-.25,.20),(.077,)*3,LAPIS)
        rod(arm,(s*.179,-.25,.20),(-s*.011,-.39,.494),.035,(163,112,65))
        ball(arm,(-s*.011,-.39,.494),(.069,.065,.071),FELT)
    legs,feet=[],[]
    for i,(x,y) in enumerate(((-.245,-.19),(.237,-.172),(.021,.306))):
        l=pivot(root,(x,y,.418)); legs.append(l)
        xo=(-.075,.097,.017)[i]; yo=(-.072,-.15,.111)[i]
        rod(l,(0,0,0),(xo*.82,yo*.2,-.198),.083,(BRASS,BRONZE,AZURE)[i])
        ball(l,(xo*.82,yo*.2,-.198),(.082,.081,.071),PLUM)
        rod(l,(xo*.82,yo*.2,-.198),(xo,yo,-.343),.061,BRONZE)
        ball(l,(xo,yo,-.361),(.113,.153,.052),(AZURE,BRONZE,PLUM)[i])
        feet.append(Vector((xo,yo,-.361)))
    return dict(body=b, legs=legs, feet=feet, arms=arms, flag=flag)

def pose(name,r,rest,col):
    for o,(loc,rot,scale) in rest.items(): o.location,o.rotation_euler,o.scale=loc,rot,scale
    b=r['body']; a=col*math.tau/(6 if 4<=col<10 else 4)
    if 4<=col<10:
        phases=(0,3,3,0,0,3) if name=='reedglass_strider' else (0,3,1)
        for i,l in enumerate(r['legs']):
            phase=(col-4+phases[i])%6
            dy=(-.5,-1/6,1/6,.5,1/6,-1/6)[phase]*(.38 if len(phases)==6 else .28)
            dz=(0,0,0,0,.115,.115)[phase]
            foot=r['feet'][i]
            loc,rot,_=rest[l]
            l.rotation_euler.x+=dy/max(.25,abs(foot.z))*.4
            delta=rot.to_matrix()@foot-l.rotation_euler.to_matrix()@foot
            l.location+=Vector((delta.x,dy+delta.y,dz+delta.z))
            actual=l.location+l.rotation_euler.to_matrix()@foot-loc-rot.to_matrix()@foot
            assert abs(actual.y-dy)<1e-5 and abs(actual.z-dz)<1e-5
        b.location.z+=abs(math.sin(a))*.035
    if name=='reedglass_strider':
        c=r['cage']; mom=r['orb']
        if col<10:
            b.rotation_euler.y+=.042*math.sin(a)
            c.rotation_euler.x+=.127*math.sin(a)
            c.rotation_euler.y+=.19*math.sin(a+.65)
            r['head'].rotation_euler.z+=.053*math.cos(a)
        elif col<14:
            k=col-10
            c.rotation_euler.y+=(.65,-.77,.21,-.21)[k]
            c.rotation_euler.x+=(.13,.25,-.49,.14)[k]
            b.location.z+=(.01,.05,-.13,-.11)[k]
            b.rotation_euler.y+=(.13,-.14,.043,.09)[k]
            mom.location.z+=(0,0,-.22,.06)[k]
            mom.scale *= (1,1,.80,.48)[k]
            for i,q in enumerate(r['ribs']):
                a2=i*math.tau/6
                q.rotation_euler.y -= math.cos(a2)*(0,.04,.57,.75)[k]
                q.rotation_euler.x += math.sin(a2)*(0,.04,.57,.75)[k]
        else:
            b.location.z-=.13
            b.rotation_euler.y+=.25
            c.rotation_euler.y+=.58
    else:
        f=r['flag']
        f.rotation_euler.z+=.22*math.sin(a)
        if col<10:
            b.rotation_euler.y+=.047*math.sin(a)
            for i,q in enumerate(r['arms']):
                q.rotation_euler.x+=.17*math.sin(a+i*math.pi)
        elif col<14:
            k=col-10
            # 10 is one stick, 11 is both up, 12 meets the drumhead, 13 bows.
            for i,q in enumerate(r['arms']):
                q.rotation_euler.x+=((-.91,.03)[i],-1.05,.78,.43)[k]
                q.rotation_euler.z+=(-1,1)[i]*(.04,.13,.38,.12)[k]
            b.location.z+=(.012,.067,-.042,-.112)[k]
            b.rotation_euler.x+=(0,-.057,.085,.173)[k]
            f.rotation_euler.x+=(.025,-.30,.21,.44)[k]
        else:
            b.rotation_euler.y-=.29
            b.location.z-=.08
            r['arms'][1].rotation_euler.z+=.22

w.BUILD={f.__name__:f for f in (reedglass_strider,marchbox)}
w.PIX=dict.fromkeys(w.BUILD,128)
w.PAD=dict.fromkeys(w.BUILD,23)
w.SCALE={'reedglass_strider':3.42,'marchbox':2.42}
w.pose=pose
w.DEST=w.DEST.resolve()
if __name__=='__main__':
    selected=[opt for opt in w.options if opt in w.BUILD]
    for n in selected or w.BUILD: w.render(n,'--quick' in w.options)
