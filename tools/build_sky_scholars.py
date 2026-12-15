import sys, pathlib, json, os
repo,out=map(pathlib.Path,sys.argv[sys.argv.index('--')+1:])
src=repo/'tools/build_capital_species_3d.py'
__file__=str(src)
code=src.read_text(encoding='utf-8').split("selected=set(sys.argv")[0]
code=code.replace("OUT=ROOT/'art/capital_species_3d';OUT.mkdir(exist_ok=True)","OUT=out;OUT.mkdir(exist_ok=True)")
code=code.replace("animated=name.startswith(", "animated=name.startswith('sky_') or name.startswith(",1)
assert "animated=name.startswith('sky_')" in code
exec(code)
base_clothes=clothes
def clothes(rig,kind,cloth,trim,role):
    base_clothes(rig,kind,cloth,trim,'scribe' if role in ('historian','archivist') else 'courier' if role in ('explorer','archaeologist') else 'council')
    t,h=rig['torso'],rig['head']; gold=(230,190,112); ivory=(242,228,197); ink=(50,49,72); leather=(115,79,51)
    if role=='wizard':
        a.cone(h,(0,.05,.62),.34,.28,.11,trim)
        a.cone(h,(0,.06,.88),.25,.025,.48,cloth,(0,-.18,0))
        a.rod(t,(.58,-.11,-.23),(.58,-.11,1.22),.035,leather)
        a.ball(t,(.58,-.11,1.25),(.13,.13,.13),trim)
        a.ball(t,(.58,-.11,1.32),(.071,.072,.095),(118,197,224))
    elif role=='sage':
        for s in (-1,1):
            a.ball(t,(s*.31,-.07,.48),(.19,.22,.13),cloth)
            a.box(t,(s*.20,-.44,.24),(.11,.065,.52),trim,(0,0,s*.12))
        a.ball(h,(0,.06,.54),(.28,.25,.11),ivory)
        a.ball(h,(0,-.15,.55),(.075,.042,.07),trim)
    elif role=='archivist':
        a.box(t,(0,.40,.32),(.38,.16,.52),ink)
        for i in range(3):
            a.box(t,(-.12+i*.12,.50,.32),(.065,.05,.42),[trim,ivory,cloth][i])
        a.rod(t,(-.32,.34,.02),(-.32,.34,.62),.055,ivory)
        a.ball(t,(-.32,.34,.62),(.07,.07,.04),gold)
    elif role=='historian':
        a.box(t,(.20,-.51,.28),(.27,.12,.37),leather,(0,0,-.12))
        a.box(t,(.20,-.58,.28),(.23,.024,.30),ivory,(0,0,-.12))
        for z in (.19,.26,.33):a.box(t,(.20,-.598,z),(.16,.013,.018),ink)
        a.rod(t,(-.37,-.42,.05),(-.22,-.43,.55),.028,trim)
    elif role=='archaeologist':
        a.ball(h,(0,.05,.53),(.36,.33,.075),leather)
        a.ball(h,(0,.06,.63),(.23,.21,.14),cloth)
        a.box(t,(0,.39,.27),(.47,.27,.43),leather)
        a.rod(t,(.50,.24,-.17),(.50,.24,.67),.032,leather)
        a.rod(t,(.32,.24,.65),(.67,.24,.65),.039,trim)
        a.box(t,(-.36,-.15,.10),(.18,.16,.23),leather)
    elif role=='royal':
        a.cone(h,(0,.07,.57),.32,.29,.09,gold)
        for x in (-.22,0,.22):
            a.cone(h,(x,.02,.69),.065,.012,.17,gold)
            a.ball(h,(x,-.035,.76),(.045,.035,.045),trim)
        a.box(t,(0,.33,.20),(.64,.12,.64),cloth)
        for s in (-1,1):a.rod(t,(s*.31,.40,-.10),(s*.31,.40,.50),.028,gold)
        a.ball(t,(0,-.48,.50),(.12,.065,.11),gold)
    elif role=='explorer':
        a.box(t,(0,.40,.25),(.42,.30,.43),leather)
        a.rod(t,(-.25,.46,.47),(.25,.46,.47),.085,ivory)
        a.rod(t,(.40,-.23,.47),(.62,-.23,.58),.055,trim)
        a.ball(h,(0,.06,.53),(.29,.24,.10),cloth)
    elif role=='astronomer':
        a.cone(h,(0,.05,.60),.30,.25,.10,trim)
        a.rod(t,(.49,-.13,.10),(.49,-.13,.87),.032,ink)
        a.ball(t,(.49,-.13,.91),(.14,.11,.14),gold)
        a.ball(t,(.49,-.24,.91),(.10,.035,.10),(92,151,191))
        for s in (-1,1):a.box(t,(s*.19,-.44,.35),(.08,.05,.40),trim,(0,0,s*.12))
rows=[
('sky_wizard','owl','344b87','dab873','wizard'),
('sky_sage','owl','64817a','ead7a1','sage'),
('sky_archivist','owl','5d477a','d8bd91','archivist'),
('sky_historian','owl','8b594e','edc68a','historian'),
('sky_archaeologist','owl','89754c','d8d0a7','archaeologist'),
('sky_royal','owl','512d64','e4c47c','royal'),
('sky_explorer','owl','3f778e','e2c28e','explorer'),
('sky_astronomer','owl','324c67','a2d7df','astronomer')]
results=[]
for row in rows:
    r=build(*row);results.append(r);print('CLOUDGROVE_MODEL',r,flush=True)
(OUT/'manifest.json').write_text(json.dumps(results,indent=2)+'\n',encoding='utf8')
