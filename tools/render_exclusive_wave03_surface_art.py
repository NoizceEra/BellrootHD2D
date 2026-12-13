"""Native Blender rigs for Candlecap and Hushdraft, using the shared Bellroot atlas writer.
blender --background --factory-startup --python tools/render_exclusive_wave03_surface_art.py -- . art/enemies
"""
import math, sys
sys.dont_write_bytecode = True
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import render_exclusive_wave02 as atlas
from render_exclusive_wave02 import h, ball, rod, pivot, tube, eye, tooth, Vector

def mole(root):
    brown=(83,56,67); warm=(134,86,82); chest=(181,126,105); ink=(45,36,53)
    brass=(169,97,52); gold=(249,169,68); wax=(254,202,126); glint=(255,237,158)
    body=pivot(root,(0,0,0))
    ball(body,(0,.028,.51),(.38,.51,.46),brown)
    ball(body,(0,-.255,.48),(.305,.23,.35),chest)
    head=pivot(body,(0,-.215,.73))
    ball(head,(0,-.108,.04),(.33,.31,.28),warm)
    ball(head,(0,-.347,-.04),(.223,.18,.138),chest)
    ball(head,(0,-.495,-.037),(.122,.069,.065),(195,116,105),True)
    eye(head,.217,-.29,.087,.061,(247,181,112))
    for side in (-1,1):
        for k in range(2):
            rod(head,(side*.126,-.438,-.07+k*.043),(side*(.31+k*.032),-.461,-.059+k*.084),.012,ink)
    cap=pivot(head,(0,-.044,.221))
    h.cone(cap,(0,0,.051),.395,.312,.105,brass)
    h.cone(cap,(0,0,.21),.272,.159,.29,gold)
    ball(cap,(0,-.004,.279),(.188,.183,.124),wax)
    for i in range(8):
        a=i*math.tau/8
        ball(cap,(.223*math.cos(a),.223*math.sin(a),.142+(i%3)*.026),(.041,.042,.076),wax)
    rod(cap,(0,0,.306),(0,0,.421),.026,brass)
    flame=pivot(cap,(0,0,.425))
    ball(flame,(0,0,.064),(.068,.057,.126),gold,True)
    ball(flame,(0,-.028,.062),(.038,.042,.083),glint,True)
    tooth(flame,(0,0,.089),(.016,.015,.203),.038,wax)
    limbs=[]; feet=[]
    for j,y in enumerate((-.28,.30)):
        for side in (-1,1):
            l=pivot(root,(side*(.31 if j==0 else .245),y,.35 if j==0 else .305))
            limbs.append(l)
            end=Vector((side*.078,-.13 if j==0 else -.02,-.26 if j==0 else -.23))
            feet.append(end)
            rod(l,(0,.023,0),end,.116 if j==0 else .087,warm)
            ball(l,end,(.172,.201,.095) if j==0 else (.112,.123,.078),chest)
            for i in (-1,0,1):
                a=end+Vector((i*.084,-.127,.018))
                tooth(l,a,a+Vector((i*.025,-.117 if j==0 else -.059,-.023)),.043,wax if j==0 else brass)
    return dict(body=body,head=head,legs=limbs,feet=feet,cap=cap,flame=flame)

def fennec(root):
    silver=(179,194,216); snow=(231,236,228); slate=(91,106,141)
    violet=(133,113,191); pale=(177,188,236); blue=(83,149,188)
    body=pivot(root,(0,0,0))
    ball(body,(0,.025,.43),(.243,.535,.266),silver)
    ball(body,(0,.004,.352),(.201,.402,.159),snow)
    ball(body,(0,-.32,.484),(.281,.253,.245),snow)
    head=pivot(body,(0,-.362,.5))
    ball(head,(0,-.15,.122),(.275,.282,.234),silver)
    ball(head,(0,-.313,.027),(.194,.206,.146),snow)
    ball(head,(0,-.488,.05),(.069,.044,.042),(46,43,68),True)
    eye(head,.166,-.296,.166,.071,(100,214,234))
    ears=[]
    for side in (-1,1):
        e=pivot(head,(side*.145,-.10,.243)); ears.append(e)
        vs=[(0,0,0),(side*.26,.03,.26),(side*.40,.081,.54),(side*.366,.139,.984),
            (side*.146,.1,.842),(-side*.059,.017,.526),(-side*.077,-.024,.19),
            (side*.128,-.068,.47),(side*.15,.104,.48)]
        fs=[]; indices=[]
        for i in range(7):
            fs.append((i,(i+1)%7,7)); indices.append((0,1,2,1,1,2,0)[i])
            fs.append(((i+1)%7,i,8)); indices.append(1)
        atlas.mesh(e,vs,fs,[slate,pale,violet],indices,'glider ear silk membrane',False)
        for k,v in enumerate([(side*.073,-.071,.295),(side*.115,-.044,.54),(side*.271,.047,.799),(side*.332,.099,.899)]):
            if k==0: start=(0,-.025,.032)
            rod(e,start,v,.016 if k<2 else .011,snow if k<2 else blue); start=v
        rod(e,(side*.118,-.059,.457),(side*.344,.023,.53),.011,blue)
        rod(e,(side*.105,-.024,.609),(side*.18,.061,.78),.01,snow)
        for j in range(3):
            ball(e,(side*(.033+j*.059),-.061+j*.027,.27+j*.17),(.027,.026,.03),snow,True)
    tail=pivot(body,(0,.438,.47))
    tube(tail,[(0,0,0,.091,.069),(.03,.204,.066,.13,.114),(.119,.416,.155,.151,.132),(.235,.62,.225,.127,.114),(.323,.754,.254,.083,.081),(.423,.845,.196,.008,.009)],[silver,snow,slate],12)
    for j in range(3):
        ball(tail,(.205+j*.063,.59+j*.067,.232+j*.015),(.092-j*.013,.111-j*.016,.067-j*.01),snow)
    legs=[]; feet=[]
    for i,y in enumerate((-.333,.275)):
        for side in (-1,1):
            l=pivot(root,(side*.168,y,.395))
            f=Vector((side*.023,-.058,-.322))
            legs.append(l);feet.append(f)
            v=(side*.020,.085 if i==0 else .116,-.181)
            rod(l,(0,0,0),v,.073,silver)
            rod(l,v,f,.052,slate)
            ball(l,f,(.074,.102,.048),snow)
    return dict(body=body,head=head,legs=legs,feet=feet,ears=ears,tail=tail)

def pose(name,r,rest,c):
    for o,(loc,rot,sc) in rest.items():
        o.location=loc.copy(); o.rotation_euler=rot.copy(); o.scale=sc.copy()
    b=r['body']; head=r['head']; k=c-10; a=c*math.tau/(6 if 4<=c<10 else 4)
    if 4<=c<10:
        for i,l in enumerate(r['legs']):
            phase=(c-4+(0,3,3,0)[i])%6
            stride=.24 if name=='candlecap_mole' else .38
            dy=(-.50,-1/6,1/6,.50,1/6,-1/6)[phase]*stride
            dz=(0,0,0,0,.095,.095)[phase]
            foot=r['feet'][i]; loc,rot,_=rest[l]
            l.rotation_euler.x+=dy*.78
            diff=rot.to_matrix()@foot-l.rotation_euler.to_matrix()@foot
            l.location+=Vector((diff.x,dy+diff.y,dz+diff.z))
            actual=l.location+l.rotation_euler.to_matrix()@foot-loc-rot.to_matrix()@foot
            assert abs(actual.y-dy)<1e-5 and abs(actual.z-dz)<1e-5
        b.location.z+=abs(math.sin(a))*.025
    if name=='candlecap_mole':
        fl=r['flame']
        if c<10:
            fl.rotation_euler.y+=.24*math.sin(a); fl.scale.z*=1+.14*math.cos(a)
            head.rotation_euler.x+=.07*math.sin(a)
        elif c<14:
            b.location.z+=(.035,.105,.229,-.115)[k]
            head.rotation_euler.x+=(.10,.21,.38,-.27)[k]
            r['cap'].rotation_euler.x+=(.13,.22,-.22,.21)[k]
            fl.scale.z*=(1.09,1.36,1.52,.52)[k]
            for i,l in enumerate(r['legs'][:2]):
                l.rotation_euler.x+=(-.18,-.41,-.97,.33)[k]
                l.rotation_euler.y+=(-1,1)[i]*(.11,.24,.36,-.10)[k]
        else:
            b.rotation_euler.y=.25; head.rotation_euler.x=-.15
    else:
        if c<10:
            r['tail'].rotation_euler.z+=.24*math.sin(a)
            for i,e in enumerate(r['ears']):
                e.rotation_euler.y+=(-1,1)[i]*(.03*math.sin(a+.8*i)+(.11 if c>=4 else 0))
                e.rotation_euler.x+=.09*math.cos(a-.6*i)-(.12 if c>=4 else 0)
        elif c<14:
            b.location.z+=(.02,.055,.13,-.08)[k]
            b.location.y+=(.07,.14,-.22,.09)[k]
            head.rotation_euler.x+=(.06,.13,-.28,-.20)[k]
            r['tail'].rotation_euler.x+=(-.22,-.40,.14,.39)[k]
            for i,e in enumerate(r['ears']):
                e.rotation_euler.y+=(-1,1)[i]*(.10,.42,.77,.24)[k]
                e.rotation_euler.x+=(.15,.34,-.98,-.32)[k]
            for i,l in enumerate(r['legs']):
                l.rotation_euler.x+=((-1 if i<2 else 1)*(.11,.25,.53,.17)[k])
        else:
            b.rotation_euler.y=-.22
            for e in r['ears']: e.rotation_euler.x-=.43

if __name__=='__main__':
    atlas.DEST=atlas.DEST.resolve()
    atlas.BUILD={'candlecap_mole':mole,'hushdraft_fennec':fennec}
    atlas.PIX={name:128 for name in atlas.BUILD}
    atlas.PAD={name:23 for name in atlas.BUILD}
    atlas.SCALE={'candlecap_mole':2.65,'hushdraft_fennec':3.35}
    atlas.pose=pose
    for name in [x for x in atlas.options if x in atlas.BUILD] or atlas.BUILD:
        atlas.render(name,'--quick' in atlas.options)
