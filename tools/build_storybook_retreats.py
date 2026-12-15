"""Original compact region-specific scenic retreats, one surface each.
Run Blender -b -t 2 -P this.py -- REPO OUTPUT."""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
kit=REPO/"tools/build_lebellia_environment.py"
original=__file__;__file__=str(kit)
exec(kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0])
__file__=original
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
def bench(frame,trim,cloth):
    # Godot z+.73 is Blender y-.73. Rear rail is toward the viewer.
    for x in [-.49,.49]:
        B((x,-.70,.14),(.16,.36,.28),frame)
        B((x,-.71,.38),(.13,.43,.10),trim)
        L((x,-.89,.38),(x,-.91,.75),.045,.038,frame)
    B((0,-.70,.33),(1.20,.42,.10),frame)
    B((0,-.68,.41),(1.08,.33,.075),cloth)
    B((0,-.91,.68),(1.20,.095,.20),frame)
    B((0,-.97,.77),(1.25,.05,.055),trim)
    for x in [-.38,0,.38]:S((x,-.856,.68),(.045,.025,.045),trim)
def flowers(x,y,z,col):
    C((x,y,z+.115),.14,.19,.23,wood)
    C((x,y,z+.235),.16,.16,.035,gold)
    for j in range(3):
        a=j*math.tau/3
        flower(x+.09*math.cos(a),y+.09*math.sin(a),z+.25,col[j])
def base(style):
    frame=stone if style in ["reading","glow"] else wood
    trim=gold if style!="pond" else teal
    C((0,0,.035),1.12,1.12,.07,frame,16)
    C((0,0,.071),1.04,1.04,.012,{"tea":leaf,"reading":teal,"pond":green,"wind":blue,"glow":plum}[style],16)
    ring((0,0,.083),1.065,.016,trim)
    bench(frame,trim,{"tea":rose,"reading":plum,"pond":teal,"wind":ivory,"glow":dark}[style])
def build(style):
    base(style)
    if style=="tea":
        C((0,.36,.26),.22,.31,.42,wood)
        C((0,.36,.51),.41,.41,.095,teal)
        S((0,.36,.67),(.15,.13,.14),rose)
        C((0,.36,.80),.085,.08,.03,gold)
        L((.12,.36,.67),(.24,.36,.76),.038,.024,rose)
        ring((-.15,.36,.67),.09,.018,gold,(math.pi/2,0,0))
        for x in [-.26,.26]:
            C((x,.24,.62),.06,.085,.10,ivory)
        flowers(-.72,.26,.075,[rose,ivory,gold])
        lantern(.71,.29,.075)
    elif style=="reading":
        # Ornamental reading lectern, open book and two urns.
        B((0,.39,.30),(.55,.32,.45),stone)
        B((0,.39,.57),(.76,.45,.10),gold)
        for x in [-.14,.14]:
            B((x,.38,.65),(.27,.31,.055),ivory,(0,.08 if x<0 else -.08,0))
            for j in range(3):B((x,.30+j*.07,.687),(.19,.014,.007),dark)
        for x in [-.68,.68]:flowers(x,.46,.075,[rose,ivory,plum])
    elif style=="pond":
        C((0,.37,.22),.51,.57,.29,stone,16)
        ring((0,.37,.365),.50,.035,teal)
        C((0,.37,.355),.47,.47,.022,glass,16)
        for i in range(3):
            a=i*math.tau/3;x=.26*math.cos(a);y=.37+.26*math.sin(a)
            S((x,y,.385),(.125,.115,.018),leaf)
            for j in range(5):
                t=j*math.tau/5;S((x+.045*math.cos(t),y+.045*math.sin(t),.425),(.04,.04,.026),rose if i%2 else ivory)
            S((x,y,.447),(.028,.028,.018),gold)
        lantern(-.69,.19,.075);lantern(.69,.19,.075)
    elif style=="wind":
        for x in [-.54,.54]:
            L((x,.48,.075),(x,.48,.99),.045,.04,wood)
            C((x,.48,.13),.09,.11,.12,gold)
        B((0,.48,1.0),(1.24,.09,.09),gold)
        for j in range(3):
            x=-.33+j*.33
            L((x,.48,.96),(x,.48,.75-j*.05),.012,.012,gold)
            C((x,.48,.67-j*.05),.065,.105,.16,[teal,gold,blue][j],10)
            ring((x,.48,.59-j*.05),.10,.012,gold)
        flowers(-.72,.16,.075,[blue,ivory,rose]);flowers(.72,.16,.075,[blue,ivory,rose])
    else:
        # Rootside ancient condenser-lantern and mineral flowers.
        C((0,.40,.29),.25,.29,.43,wood)
        C((0,.40,.52),.28,.28,.065,gold)
        for x in [-.18,.18]:L((x,.40,.56),(x,.40,.87),.024,.024,gold)
        S((0,.40,.70),(.18,.16,.19),glass)
        C((0,.40,.90),.25,.08,.14,teal)
        for x in [-.67,.67]:
            C((x,.33,.18),.16,.20,.20,stone)
            for j in range(3):
                xx=x+(j-1)*.09;h=.17+.055*j
                L((xx,.33,.29),(xx,.33,.29+h),.029,.021,ivory)
                S((xx,.33,.29+h),(.09,.085,.04),[plum,glass,blue][j])
        # Decorative brass feed pipe, not a machine interaction.
        L((.22,.4,.27),(.45,.4,.27),.039,.039,gold)
        L((.45,.4,.27),(.45,.4,.47),.039,.039,gold)
rows=[]
for style in ["tea","reading","pond","wind","glow"]:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    build(style);rows.append(export_prop("retreat_"+style))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("RETREATS",rows,flush=True)
