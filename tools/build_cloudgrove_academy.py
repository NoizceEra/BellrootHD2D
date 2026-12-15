import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
__file__=str(REPO/"tools/build_lebellia_environment.py")
exec(Path(__file__).read_text(encoding="utf8").split("rows=[]\njobs=")[0])
OUT=DEST
cream='e3dfcd'; lapis='426c9f'; brass='d8b66d'; indigo='374d78'; crystal='91cce0'; plum='725b86'
def lectern():
    B((0,0,.10),(.84,.66,.20),cream)
    C((0,0,.48),.24,.31,.62,lapis,8)
    B((0,0,.89),(1.04,.70,.13),cream,(.18,0,0))
    B((0,-.05,1.0),(.68,.44,.055),indigo,(.18,0,0))
    for x in [-.16,.16]:
        B((x,-.04,1.05),(.29,.39,.025),ivory,(.18,0,0))
        for i in range(4): B((x,-.15+i*.065,1.07+i*.011),(.20,.011,.005),brass)
    ring((0,-.35,.48),.16,.018,brass,(math.pi/2,0,0))
def bench():
    for x in [-.85,.85]:
        B((x,0,.26),(.17,.58,.52),cream)
    B((0,0,.56),(2.1,.70,.13),lapis)
    B((0,0,.64),(1.94,.58,.08),plum)
    B((0,.32,.86),(2.1,.13,.44),cream)
    for x in [-.9,0,.9]: B((x,.32,1.08),(.11,.17,.10),brass)
def orrery():
    C((0,0,.12),.64,.73,.24,cream,12)
    C((0,0,.53),.20,.37,.61,lapis,10)
    C((0,0,.88),.49,.36,.17,brass,12)
    S((0,0,1.38),(.17,.17,.17),crystal)
    for i,(radius,tilt) in enumerate([(.42,.15),(.58,.72),(.73,1.21)]):
        ring((0,0,1.38),radius,.025,brass,(tilt,.25*i,0))
        t=i*2.1; S((radius*math.cos(t),radius*math.sin(t)*math.cos(tilt),1.38+radius*math.sin(t)*math.sin(tilt)),(.095,.095,.095),[lapis,plum,crystal][i])
def cabinet():
    B((0,0,.11),(1.7,.65,.22),cream)
    B((0,0,.92),(1.55,.56,1.50),indigo)
    for x in [-.76,.76]: B((x,-.32,.93),(.12,.10,1.52),cream)
    for z in [.48,.92,1.36]:
        B((0,-.10,z),(1.37,.63,.085),cream)
        for i in range(5):
            x=-.51+i*.25
            B((x,-.28,z+.16),(.15,.24,.24),[lapis,plum,brass,crystal,cream][i])
            B((x,-.411,z+.13),(.10,.015,.025),brass)
    B((0,0,1.73),(1.78,.68,.13),brass)
def crown():
    C((0,0,.10),.75,.78,.20,cream,12)
    for z,r in [(.27,.76),(.48,.65),(.65,.53)]:
        C((0,0,z),r,r*.92,.16,lapis,12)
        ring((0,0,z+.08),r*.94,.025,brass)
    for i in range(8):
        t=i*math.tau/8;x=.56*math.cos(t);y=.56*math.sin(t)
        L((x,y,.60),(x*.6,y*.6,1.15),.045,.022,brass)
    S((0,0,1.17),(.16,.16,.25),crystal)
rows=[]
for name,fn in [('lectern',lectern),('bench',bench),('orrery',orrery),('cabinet',cabinet),('roof_crown',crown)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn(); rows.append(export_prop('academy_'+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('ACADEMY',rows,flush=True)
