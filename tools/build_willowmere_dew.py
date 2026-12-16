"""Dewfall Garden kit: Reedgate's quiet eastern sanctuary island.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_dew.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="917a65"; sage="7ea08a"; cream2="e3dfcd"; slate="4f6f7a"; reed="6f9a6c"; lily="d9a7b8"; amber="e8c377"; dew="9fd8e0"; rose="c98ea4"
def arch():
    # A curved garden arch of woven wood, flowering on both shoulders.
    for x in [-1.25,1.25]:
        C((x,0,.10),.20,.26,.20,cream2,10)
        L((x,0,.20),(x,0,2.05),.09,.11,wood)
    for i in range(9):
        t=math.pi*i/8
        x=1.25*math.cos(t); z=2.05+.78*math.sin(t)
        B((x,0,z),(.26,.20,.20),wood,(0,t+math.pi/2,0))
        if i%2==0:
            S((x,0,z+.16),(.15,.15,.12),sage)
            S((x+.08,.14,z+.22),(.09,.09,.07),[lily,rose,amber][i%4//2])
    for x in [-1.25,1.25]:
        for j in range(3):
            S((x+.10*(1 if x>0 else -1),.13,.70+j*.42),(.17,.16,.13),sage)
            if j!=1:S((x+.16*(1 if x>0 else -1),.19,.82+j*.42),(.10,.10,.08),[rose,lily][j%2])
    C((0,0,2.92),.08,.10,.22,amber,8)
def bed():
    # Low stone-edged flower bed with a dew-catching lip.
    for x in [-1.08,1.08]:
        B((x,0,.16),(.16,1.06,.32),cream2)
    for y in [-.45,.45]:
        B((0,y,.14),(2.32,.16,.28),cream2)
    B((0,0,.16),(2.10,.80,.20),"5a6e5a")
    for i in range(6):
        x=-.86+i*.34
        z=.22*math.sin(i*1.9)
        L((x,z,.26),(x+.05,z,.62+.12*math.cos(i)),.035,.024,reed)
        S((x+.05,z,.66+.12*math.cos(i)),(.15,.15,.11),[lily,rose,amber,dew][i%4])
        if i%2==0:
            S((x-.12,-z*1.4,.40),(.11,.11,.08),sage)
def bench():
    # Stone garden seat with a mossy back and a brass dew rail.
    for x in [-.82,.82]:
        B((x,0,.20),(.26,.62,.40),cream2)
        B((x,0,.72),(.20,.16,.98),slate)
    B((0,0,.50),(2.02,.62,.16),slate)
    B((0,0,.60),(1.86,.52,.05),sage)
    for i in range(3):
        B((0,.30,.90+i*.24),(1.96,.10,.16),cream2 if i%2 else slate)
    for x in [-.92,0,.92]:
        S((x,.36,1.48),(.11,.11,.07),amber)
def shrine():
    # Stacked-stone dew basin: the garden's record stone.
    C((0,0,.10),.86,.96,.20,cream2,12)
    C((0,0,.34),.66,.72,.28,slate,12)
    C((0,0,.60),.44,.56,.24,wood,10)
    C((0,0,.76),.56,.44,.14,cream2,12)
    C((0,0,.80),.46,.46,.04,dew,12)
    C((0,0,.86),.10,.16,.26,slate,8)
    S((0,0,1.02),(.13,.13,.13),dew)
    ring((0,0,.86),.26,.035,brass)
    for i in range(5):
        t=i*math.tau/5+.4
        L((.52*math.cos(t),.52*math.sin(t),.10),(.44*math.cos(t),.44*math.sin(t),.52),.025,.018,reed)
        S((.44*math.cos(t),.44*math.sin(t),.56),(.085,.085,.07),[lily,amber,dew][i%3])
    B((0,-.86,.44),(.72,.10,.46),cream2)
    for i in range(3):
        B((0,-.90,.34+i*.10),(.54,.05,.04),slate)
def lamp():
    # Low garden lantern: stone base, reed post, hung dew-glass.
    C((0,0,.10),.28,.32,.20,cream2,10)
    C((0,0,.22),.15,.19,.08,slate,10)
    L((0,0,.26),(0,0,1.72),.06,.08,wood)
    for i in range(3):
        S((.05,-.05,.52+i*.36),(.10,.10,.09),sage)
    L((0,0,1.66),(.36,0,1.78),.04,.03,brass)
    L((.36,0,1.78),(.36,0,1.54),.022,.022,brass)
    B((.36,0,1.28),(.28,.28,.40),dew)
    B((.36,0,1.50),(.36,.36,.06),brass)
    B((.36,0,1.06),(.32,.32,.05),brass)
    for x in [-.14,.14]:
        for y in [-.14,.14]:
            L((.36+x,y,1.09),(.36+x,y,1.48),.018,.018,indigo)
rows=[]
for name,fn in [("arch",arch),("bed",bed),("bench",bench),("shrine",shrine),("lamp",lamp)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("dew_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_DEW_ASSETS",rows,flush=True)
