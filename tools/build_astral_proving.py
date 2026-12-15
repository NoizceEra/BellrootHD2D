import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def arch():
    for x in [-.9,.9]:
        C((x,0,.17),.38,.45,.34,cream,8)
        C((x,0,1.1),.22,.30,1.6,lapis,8)
        ring((x,0,1.85),.31,.04,brass)
    for i in range(13):
        t=i*math.pi/12
        B((.91*math.cos(t),0,1.93+.91*math.sin(t)),(.27,.52,.25),cream,(0,t,0))
    S((0,0,2.87),(.18,.20,.28),crystal)
def beacon():
    C((0,0,.10),.48,.56,.20,cream,10)
    C((0,0,.45),.25,.34,.55,indigo,8)
    for i in range(4):
        t=i*math.tau/4
        L((.30*math.cos(t),.30*math.sin(t),.63),(.14*math.cos(t),.14*math.sin(t),1.19),.035,.02,brass)
    S((0,0,.96),(.15,.15,.30),crystal)
    ring((0,0,.97),.30,.025,brass)
def sigil():
    C((0,0,.025),1.02,1.02,.05,indigo,24)
    ring((0,0,.065),.92,.027,brass)
    ring((0,0,.068),.61,.018,crystal)
    for i in range(8):
        t=i*math.tau/8
        L((.26*math.cos(t),.26*math.sin(t),.07),(.83*math.cos(t),.83*math.sin(t),.07),.023,.012,brass)
    S((0,0,.12),(.18,.18,.05),crystal)
def reliquary():
    B((0,0,.09),(1.12,.84,.18),cream)
    C((0,0,.43),.27,.39,.50,lapis,8)
    B((0,0,.77),(.92,.65,.18),brass)
    B((0,0,.96),(.71,.50,.22),indigo)
    for x in [-.33,.33]:
        B((x,0,.99),(.065,.55,.26),brass)
    S((0,0,1.15),(.12,.12,.20),crystal)
rows=[]
for name,fn in [('arch',arch),('beacon',beacon),('sigil',sigil),('reliquary',reliquary)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop('proving_'+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('PROVING_ASSETS',rows,flush=True)
