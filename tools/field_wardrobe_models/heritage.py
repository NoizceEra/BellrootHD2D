"""Trade, festival, winter and ceremonial designs on the original frog rig."""
import math
import bpy
ITEMS={
 "top":{"reedmerchant-vest":"Reedmerchant Vest","fishermans-oilcoat":"Fisherman's Oilcoat","snowbough-parka":"Snowbough Parka","lantern-guard":"Lantern Guard","ember-sentinel":"Ember Sentinel","cloudpilgrim-mantle":"Cloudpilgrim Mantle"},
 "head":{"reedbrim-hat":"Reedbrim Hat","snowbough-bonnet":"Snowbough Bonnet","sunbell-diadem":"Sunbell Diadem"},
 "pants":{"fisher-waders":"Fisher Waders"},
 "feet":{"snowbough-boots":"Snowbough Boots"},
 "staff":{"starbloom-scepter":"Starbloom Scepter","amberglass-sword":"Amberglass Sword","reedharvest-hook":"Reedharvest Hook","bellfoundry-maul":"Bellfoundry Maul","silverwing-bow":"Silverwing Bow"}
}
WEAPONS={"starbloom-scepter":"cast","amberglass-sword":"melee","reedharvest-hook":"melee","bellfoundry-maul":"heavy","silverwing-bow":"shoot"}
def build(rig,label,rh,pose):
    ball,box,cone,rod,pivot=rh.ball,rh.box,rh.cone,rh.rod,rh.pivot
    t,h,w=rig["torso"],rig["head"],rig["weapon"]
    ivory=(232,219,183); flax=(190,157,95); dark=(47,42,44); brown=(112,70,43)
    gold=(236,177,76); amber=(216,112,48); teal=(42,115,120); green=(62,96,70)
    blue=(72,104,151); ice=(178,211,224); cream=(249,235,211)
    copper=(151,83,48); plum=(94,64,115); steel=(104,127,135); coal=(52,58,69)
    def chain(parent,points,r,c):
        for a,b in zip(points,points[1:]):rod(parent,a,b,r,c)
    def panel(parent,verts,c):
        mesh=bpy.data.meshes.new("heritage panel")
        mesh.from_pydata(verts,[],[tuple(range(len(verts)))])
        mesh.update();o=bpy.data.objects.new("heritage panel",mesh)
        bpy.context.collection.objects.link(o);o.parent=parent;mesh.materials.append(rh.toon(c))
    def base(c,trim,r=.36):
        cone(t,(0,0,.23),r,.255,.47,c)
        cone(t,(0,0,.025),r+.015,r,.055,trim)
        for s in ("l","r"):rod(rig["arm_"+s],(0,0,-.02),(0,-.02,-.19),.107,c)
        cone(t,(0,0,.125),r+.02,r+.01,.055,brown)
        box(t,(0,-r,.125),(.13,.045,.085),gold)
    def trim(s,c):
        rod(t,(s*.19,-.245,.445),(s*.06,-.34,.12),.025,c)
    # Merchant: wide vest, striped apron, stacked trade pouches and ledger.
    base(plum,flax)
    for s in (-1,1):
        trim(s,gold)
        box(t,(s*.24,-.20,.10),(.15,.18,.19),brown)
        box(t,(s*.24,-.30,.155),(.16,.04,.09),flax)
    for x in (-.10,0,.10):
        box(t,(x,-.36,.04),(.055,.035,.20),ivory)
    box(t,(.27,.20,.27),(.23,.14,.26),teal)
    box(t,(.27,.28,.27),(.18,.022,.22),ivory)
    label("reedmerchant-vest")
    # Fisherman: rain cape and rolled net on the back, broad oilcloth collar.
    base((58,104,108),flax)
    cone(t,(0,0,.45),.35,.24,.12,flax)
    for s in (-1,1):
        panel(t,[(0,.18,.46),(s*.29,.18,.42),(s*.39,.31,.02),(s*.15,.38,-.08),(0,.34,-.08)],teal)
        rod(t,(s*.23,-.24,.44),(s*.30,-.28,.025),.022,ivory)
    rod(t,(-.24,.30,.35),(.24,.30,.35),.105,brown)
    for x in (-.17,-.08,.01,.10,.19):rod(t,(x,.385,.25),(x,.385,.45),.016,flax)
    box(t,(.32,0,.12),(.13,.17,.18),brown)
    label("fishermans-oilcoat")
    # Winter coat: bulky padded body, cream fur lining, mitten cuffs.
    base(blue,cream,.395)
    for z in (.09,.20,.31):
        cone(t,(0,0,z),.395,.35,.045,ice)
    for s in (-1,1):
        ball(t,(s*.27,-.08,.46),(.15,.15,.12),cream)
        ball(rig["arm_l" if s==1 else "arm_r"],(0,0,-.20),(.133,.128,.085),cream)
    rod(t,(0,-.387,.04),(0,-.28,.45),.032,cream)
    box(t,(.23,-.28,.10),(.15,.06,.12),brown)
    label("snowbough-parka")
    # Lantern patrol: angular bronze plates, glowing chest marker, side lamp.
    base(coal,copper)
    for s in (-1,1):
        box(t,(s*.18,-.275,.33),(.26,.115,.22),steel,(0,s*.13,0))
        box(t,(s*.33,.015,.46),(.19,.28,.13),copper)
        box(t,(s*.18,-.33,.14),(.23,.07,.08),gold)
    box(t,(0,-.35,.32),(.12,.055,.15),gold)
    ball(t,(0,-.40,.32),(.048,.026,.062),amber,True)
    rod(t,(.30,.02,.31),(.36,.02,.18),.025,gold)
    box(t,(.36,.02,.12),(.12,.12,.13),copper)
    ball(t,(.36,0,.12),(.054,.059,.05),gold,True)
    label("lantern-guard")
    # Ember sentinel: dark red lamellar, obsidian shoulder ridges, tabard.
    base((115,45,42),coal)
    for s in (-1,1):
        for z in (.14,.24,.34):
            box(t,(s*.16,-.28,z),(.27,.12,.085),coal)
            rod(t,(s*.06,-.35,z),(s*.26,-.33,z),.017,amber)
        ball(t,(s*.34,.01,.45),(.16,.17,.115),coal)
        cone(t,(s*.34,.01,.57),.073,.012,.16,amber)
    panel(t,[(-.16,-.35,.13),(.16,-.35,.13),(.21,-.39,-.12),(-.21,-.39,-.12)],(148,49,41))
    ball(t,(0,-.37,.37),(.07,.032,.075),amber,True)
    label("ember-sentinel")
    # Cloud pilgrim: airy split mantle with layered feather-shaped panels.
    base(ice,ivory)
    for s in (-1,1):
        for i in range(3):
            x=s*(.15+.075*i)
            o=ball(t,(x,.08,.41-.055*i),(.11,.18,.065),ivory if i%2 else blue)
            o.rotation_euler=(.1,s*.25,0)
        panel(t,[(0,.20,.43),(s*.31,.20,.45),(s*.40,.30,.12),(s*.26,.38,-.16),(0,.35,-.08)],blue)
        trim(s,gold)
    ball(t,(0,-.33,.39),(.07,.04,.08),ice,True)
    label("cloudpilgrim-mantle")
    # Open face headwear, all above stock eyes.
    cone(h,(0,.025,.61),.52,.42,.047,flax)
    cone(h,(0,.035,.665),.28,.18,.115,brown)
    for i in range(8):
        a=i*math.tau/8
        rod(h,(.30*math.cos(a),.20*math.sin(a),.62),(.44*math.cos(a),.30*math.sin(a),.615),.014,ivory)
    label("reedbrim-hat")
    ball(h,(0,.035,.64),(.30,.25,.15),blue)
    for i in range(10):
        a=i*math.tau/10
        ball(h,(.30*math.cos(a),.21*math.sin(a),.60),(.075,.065,.055),cream)
    ball(h,(0,.03,.80),(.085,.08,.075),cream)
    label("snowbough-bonnet")
    for i in range(9):
        a=i*math.tau/9
        ball(h,(.32*math.cos(a),.21*math.sin(a),.603),(.08,.05,.04),gold)
    for i in range(5):
        a=math.pi+math.pi*i/4
        cone(h,(.30*math.cos(a),.23*math.sin(a),.65),.035,.006,.12,gold)
    ball(h,(0,-.25,.665),(.067,.033,.075),amber,True)
    label("sunbell-diadem")
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.02,0,-.13),(.13,.125,.18),teal)
        cone(leg,(s*.02,0,-.20),.13,.12,.06,flax)
    label("fisher-waders")
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.03,-.15,-.30),(.16,.24,.09),brown)
        ball(leg,(s*.025,-.055,-.21),(.14,.12,.06),cream)
        box(leg,(s*.025,-.17,-.24),(.18,.06,.04),gold)
    label("snowbough-boots")
    if pose=="cast":
        rod(w,(0,0,-.43),(0,0,.58),.042,plum)
        for i in range(5):
            a=i*math.tau/5
            rod(w,(0,0,.63),(.14*math.cos(a),.14*math.sin(a),.72),.035,gold)
        ball(w,(0,0,.72),(.095,.095,.11),ice,True)
        label("starbloom-scepter")
    if pose=="melee":
        w.scale=(.70,.70,.70)
        rod(w,(0,0,-.14),(0,0,.18),.046,brown)
        rod(w,(-.14,0,.16),(.14,0,.16),.04,gold)
        cone(w,(0,0,.50),.087,.006,.65,amber)
        rod(w,(0,-.07,.19),(0,-.015,.77),.014,ivory)
        label("amberglass-sword")
        rod(w,(0,0,-.35),(0,0,.46),.052,brown)
        chain(w,[(0,0,.42),(.16,0,.57),(.23,0,.70),(.16,0,.82),(0,0,.85),(-.10,0,.77)],.04,steel)
        cone(w,(-.10,0,.73),.042,.005,.11,ivory)
        for z in (-.2,-.12,.22):cone(w,(0,0,z),.062,.06,.036,flax)
        label("reedharvest-hook")
    if pose=="heavy":
        w.scale=(.65,.65,.65)
        rod(w,(0,0,-.48),(0,0,.51),.062,brown)
        cone(w,(0,0,.60),.25,.19,.30,copper,(0,math.pi/2,0))
        for x in (-.15,.15):cone(w,(x,0,.60),.23,.23,.055,gold,(0,math.pi/2,0))
        ball(w,(0,-.18,.60),(.10,.05,.10),amber,True)
        label("bellfoundry-maul")
    if pose=="shoot":
        bow=rig["bow"]
        pts=[(0,.16-.24*math.cos(a),.56*math.sin(a)) for a in [-1.35+i*.45 for i in range(7)]]
        chain(bow,pts,.035,blue)
        rod(bow,pts[0],pts[-1],.009,ivory)
        for _,y,z in pts[1:-1:2]:
            ball(bow,(0,y,z),(.035,.084,.069),ice)
        label("silverwing-bow")
