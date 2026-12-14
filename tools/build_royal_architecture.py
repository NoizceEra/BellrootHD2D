"""Authored facade architecture for each of the 12 capital districts.
Normalized front module 10 wide, 4 high, mounted on the existing wall.
Door openings, structural footprint and interaction positions remain independent.
"""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/royal_architecture';OUT.mkdir(exist_ok=True)
ward=[('crown','bdab84','427e80','d7ac56','arch'),('archive','b2a0c0','615486','d7ac56','tall'),('guild','b7c5b5','427e80','d7ac56','arch'),('market','d2b08a','a95070','d7ac56','shutter'),('artisan','bc9375','a77342','d7ac56','industrial'),('garden','b7d1b4','427e80','d7ac56','glass'),('transit','b5c9d5','588fb8','d7ac56','round'),('lodge','d3b99c','a95070','d7ac56','shutter'),('embassy','c2add0','77639a','d7ac56','arch'),('exchange','bfa888','997748','d7ac56','industrial'),('watch','a5b6c4','536b91','d7ac56','round'),('commons','d2a6b4','ab5f82','d7ac56','glass')]
def panel(pts,y,c):
    mesh=bpy.data.meshes.new("inset");mesh.from_pydata([(x,y,z) for x,z in pts],[],[tuple(range(len(pts)))]);mesh.update()
    o=bpy.data.objects.new("inset",mesh);bpy.context.collection.objects.link(o);o.data.materials.append(M(c))
    m=o.modifiers.new('thickness','SOLIDIFY');m.thickness=.025
def arch_pts(x,z,w,h):
    # bottom rectangle and semicircular cap
    r=w/2;spring=z+h-r
    return [(x-r,z),(x+r,z)]+[(x+r*math.cos(i*math.pi/10),spring+r*math.sin(i*math.pi/10)) for i in range(11)]
def window(x,z,w,h,mode,accent):
    if mode in ('arch','tall','glass'):
        panel(arch_pts(x,z,w+.14,h+.13),-.13,gold)
        panel(arch_pts(x,z+.07,w-.05,h-.09),-.17,dark)
        panel(arch_pts(x,z+.13,w-.19,h-.22),-.20,'f3dca4' if mode!='glass' else 'a5d2cf')
        B((x,-.23,z+h*.47),(.055,.05,h*.72),accent)
        B((x,-.23,z+h*.46),(w-.18,.05,.055),accent)
        if mode=='tall':
            B((x,-.23,z+h*.69),(w-.18,.05,.05),accent)
    elif mode=='round':
        C((x,-.13,z+h*.50),w*.52,w*.52,.12,gold,12,(math.pi/2,0,0))
        C((x,-.21,z+h*.50),w*.43,w*.43,.075,'b6d4d6',12,(math.pi/2,0,0))
        for a in [0,math.pi/2]:
            L((x-w*.40*math.cos(a),-.27,z+h*.50-w*.40*math.sin(a)),(x+w*.40*math.cos(a),-.27,z+h*.50+w*.40*math.sin(a)),.035,.035,accent)
    else:
        B((x,-.12,z+h/2),(w+.12,.12,h+.10),gold)
        B((x,-.20,z+h/2),(w-.10,.08,h-.10),'edc995')
        for j in [-1,0,1]:
            B((x+j*w*.29,-.25,z+h/2),(.055,.05,h-.10),dark)
        B((x,-.25,z+h/2),(w-.06,.05,.06),dark)
        if mode=='shutter':
            for sign in [-1,1]:
                B((x+sign*(w*.61),-.13,z+h/2),(.22,.13,h),accent)
                for k in range(4):B((x+sign*(w*.61),-.22,z+.15+k*(h-.25)/4),(.23,.035,.06),gold)
    B((x,-.13,z-.04),(w+.26,.24,.10),stone)
def facade(id,wall,accent,trim,mode):
    # Two sculpted side wings; central sign/door and original solid wall remain.
    for sign in [-1,1]:B((sign*3.25,-.025,.21),(3.46,.10,.42),stone)
    B((0,-.05,3.76),(9.96,.14,.32),accent)
    B((0,-.13,3.61),(9.96,.12,.09),gold)
    for s in [-1,1]:
        B((s*4.77,-.08,2.0),(.34,.23,3.57),accent)
        B((s*4.77,-.13,.47),(.49,.26,.17),gold)
        B((s*4.77,-.13,3.47),(.51,.25,.18),gold)
        B((s*3.04,-.02,2.05),(3.02,.075,2.91),wall)
        B((s*3.04,-.09,.55),(3.1,.13,.09),trim)
        B((s*3.04,-.09,3.48),(3.1,.13,.08),trim)
        if mode=='glass':
            for x in [s*2.40,s*3.62]:window(x,.82,.96,2.35,mode,accent)
        elif mode=='tall':
            for x in [s*2.36,s*3.60]:window(x,.78,.85,2.55,mode,accent)
        elif mode=='industrial':
            window(s*3.05,1.65,2.05,1.42,mode,accent)
            for j in range(3):B((s*3.05,-.17,.81+j*.23),(2.22,.13,.08),accent)
        elif mode=='round':
            window(s*3.05,1.28,1.65,1.65,mode,accent)
            for j in [-1,1]:B((s*3.05+j*.75,-.12,.88),(.21,.12,.39),gold)
        else:
            window(s*3.05,1.88,1.67,1.26,mode,accent)
            window(s*3.05,.69,1.47,.89,'shutter' if mode=='shutter' else 'arch',accent)
        if id in ('crown','guild','embassy'):
            C((s*1.43,-.10,1.85),.11,.16,3.3,stone,10)
            C((s*1.43,-.10,3.43),.22,.16,.18,gold,8)
        else:
            B((s*1.47,-.08,2.0),(.14,.15,3.0),accent)
    # Decorative relief above central door, never covers the sign.
    for x in [-1.0,1.0]:
        B((x,-.12,3.55),(.12,.09,.22),gold)
rows=[]
for id,wall,accent,trim,mode in ward:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    facade(id,wall,accent,trim,mode);rows.append(export_prop('facade_'+id))
    print('CAPITAL_FACADE',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
