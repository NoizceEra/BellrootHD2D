"""Bake Wave 4 wetland and prairie sprite rigs using Bellroot's stable atlas driver.
blender -b -t 3 --python tools/render_exclusive_wave04_glassdust.py -- PROJECT ABS_OUTPUT
"""
import math, sys
from pathlib import Path
sys.dont_write_bytecode = True
sys.path.insert(0,str(Path(__file__).resolve().parent))
import render_exclusive_wave02 as atlas
from render_exclusive_wave02 import h, ball, rod, pivot, tube, eye, tooth, Vector
from mathutils import Euler

def fan_skin(root, base, stem, width, colors, slit=False):
    b=Vector(base); s=Vector(stem); t=(s-b).normalized()
    right=t.cross(Vector((0,0,1))).normalized()
    if right.length<.1: right=Vector((1,0,0))
    bend=Vector((0,0,.087))
    vs=[b,b+(s-b)*.42+right*width,b+(s-b)*.55+bend,s+right*width*.15,
        s-right*width*.22,b+(s-b)*.51-right*width]
    if slit: vs[3]=s+(b-s)*.27+right*width*.19
    faces=[(0,1,2),(1,3,2),(2,3,4),(0,2,5),(2,4,5)]
    atlas.mesh(root,vs,faces+[tuple(reversed(i)) for i in faces],colors,[0,1,0,1,0,1,0,1,0,1],"folded luminous petal",False)
    rod(root,b,b+(s-b)*.53+Vector((0,0,.081)),.017,colors[2])
    if not slit: rod(root,b+(s-b)*.53+Vector((0,0,.081)),s,.013,colors[2])

def leaf(root, theta, r, z, tilt):
    m=pivot(root,(math.cos(theta)*r,math.sin(theta)*r,z))
    m.rotation_euler.z=theta+math.pi/2
    m.rotation_euler.x=tilt
    shades=[(114,187,147),(167,222,176),(198,243,189),(100,144,132)]
    v=[(0,0,.045)]
    for i in range(12):
        a=math.tau*i/12+.17
        f=.46*(.55 if i in (0,11) else 1+.035*math.cos(3*a))
        v.append((f*math.cos(a),f*math.sin(a)*.8,.020+.057*math.sin(a*2)))
    fs=[(0, i+1, (i+1)%12+1) for i in range(12)]
    col=[0,2,1,2,0,1,0,3,1,0,1,2]
    atlas.mesh(m,v,fs+[tuple(reversed(f)) for f in fs],shades,col+col,"lilyglass pad",False)
    for i in (2,4,7,10):
        rod(m,(0,0,.065),Vector(v[i+1])*.82+Vector((0,0,.012)),.013,shades[2])
        if i in (2,7):
            pos=Vector(v[i+1])*.63+Vector((0,0,.078))
            ball(m,pos,(.052,.044,.026),(211,243,222),True)
    return m

def lily(root):
    mauve=(136,89,178); orchid=(190,119,211); ink=(85,56,139); pale=(238,162,227)
    body=pivot(root,(0,0,.53))
    ball(body,(0,.10,.13),(.47,.47,.37),mauve)
    ball(body,(0,-.137,.064),(.445,.345,.32),orchid)
    ball(body,(0,-.307,-.022),(.312,.186,.208),(153,106,186))
    eye(body,.273,-.302,.143,.076,(255,218,150))
    for s in (-1,1):
        for j in range(4):
            ball(body,(s*(.439-.029*j),-.137+j*.111,.15+.032*j),(.034,.053,.034),pale,True)
        fan_skin(body,(s*.36,.066,.03),(s*.64,.31,.065),.127,[orchid,ink,pale])
    pads=[leaf(body,theta,r,z,tilt) for theta,r,z,tilt in ((.31,.21,.42,.16),(2.43,.22,.41,.17),(4.11,.19,.375,.19),(5.06,.04,.50,.135))]
    arms=[]
    for i,(x,y) in enumerate(((.21,-.33),(-.21,-.33),(.31,-.22),(-.31,-.22),(.33,.09),(-.33,.09))):
        a=pivot(body,(x,y,-.151)); arms.append(a)
        sx=1 if x>0 else -1
        c=[pale,orchid,ink] if i<2 else [orchid,pale,ink]
        tube(a,[(0,0,0,.081,.074),(sx*.08,-.13,-.125,.065,.073),(sx*.14,-.23,-.19,.055,.049),(sx*.145,-.32,-.165,.039,.04),(sx*.141,-.40,-.111,.018,.019),(sx*.106,-.433,-.061,.004,.005)],c,9)
        for j in range(3):
            ball(a,(sx*(.088+j*.029),-(.149+j*.068),-(.175+j*.016)),(.028,.03,.021),pale)
    return dict(body=body,pads=pads,arms=arms)

def ribbon(root, theta, col, inner, light, idx):
    ph=pivot(root,(math.sin(theta)*.33, math.cos(theta)*.33,.94+(idx%2)*.09))
    ph.rotation_euler.z=theta
    vs=[]; fs=[]
    for j in range(12):
        t=j/11
        x=.18*math.sin(t*math.tau*.82+idx*.37)*t
        y=-t*(.81+.04*(idx%2))
        z=.14*math.sin(t*math.tau*.9+idx*.4)-t*(.33+.07*(idx%2))
        w=(.09+.055*math.sin(t*math.pi))*(.14 if j==11 else 1)
        vs.extend([(x-w,y,z-.023),(x,y+.014,z+.026),(x+w,y,z+.03)])
    for j in range(11):
        f=j*3; fs.extend([(f,f+3,f+4,f+1),(f+1,f+4,f+5,f+2)])
    ids=[0 if j%4 else 2 for j in range(22)]
    atlas.mesh(ph,vs,fs+[tuple(reversed(f)) for f in fs],[col,inner,light],ids+[1]*len(fs),"silk ribbon",False)
    rod(ph,Vector(vs[1]),Vector(vs[7]),.011,light)
    return ph

def dust(root):
    wheat=(197,146,77); straw=(233,190,101); honey=(249,213,131); cream=(255,237,169); shadow=(123,83,64)
    body=pivot(root,(0,0,0))
    bell=[]
    for j in range(9):
        a=j*math.tau/9
        b=Vector((math.sin(a)*.071,math.cos(a)*.071,1.563))
        s=Vector((math.sin(a)*.558,math.cos(a)*.558,.845+.072*math.sin(2*a)))
        fan_skin(body,b,s,.18,[straw if j%3 else wheat,honey,cream],slit=j%4==0)
        ball(body,s,(.08,.08,.081),(208,155,82))
    ball(body,(0,0,1.145),(.338,.348,.392),wheat)
    ball(body,(0,-.285,1.159),(.267,.178,.202),shadow)
    eye(body,.132,-.368,1.17,.052,(255,199,113))
    for j in range(10):
        angle=j*math.tau/10
        stem=(math.sin(angle)*.12,math.cos(angle)*.12,1.45)
        tip=(math.sin(angle)*.292,math.cos(angle)*.292,1.70+.044*(j%2))
        rod(body,stem,tip,.023,honey)
        ball(body,tip,(.065,.06,.039),cream)
    cols=[((232,145,95),(153,91,113),(252,183,115)),((101,107,178),(78,64,137),(166,147,222)),((218,105,123),(143,95,131),(247,159,155))]
    ribbons=[ribbon(body,j*math.tau/6,*cols[j%3],j) for j in range(6)]
    tuft=pivot(body,(0,-.113,.575))
    rod(tuft,(0,0,.48),(0,0,.19),.043,shadow)
    ball(tuft,(0,0,.166),(.14,.121,.115),honey,True)
    ball(tuft,(0,-.055,.143),(.094,.078,.069),(247,145,48),True)
    for j in range(5):
        a=j*math.tau/5
        tip=(math.sin(a)*.135,math.cos(a)*.135,.026)
        tooth(tuft,(0,0,.174),tip,.048,cream)
    return dict(body=body,ribbons=ribbons,tuft=tuft)

def pose(name,r,rest,c):
    for o,(loc,rot,sc) in rest.items():
        o.location=loc.copy()
        o.rotation_euler=rot.copy()
        o.scale=sc.copy()
    b=r['body']; t=c*math.tau/(6 if 4<=c<10 else 4); k=c-10
    if name=='lilyglass_lurker':
        if c<10:
            b.location.z+=.052*math.sin(t)
            b.rotation_euler.y+=.07*math.sin(t)
            b.rotation_euler.x-=.085 if c>=4 else 0
            for i,a in enumerate(r['arms']):
                a.rotation_euler.x+=.24*math.sin(t-i*.67)
                a.rotation_euler.z+=(-1 if i%2 else 1)*(.12*math.cos(t-i*.77)+(.16 if c>=4 else 0))
        elif c<14:
            b.location.z+=(.055,.101,.15,-.13)[k]
            b.rotation_euler.x+=(.10,.17,-.143,.13)[k]
            for i,p in enumerate(r['pads']):
                p.rotation_euler.x+=(.46,.77,.6,-.40)[k] + (.028 if i%2 else -.028)
                p.location.z+=(.025,.083,.068,-.044)[k]
            for i,a in enumerate(r['arms']):
                f=1 if i%2==0 else -1
                a.rotation_euler.x+=(.26,.64,.89,-.323)[k]*(1 if i<2 else .64)
                a.rotation_euler.z+=f*(.37,.55,.69,-.19)[k]*(1 if i<2 else .50)
        else:
            b.location.z-=.08
            b.rotation_euler.y+=.30
            for i,a in enumerate(r['arms']): a.rotation_euler.x+=.12*(i%3)
    else:
        if c<10:
            b.location.z+=.057*math.sin(t)
            b.rotation_euler.y+=.095*math.sin(t)
            for i,p in enumerate(r['ribbons']):
                p.rotation_euler.x+=.31*math.sin(t-i*.74)+(.21 if c>=4 else 0)
                p.rotation_euler.z+=.17*math.cos(t-i*.45)
        elif c<14:
            b.location.z+=(.069,.18,.09,-.225)[k]
            b.rotation_euler.y+=(.063,.20,.29,-.15)[k]
            for i,p in enumerate(r['ribbons']):
                p.rotation_euler.x+=(.29,.54,-.78,-.40)[k]
                p.rotation_euler.z+=(.31,.81,1.32,.26)[k]
                p.scale*= (1,.79,.59,.80)[k]
            if k==3:
                r['tuft'].location.y-=.24
                r['tuft'].scale*=1.21
        else:
            b.location.z-=.137
            b.rotation_euler.y-=.247

if __name__=='__main__':
    atlas.DEST=atlas.DEST.resolve()
    atlas.BUILD={'lilyglass_lurker':lily,'prairie_dustcloak':dust}
    atlas.PIX=dict.fromkeys(atlas.BUILD,128)
    atlas.PAD=dict.fromkeys(atlas.BUILD,23)
    atlas.SCALE={'lilyglass_lurker':3.00,'prairie_dustcloak':3.83}
    atlas.pose=pose
    for name in [x for x in atlas.options if x in atlas.BUILD] or atlas.BUILD:
        atlas.render(name,'--quick' in atlas.options)
