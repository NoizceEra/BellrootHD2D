"""Bake original Cobblepeck and Hedge Herald rigs to the Bellroot sprite contract.

blender -b --factory-startup --python tools/render_exclusive_wave04_clockhedge.py -- . art/enemies
"""
import math
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import render_exclusive_wave02 as w
from render_exclusive_wave02 import ball, rod, pivot, blade, tube, tooth, eye
from mathutils import Vector

SLATE=(53,115,127)
SKY=(115,185,188)
DEEP=(45,69,91)
BRASS=(205,151,68)
GOLD=(255,218,120)
COPPER=(156,79,57)
STONE=(142,161,164)
IVORY=(254,235,177)
LEAF=(69,133,78)
MOSS=(113,165,72)
MINT=(157,196,94)
SHADOW=(42,91,67)
DARK=(57,69,52)

def foot(root,x,y,z,colors):
    p=pivot(root,(x,y,z))
    tube(p,[(0,0,0,.095,.11),(.025,.041,-z*.45,.074,.085),
            (.014,.024,-z*.78,.044,.05),(0,-.04,-z+.073,.059,.053)],colors,9)
    at=Vector((0,-.085,-z+.043))
    ball(p,at,(.087,.11,.042),colors[0])
    for j in (-1,0,1):
        rod(p,at,at+Vector((j*.071,-.109+.018*abs(j),-.007)),.023,colors[1])
    return p,at

def armor(p,at,rgb,scale=(.19,.16,.19)):
    x,y,z=at
    sx,sy,sz=scale
    v=[(x-sx,y,z+sz*.29),(x-sx*.51,y-sy,z+sz),(x+sx*.6,y-sy*.7,z+sz*.72),
       (x+sx,y,z),(x+sx*.49,y+sy,z-sz*.71),(x-sx*.49,y+sy*.67,z-sz),
       (x,y-sy*.92,z+.03),(x,y+sy,z+.025)]
    return w.mesh(p,v,[(0,1,6),(1,2,6),(2,3,6),(3,4,6),(4,5,6),(5,0,6),
                       (0,7,1),(1,7,2),(2,7,3),(3,7,4),(4,7,5),(5,7,0)],
                 rgb,[0,1,0,2,2,1,2,0,1,0,2,1],"slate shingle",False)

def cobblepeck(root):
    b=pivot(root,(0,0,0))
    ball(b,(0,.03,.66),(.326,.41,.355),SLATE)
    ball(b,(0,-.207,.72),(.235,.28,.289),SKY)
    for s in (-1,1):
        for i in range(5):
            a=armor(b,(s*(.263+i*.014),-.19+i*.096,.67+.068*math.sin(i*.62)),[SLATE,SKY,DEEP],
                    (.124,.204,.139))
            a.rotation_euler.x=.16-i*.079
        ball(b,(s*.248,-.08,.585),(.132,.125,.096),DEEP)
        ball(b,(s*.309,-.111,.592),(.079,.071,.087),BRASS)
        ball(b,(s*.361,-.11,.592),(.043,)*3,GOLD)
    h=pivot(b,(0,-.26,.85))
    ball(h,(0,-.05,.197),(.177,.199,.23),SLATE)
    ball(h,(0,-.123,.265),(.163,.167,.165),SKY)
    eye(h,.127,-.206,.283,.061,GOLD)
    beak=pivot(h,(0,-.25,.203))
    tooth(beak,(0,0,0),(0,-.218,.012),.092,BRASS)
    ball(beak,(0,-.037,-.061),(.053,.061,.086),COPPER)
    for j in range(4):
        a=pivot(h,(0,-.17+j*.056,.367))
        armor(a,(0,0,.044+.014*math.sin(j)),[COPPER,GOLD,DEEP],(.063,.068,.093))
    t=pivot(b,(0,.31,.795))
    tails=[]
    for i in range(3):
        x=(i-1)*.152
        p=pivot(t,(x,0,0)); tails.append(p)
        rod(p,(0,0,0),(x*.75,.29,.36-.05*abs(i-1)),.036,BRASS)
        tip=(x*.84,.363,.43-.04*abs(i-1))
        armor(p,tip,[STONE,SKY,DEEP],(.113,.158,.121))
        ball(p,Vector(tip)+Vector((0,-.064,.075)),(.049,.041,.034),GOLD)
    key=pivot(b,(.314,.235,.694))
    rod(key,(0,0,0),(.138,0,0),.029,BRASS)
    rod(key,(.136,-.087,0),(.136,.087,0),.029,GOLD)
    for y in (-.088,.088):
        ball(key,(.155,y,.006),(.037,.041,.037),BRASS)
    p,f=zip(*(foot(root,x,y,.436,[DEEP,BRASS,SLATE]) for x,y in ((-.19,-.087),(.193,.068))))
    return dict(body=b,head=h,tail=t,tips=tails,key=key,legs=p,feet=f)

def hedge_herald(root):
    b=pivot(root,(0,0,0))
    ball(b,(0,.06,.78),(.31,.40,.338),LEAF)
    ball(b,(0,-.17,.87),(.257,.279,.302),MOSS)
    for j in range(9):
        s=(-1,1)[j%2]; y=.003+(j//2)*.073
        blade(b,(s*.20,y,.81),(s*.35,y+.19,.95+.068*math.cos(j)),.077,MOSS,SHADOW,.044,MINT)
    h=pivot(b,(0,-.18,.94))
    tube(h,[(0,.015,-.035,.15,.165),(0,-.11,.155,.125,.129),(0,-.15,.34,.092,.106),
            (0,-.18,.49,.11,.116),(0,-.23,.64,.125,.11)],[LEAF,MOSS,SHADOW],12)
    ball(h,(0,-.236,.615),(.145,.17,.133),MOSS)
    eye(h,.111,-.308,.633,.044,GOLD)
    tooth(h,(0,-.36,.602),(0,-.543,.592),.055,BRASS)
    for j in (-1,0,1):
        e=(j*.094,-.243,.915-.048*abs(j))
        rod(h,(j*.034,-.234,.728),e,.015,MOSS)
        ball(h,e,(.031,.03,.029),GOLD)
    fan=pivot(b,(0,.35,.75))
    palms=[]
    for j in range(-4,5):
        ang=j*.24
        y=.22+.027*abs(j)
        leng=1.34-.07*abs(j)
        q=pivot(fan,(0,.058,.04)); palms.append(q)
        q.rotation_euler.y=ang
        tooth(q,(0,0,0),(0,y,leng*.79),.05,SHADOW)
        chain=[(0,.06,.12,.051,.041),(0,.14,.44,.044,.032),
               (0,.20,.80,.035,.029),(0,y,leng*.93,.019,.023)]
        tube(q,chain,[LEAF,MINT,SHADOW],8)
        # Leaf faces lie in the peacock's XZ show plane, with a carved central crest.
        for i in (0,1,2):
            u=.34+i*.244
            width=(.17,.204,.175)[i]
            o=[(0,y*.74,u-.116),(-width*.85,y*.94,u+.033),(-width,y,u+.128),
               (0,y+.024,u+.37),(width,y,u+.128),(width*.85,y*.94,u+.033),(0,y-.085,u+.119)]
            w.mesh(q,o,[(0,1,6),(1,2,6),(2,3,6),(3,4,6),(4,5,6),(5,0,6),(0,5,4,3,2,1)],
                   [LEAF,MOSS,MINT,SHADOW],[0,1,1,2,0,2,3],"topiary feather",False)
            rod(q,(0,y-.05,u+.028),(0,y-.051,u+.237),.008,MINT)
        z=leng*.828
        ball(q,(0,y-.073,z),(.081,.030,.094),SHADOW)
        for k in range(6):
            a=math.tau*k/6
            ball(q,(.053*math.cos(a),y-.102,z+.057*math.sin(a)),(.034,.025,.034),GOLD)
        ball(q,(0,y-.131,z),(.039,.019,.039),(202,111,55))
    p,f=zip(*(foot(root,x,y,.443,[SHADOW,BRASS,LEAF]) for x,y in ((-.14,-.086),(.16,.047))))
    return dict(body=b,head=h,fan=fan,palms=palms,legs=p,feet=f)

def pose(name,r,rest,col):
    for o,(p,a,s) in rest.items(): o.location,o.rotation_euler,o.scale=p,a,s
    phase=col*math.tau/(6 if 4<=col<10 else 4)
    b=r['body']; h=r['head']
    if 4<=col<10:
        for i,(leg,foot_) in enumerate(zip(r['legs'],r['feet'])):
            k=(col-4+i*3)%6
            travel=(-.5,-1/6,1/6,.5,1/6,-1/6)[k]*(.31 if name=='cobblepeck' else .25)
            lift=(0,0,0,0,.105,.105)[k]
            p,a,_=rest[leg]
            leg.rotation_euler.x+=travel*.8
            c=a.to_matrix()@foot_-leg.rotation_euler.to_matrix()@foot_
            leg.location+=Vector((c.x,c.y+travel,c.z+lift))
            actual=leg.location+leg.rotation_euler.to_matrix()@foot_-p-a.to_matrix()@foot_
            assert abs(actual.y-travel)<1e-5 and abs(actual.z-lift)<1e-5
        b.location.z+=abs(math.sin(phase))*.040
    if name=='cobblepeck':
        t=r['tail']; key=r['key']
        key.rotation_euler.x+=col*.22
        if col<10:
            h.rotation_euler.x+=.087*math.sin(phase)
            t.rotation_euler.y+=.078*math.sin(phase+.76)
            for i,q in enumerate(r['tips']):q.rotation_euler.x+=.142*math.sin(phase-.56*i)
        elif col<14:
            k=col-10
            t.rotation_euler.x+=(.22,.63,-.55,-.44)[k]
            b.location.z+=(.03,.08,-.046,-.10)[k]
            h.rotation_euler.x+=(-.11,-.19,.49,.14)[k]
            for i,q in enumerate(r['tips']):
                q.rotation_euler.x+=(.06,.19,-.36,-.17)[k]-.037*i
                q.rotation_euler.z+=(i-1)*(0,.12,.33,.20)[k]
                q.location.y+=(0,.02,.30,-.005)[k]
            key.location.x+=(0,0,.01,.09)[k]
        else:
            b.location.z-=.11; h.rotation_euler.y+=.25;t.rotation_euler.x-=.35
    else:
        f=r['fan']
        if col<10:
            f.rotation_euler.z+=.09*math.sin(phase)
            h.rotation_euler.y+=.055*math.sin(phase+.7)
            for i,q in enumerate(r['palms']):q.rotation_euler.x+=.087*math.sin(phase-i*.38)
        elif col<14:
            k=col-10
            f.rotation_euler.z+=(.34,.61,-.18,.026)[k]
            b.location.z+=(.007,.047,-.055,-.091)[k]
            h.rotation_euler.x+=(-.065,-.16,.20,.13)[k]
            for i,q in enumerate(r['palms']):
                q.rotation_euler.y+=(i-4)*(-.052,-.11,.073,-.041)[k]
                q.rotation_euler.x+=(.14,.38,.08,-.35)[k]+.045*(i-4)
                q.rotation_euler.z+=(i-4)*(.037,.065,.045,-.016)[k]
        else:
            b.location.z-=.12; f.rotation_euler.y+=.22; h.rotation_euler.y-=.2

w.BUILD={f.__name__:f for f in (cobblepeck,hedge_herald)}
w.PIX=dict.fromkeys(w.BUILD,128)
w.PAD=dict.fromkeys(w.BUILD,23)
w.SCALE={'cobblepeck':2.83,'hedge_herald':3.53}
w.pose=pose
w.DEST=w.DEST.resolve()
if __name__=='__main__':
    ids=[o for o in w.options if o in w.BUILD]
    for name in ids or w.BUILD:w.render(name,'--quick' in w.options)
