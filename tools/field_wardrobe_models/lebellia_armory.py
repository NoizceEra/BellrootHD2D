"""Original capital weapon geometry on Cloudgrove-era stock combat pivots."""
import math
ITEMS={"staff":{"lebellia-heartroot-scepter":"Heartroot Scepter","lebellia-crownblade":"Crownblade","lebellia-bannerbow":"Bannerbow","lebellia-council-maul":"Council Maul","lebellia-charterhook":"Charterhook"}}
WEAPONS={"lebellia-heartroot-scepter":"cast","lebellia-crownblade":"melee","lebellia-bannerbow":"shoot","lebellia-council-maul":"heavy","lebellia-charterhook":"melee"}
def build(rig,label,rh,pose):
    ball,box,cone,rod=rh.ball,rh.box,rh.cone,rh.rod
    w=rig["weapon"]
    gold=(224,173,78); ivory=(242,224,183); lapis=(53,85,153); steel=(154,187,196); bronze=(153,104,62); ink=(41,49,71); burg=(126,49,78)
    def chain(parent,points,r,c):
        for a,b in zip(points,points[1:]):rod(parent,a,b,r,c)
    if pose=="cast":
        rod(w,(0,0,-.43),(0,0,.53),.043,burg)
        for z in [-.30,.16,.48]:cone(w,(0,0,z),.058,.058,.04,gold)
        for i in range(5):
            a=i*math.tau/5
            rod(w,(0,0,.52),(.12*math.cos(a),.12*math.sin(a),.66),.028,gold)
            ball(w,(.12*math.cos(a),.12*math.sin(a),.66),(.036,.036,.045),ivory)
        ball(w,(0,0,.67),(.09,.09,.105),lapis)
        label("lebellia-heartroot-scepter")
    if pose=="melee":
        w.scale=(.70,.70,.70)
        rod(w,(0,0,-.14),(0,0,.18),.043,ink)
        rod(w,(-.14,0,.16),(.14,0,.16),.038,gold)
        box(w,(0,0,.14),(.10,.08,.08),lapis)
        cone(w,(0,0,.47),.081,.006,.60,steel)
        rod(w,(0,-.068,.20),(0,-.013,.73),.013,lapis)
        label("lebellia-crownblade")
        rod(w,(0,0,-.35),(0,0,.43),.048,burg)
        chain(w,[(0,0,.40),(.14,0,.53),(.20,0,.68),(.13,0,.79),(0,0,.82),(-.10,0,.74)],.038,steel)
        cone(w,(-.10,0,.70),.039,.005,.10,gold)
        for z in [-.22,.12,.37]:cone(w,(0,0,z),.063,.06,.035,gold)
        ball(w,(.18,-.03,.64),(.052,.032,.05),lapis)
        label("lebellia-charterhook")
    if pose=="heavy":
        w.scale=(.65,.65,.65)
        rod(w,(0,0,-.48),(0,0,.48),.06,ink)
        box(w,(0,0,.57),(.38,.29,.27),bronze)
        for x in [-.15,.15]:box(w,(x,0,.57),(.07,.34,.31),gold)
        ball(w,(0,-.16,.57),(.076,.03,.084),lapis)
        label("lebellia-council-maul")
    if pose=="shoot":
        bow=rig["bow"]
        pts=[(0,.16-.24*math.cos(a),.54*math.sin(a)) for a in [-1.35+i*.45 for i in range(7)]]
        chain(bow,pts,.035,lapis)
        rod(bow,pts[0],pts[-1],.009,ivory)
        for _,y,z in pts[1:-1:2]:ball(bow,(0,y,z),(.035,.070,.064),gold)
        label("lebellia-bannerbow")
