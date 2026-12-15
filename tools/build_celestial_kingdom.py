"""Original Cloudgrove celestial architectural kit. Blender -> one-surface GLB.
Blender Z up, -Y front. Houses use normalized wall dimensions; existing collider and door retained.
"""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
kit=REPO/"tools/build_lebellia_environment.py"
__file__=str(kit)
exec(kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0])
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
cream='e1ddc6';lapis='406b98';midblue='547eb0';shadowblue='344f76';amber='e6c47e';mint='a8d4bd';lavender='ae96c1'
def roof(rx,ry,z,h):
    # Curved eaves, broad tiered tile bands. Ridge runs along X.
    verts=[];faces=[];rings=[]
    for j,(f,v) in enumerate([(1,0),(.93,.14),(.77,.43),(.48,.76),(.12,.99)]):
        zz=z+h*v;xx=rx*(1-.27*v);yy=ry*f
        rings.append([(-xx,-yy,zz),(xx,-yy,zz),(xx,yy,zz),(-xx,yy,zz)])
        verts.extend(rings[-1])
    for j in range(4):
        for i in range(4):
            a=4*j+i;b=4*j+(i+1)%4
            faces.append((a,b,b+4,a+4))
    faces.append(tuple(range(16,20)))
    m=bpy.data.meshes.new('curved_sky_tiles');m.from_pydata(verts,[],faces);m.update()
    o=bpy.data.objects.new('curved_sky_tiles',m);bpy.context.collection.objects.link(o)
    for c in [lapis,midblue,shadowblue]:m.materials.append(M(c))
    for poly in m.polygons:poly.material_index=(poly.index//4)%3
    for r in rings:
        for a,b in zip(r,r[1:]+r[:1]):L(a,b,.012*max(rx,ry),.012*max(rx,ry),amber if r==rings[0] or r==rings[-1] else lapis)
    # Gold ridge and curled eaves.
    L((-rx*.74,0,z+h),(rx*.74,0,z+h),.022*rx,.022*rx,amber)
    for x in [-rx,rx]:
        for y in [-ry,ry]:
            L((x,y,z),(x*1.035,y*1.03,z+h*.11),.025*rx,.012*rx,amber)
    for x in [-rx*.72,rx*.72]:
        S((x,0,z+h+.025*rx),(.035*rx,.035*rx,.05*rx),amber)
def house():
    B((0,0,.5),(1,1,1),cream)
    for z in [.045,.82,.96]:
        B((0,0,z),(1.035,1.035,.035),ivory if z<.9 else amber)
    for x in [-.465,.465]:
        for y in [-.49,.49]:
            B((x,y,.51),(.065,.065,.9),ivory)
            B((x,y,.085),(.092,.092,.11),amber)
            B((x,y,.91),(.088,.088,.07),amber)
    roof(.565,.59,1.0,.43)
    # Decorative high frieze on front, away from existing doors/windows.
    for x in [-.33,-.165,0,.165,.33]:
        S((x,-.523,.87),(.034,.016,.035),mint if x else amber)
        L((x-.045,-.526,.87),(x,-.526,.92),.005,.005,amber)
        L((x,-.526,.92),(x+.045,-.526,.87),.005,.005,amber)
def tower():
    # Crown fits atop existing cylindrical tower at its former roof level.
    C((0,0,.10),1.06,1.18,.20,cream,12)
    C((0,0,.26),1.34,1.14,.16,amber,12)
    for j,(r1,r2,h,z) in enumerate([(1.36,1.22,.25,.4),(1.22,.85,.45,.75),(.85,.46,.48,1.215),(.46,.12,.44,1.675)]):
        # cone helper bottom radius first, top second
        C((0,0,z),r1,r2,h,[lapis,midblue,lapis,shadowblue][j],12)
        C((0,0,z-h*.5),r1+.015,r1+.015,.035,amber if j in [0,3] else lapis,12)
    C((0,0,1.94),.15,.06,.20,amber,10)
    S((0,0,2.09),(.11,.11,.14),amber)
    for i in range(8):
        a=i*math.tau/8
        S((1.24*math.cos(a),1.24*math.sin(a),.28),(.09,.09,.095),mint)
def bell():
    # Exact former two post positions (+/-2.1, front relative +2 Godot depth).
    for x in [-2.1,2.1]:
        B((x,0,.10),(.44,.44,.20),cream)
        C((x,0,1.27),.13,.18,2.34,cream,10)
        C((x,0,2.40),.24,.21,.16,amber)
        for j in range(4):
            a=j*math.pi/2
            L((x+.14*math.cos(a),.14*math.sin(a),.26),(x+.13*math.cos(a),.13*math.sin(a),2.26),.025,.025,ivory)
    pts=[(-2.1,0,2.4),(-1.6,0,2.92),(-.8,0,3.20),(0,0,3.3),(.8,0,3.2),(1.6,0,2.92),(2.1,0,2.4)]
    for a,b in zip(pts,pts[1:]):L(a,b,.115,.115,cream);L((a[0],-.12,a[2]),(b[0],-.12,b[2]),.036,.036,amber)
    L((0,0,3.23),(0,0,2.08),.045,.045,amber)
    C((0,0,1.58),.91,.48,1.00,amber,14)
    C((0,0,1.12),.97,.97,.11,gold,14)
    C((0,0,2.10),.39,.28,.09,gold,12)
    S((0,0,1.00),(.14,.14,.16),dark)
    for x in [-1.56,1.56]:
        L((x,0,2.84),(x,0,2.53),.025,.025,amber)
        lantern(x,0,2.10)
        for j in range(3):
            S((x+(-1)**j*.12,-.13,2.66-j*.18),(.11,.075,.07),mint)
def planter():
    C((0,0,.12),.39,.49,.24,cream,10)
    C((0,0,.37),.36,.48,.29,teal,10)
    C((0,0,.53),.49,.49,.055,amber,10)
    C((0,0,.56),.43,.43,.03,dark,10)
    for j in range(7):
        a=j*math.tau/7
        x=.26*math.cos(a);y=.26*math.sin(a)
        flower(x,y,.58,[lavender,ivory,rose,mint][j%4])
        S((x*1.45,y*1.45,.60),(.18,.10,.055),leaf)
    S((0,0,.90),(.11,.11,.12),mint)
def lens():
    C((0,0,.09),1.55,1.55,.18,amber,14)
    C((0,0,.31),1.30,.93,.30,cream,14)
    for x in [-.85,.85]:
        L((x,0,.46),(x,0,1.38),.085,.085,cream)
        S((x,0,1.38),(.12,.12,.12),amber)
    ring((0,0,1.35),.80,.055,amber,(math.pi/2,0,0))
    ring((0,0,1.35),.65,.045,lapis,(math.pi/2,.52,0))
    ring((0,0,1.35),.49,.035,amber,(math.pi/2,-.62,.32))
    S((0,0,1.35),(.29,.29,.29),'a5d5d6')
    L((-.85,0,1.38),(.85,0,1.38),.035,.035,amber)
    for i in range(8):
        a=i*math.tau/8;S((.99*math.cos(a),.99*math.sin(a),.45),(.075,.075,.085),mint)
rows=[]
for name,fn in [('house',house),('tower',tower),('bell',bell),('planter',planter),('lens',lens)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop('celestial_'+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('CELESTIAL_KIT',rows,flush=True)
