"""Authored branch silhouettes for the existing eight elevated Heartroot paths.
Blender -b -t 2 -P this.py -- REPO OUTPUT. Z up, local X radial."""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
kit=REPO/"tools/build_lebellia_environment.py"
__file__=str(kit)
exec(kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0])
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
def branch(points,radii,colors,sides=10):
    # Continuous tapered bark mesh, coherent ring normals and irregular facets.
    verts=[];faces=[]
    for i,(p,r) in enumerate(zip(points,radii)):
        pt=Vector(p)
        direction=(Vector(points[min(i+1,len(points)-1)])-Vector(points[max(0,i-1)])).normalized()
        u=direction.cross(Vector((0,0,1))).normalized()
        v=direction.cross(u).normalized()
        for j in range(sides):
            a=j*math.tau/sides
            verts.append(tuple(pt+(u*math.cos(a)+v*math.sin(a))*r*(1+.055*math.sin(j*2.3+i*.9))))
    for i in range(len(points)-1):
        for j in range(sides):
            k=i*sides+j;h=i*sides+(j+1)%sides
            faces.append((k,h,h+sides,k+sides))
    faces.extend([tuple(reversed(range(sides))),tuple(range((len(points)-1)*sides,len(points)*sides))])
    mesh=bpy.data.meshes.new('living_bark');mesh.from_pydata(verts,[],faces);mesh.update()
    obj=bpy.data.objects.new('living_bark',mesh);bpy.context.collection.objects.link(obj)
    for c in colors:mesh.materials.append(M(c))
    for poly in mesh.polygons:poly.material_index=(poly.index%3)
def build(lite):
    pts=[(2,0,13.5),(6,0,13.2),(13,-2,12.5),(22,-3,12),(31,-6,12.5)]
    branch(pts,[1.3,1.05,.67,.40,.10],[wood,'896548','604833'])
    for i,(x,y,z) in enumerate(pts[1:-1]):
        sign=-1 if i%2==0 else 1
        tip=(x+4,y+sign*(3.0+i*.7),z+1.15)
        branch([(x,y,z),(x+1.8,y+sign*1.6,z+.58),tip],[.38,.22,.06],[wood,'896548','604833'],8)
        # Clusters remain overhead; no walkable or collision changes.
        for j in range(2 if lite else 5):
            a=j*2.4+i
            xx=tip[0]+1.35*math.cos(a);yy=tip[1]+1.25*math.sin(a);zz=tip[2]+.23*math.sin(j)
            S((xx,yy,zz),(1.55,.98,.56),[leaf,green,'8ca458'][j%3])
        if not lite:
            for j in range(2):
                xx=x+1.5+j*1.2;yy=y+sign*(1.2+j*.55)
                L((xx,yy,z+.35),(xx+.18,yy-.20,z-1.35),.045,.019,green)
                for k in range(3):
                    S((xx+.18*(-1)**k,yy-.2,z-.35-k*.35),(.23,.12,.16),leaf)
                    if k==1:S((xx+.22,yy-.2,z-.75),(.075,.07,.075),gold)
    for j in range(2 if lite else 4):
        S((28+j*.65,-5.5-j*.15,12.9),(.98,.82,.45),[green,leaf,'9cb265'][j%3])
rows=[]
for lite in [False,True]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    build(lite);rows.append(export_prop('heartroot_branch_lite' if lite else 'heartroot_branch'))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('CANOPY',rows,flush=True)
