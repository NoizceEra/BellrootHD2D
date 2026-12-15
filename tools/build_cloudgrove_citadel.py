"""Authored fortress cliff reliefs and scholarly monuments.
Blender -b -t 2 -P this.py -- REPO OUTPUT. Z up, normalized cliff x/y."""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
__file__=str(REPO/"tools/build_lebellia_environment.py")
exec(Path(__file__).read_text(encoding="utf8").split("rows=[]\njobs=")[0])
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
cream='dfdec9';lapis='416b9b';mint='8bb8a0';amber='d9b776';slate='627a89'
def cliff(style):
    # Multi-ring irregular radial sculpt with ledges and vertical erosion.
    n=24
    verts=[];faces=[]
    levels=[(-.02,.93),(-.10,.99),(-.35,.94),(-.47,.97),(-.77,.80),(-1.18,.76),(-1.40,.79),(-1.9,.64),(-2.8,.53),(-3.7,.40),(-4.9,.22),(-6.2,.075)]
    for j,(z,r) in enumerate(levels):
        for i in range(n):
            t=i*math.tau/n
            f=1+.045*math.sin(i*2.3+j*.42)+.055*math.sin(t*(3 if style=='crown' else 5)+j*.32)
            # Rounded rectangle upper lip, tapered fractured lower roots.
            a=math.cos(t);b=math.sin(t)
            exponent=.55 if j<4 else .8
            verts.append((.46*r*f*math.copysign(abs(a)**exponent,a),.46*r*f*math.copysign(abs(b)**exponent,b),z-.045*(1+math.sin(i*2.7+j))))
    for j in range(len(levels)-1):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n;faces.append((a,a+n,b+n,b))
    faces.append(tuple(range(n)));faces.append(tuple(reversed(range((len(levels)-1)*n,len(levels)*n))))
    mesh=bpy.data.meshes.new('sculpted_strata');mesh.from_pydata(verts,[],faces);mesh.update()
    obj=bpy.data.objects.new('sculpted_strata',mesh);bpy.context.collection.objects.link(obj)
    for c in ['98b0aa','718c91','506e80','bbc4b4','688e75','8b9d91']:mesh.materials.append(M(c))
    for poly in mesh.polygons:
        j=poly.index//n
        poly.material_index=3 if j in [0,2,5] else (poly.index%3 if poly.index%7 else 4)
    # Shallow reliefs and masonry ribs stay beneath walkable decks.
    for side in [-1,1]:
        for x in [-.30,-.15,0,.15,.30]:
            if style=='crown':
                B((x,side*.425,-.43),(.038,.055,.70),cream)
                B((x,side*.425,-.84),(.058,.058,.12),amber)
                L((x,side*.41,-.9),(x*.75,side*.32,-1.68),.018,.008,cream)
            else:
                L((x,side*.40,-.24),(x*.75,side*.32,-1.6),.012,.006,green)
                for k in range(3):S((x+(-1)**k*.018,side*(.39-k*.027),-.46-k*.35),(.022,.017,.09),mint)
def archive():
    # A tall, non-walkable roof-mounted archive lantern: octagonal windows, books and wing relief.
    C((0,0,.15),1.3,1.4,.30,cream,12)
    for z,r in [(.36,1.26),(.46,1.18),(2.30,1.18),(2.43,1.35)]:
        C((0,0,z),r,r,.12,amber,12)
    C((0,0,1.39),1.0,1.0,1.8,cream,12)
    for i in range(8):
        a=i*math.tau/8;x=math.cos(a);y=math.sin(a)
        L((x,y,.53),(x,y,2.22),.065,.065,cream)
        # Radial inset window with gold frame and luminous blue glass.
        B((x*1.015,y*1.015,1.42),(.38,.05,1.10),lapis,(0,0,a-math.pi/2))
        S((x*1.04,y*1.04,1.98),(.12,.12,.12),amber)
    C((0,0,2.76),1.39,1.10,.54,lapis,12)
    C((0,0,3.32),1.1,.56,.62,'618bb4',12)
    C((0,0,3.88),.56,.085,.54,lapis,12)
    C((0,0,4.22),.10,.065,.22,amber,10)
    S((0,0,4.39),(.13,.13,.17),amber)
def tablet():
    B((0,0,.13),(1.4,.72,.26),cream)
    B((0,0,.34),(1.1,.6,.18),amber)
    B((0,0,1.04),(1.02,.26,1.24),cream)
    # Engraved lines of old writing and a compass rosette, not legible new lore.
    B((0,-.14,1.08),(.82,.032,1.02),slate)
    for j in range(5):
        for i in range(5):
            x=-.30+i*.15;z=.72+j*.105
            L((x,-.165,z),(x+.045,-.165,z+.055),.009,.009,amber)
            L((x+.045,-.165,z+.055),(x+.08,-.165,z+.025),.009,.009,amber)
    ring((0,-.18,1.46),.16,.018,amber,(math.pi/2,0,0))
    for i in range(8):
        a=i*math.tau/8;L((0,-.181,1.46),(.12*math.cos(a),-.181,1.46+.12*math.sin(a)),.009,.009,amber)
    for x in [-.55,.55]:
        C((x,0,.44),.10,.14,.22,lapis)
        flower(x,0,.56,mint)
def study():
    desk(cream)
    for i,c in enumerate([lapis,plum,teal]):book(-.36+i*.29,0,.63,c,i*.08)
    book(-.36,0,.71,rose,.12)
    B((.26,-.02,.64),(.43,.30,.025),ivory)
    for j in range(4):B((.26,-.12+j*.06,.658),(.31,.012,.005),slate)
    C((.46,.15,.75),.06,.08,.18,amber)
    L((.46,.15,.84),(.35,.15,1.07),.014,.005,ivory)
    lantern(-.44,.16,.59)
def terrace():
    # Formal garden on the quiet side of the scholar desks, not on the main path.
    B((0,0,.065),(3.05,.94,.13),cream)
    B((0,0,.15),(2.92,.83,.12),slate)
    B((0,0,.22),(2.76,.69,.035),green)
    for x in [-1.48,1.48]:
        B((x,0,.29),(.10,.89,.30),cream)
        B((x,0,.46),(.17,.94,.06),amber)
    for y in [-.43,.43]:
        B((0,y,.29),(2.92,.08,.30),cream)
        B((0,y,.46),(2.96,.13,.06),amber)
    for x in [-1.03,0,1.03]:
        C((x,0,.37),.17,.24,.27,lapis)
        C((x,0,.52),.24,.24,.05,amber)
        for j in range(5):
            a=j*math.tau/5
            flower(x+.14*math.cos(a),.14*math.sin(a),.55,[ivory,rose,mint,plum][j%4])
    for x in [-1.29,1.29]:
        lantern(x,0,.42)
    for x in [-.60,.60]:
        S((x,0,.36),(.24,.29,.15),leaf)
rows=[]
for name,fn in [('cliff_crown',lambda:cliff('crown')),('cliff_garden',lambda:cliff('garden')),('archive_spire',archive),('wisdom_tablet',tablet),('scholar_desk',study),('wisdom_terrace',terrace)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop('citadel_'+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('CITADEL',rows,flush=True)
