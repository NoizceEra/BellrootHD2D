extends RefCounted
## District identity: decor and greenery so the twelve inner districts read differently.
## Visual only. Everything is baked into one vertex-coloured mesh (plus one glow surface)
## per 30 m cell, so it costs a handful of draw calls and no colliders, lights or art files.
const CENTER:=Vector3(420,0,0)
const CELL:=30.0
const Ward:=preload("res://scripts/lebellia_ward_life.gd")
const Civic:=preload("res://scripts/lebellia_civic_life.gd")
const Population:=preload("res://scripts/lebellia_population.gd")
const Eco:=preload("res://scripts/settlement_ecosystem.gd")
const Activity:=preload("res://scripts/settlement_activity_data.gd")
const LAYOUT_PATH:="res://content/regions/lebellia.json"
## Banner or trim colour, then flower colour.
const ACCENT:={
	"crown":["a8433f","f0d27a"],"archive":["6f5aa8","c9b6ee"],"guild":["2f7f86","9fe0e4"],
	"market":["c2603f","ffb45c"],"artisan":["c39236","ffe08a"],"garden":["5c9a48","f5a6cf"],
	"transit":["3d8b8f","b6e4f0"],"lodge":["a9505a","ff9c9c"],"embassy":["7d5fa0","dcb3f2"],
	"exchange":["9c7a38","f4cf6a"],"watch":["5d7488","e8eef4"],"commons":["6d8f43","fff0b0"]
}
const WOOD:=Color("75533a")
const DARK:=Color("4a3830")
const PALE:=Color("b58c5c")
const STONE:=Color("9a9488")
const IRON:=Color("4d525c")
const GOLD:=Color("d6b25c")
const CLOTH:=Color("eadfc4")
const LEAF:=Color("4f8340")
const LEAF2:=Color("6a9c48")
const SOIL:=Color("5a4233")
const WATER:=Color("5fa7c4")
const FLAME:=Color("ffc46a")
## Inner districts with four houses: keep their two crossing lanes open.
const BLOCKS:=["archive","guild","market","artisan","lodge"]

class Bake:
	var lite:=false
	var cells:Dictionary={}
	var shapes:Dictionary={}
	var buildings:Array=[]
	var npcs:Array=[]
	var segments:Array=[]
	var points:Array=[]
	var blocks:Array[Vector2]=[]
	## Footprints of everything standing on the ground: [x, z, radius]. Read by QA.
	var placed:Array=[]
	var pieces:=0

	## Hand-built low-poly solids, one unit across. Far cheaper than PrimitiveMesh
	## sphere and cylinder, and boxes leave out the underside nobody can see.
	func _shape(kind:String)->Array:
		if not shapes.has(kind):
			var v:=PackedVector3Array()
			var n:=PackedVector3Array()
			var index:=PackedInt32Array()
			if kind=="box":
				for face in [Vector3.UP,Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT]:
					var side:Vector3=Vector3.RIGHT if face.y!=0 else Vector3.UP.cross(face)
					var up:Vector3=face.cross(side)
					var base:=v.size()
					for q in [-side-up,side-up,side+up,-side+up]:
						v.append((face+q)*.5)
						n.append(face)
					index.append_array([base,base+2,base+1,base,base+3,base+2])
			else:
				var sides:=5
				var ring:Array[Vector3]=[]
				for i in sides:
					var a:=TAU*i/sides
					ring.append(Vector3(cos(a),0,sin(a)))
				if kind=="ball":
					for r in ring:
						v.append(r*.56)
						n.append(r)
					v.append_array([Vector3(0,.52,0),Vector3(0,-.52,0)])
					n.append_array([Vector3.UP,Vector3.DOWN])
					for i in sides:
						var j:=(i+1)%sides
						index.append_array([sides,i,j,sides+1,j,i])
				else:
					var top:=0.04 if kind=="cone" else .5
					for r in ring:
						v.append_array([r*.5+Vector3(0,-.5,0),r*top+Vector3(0,.5,0)])
						n.append_array([r,(r+Vector3(0,.5,0)) if kind=="cone" else r])
					for i in sides:
						var j:=(i+1)%sides
						index.append_array([i*2,i*2+1,j*2,j*2,i*2+1,j*2+1])
					var cap:=v.size()
					for r in ring:
						v.append(r*top+Vector3(0,.5,0))
						n.append(Vector3.UP)
					for i in range(1,sides-1):index.append_array([cap,cap+i,cap+i+1])
			shapes[kind]=[v,n,index]
		return shapes[kind]

	func add(kind:String,at:Vector3,size:Vector3,color:Color,basis:=Basis.IDENTITY,glow:=false)->void:
		var key:=Vector2i(floori(at.x/CELL),floori(at.z/CELL))
		if not cells.has(key):cells[key]=[{},{}]
		var surface:Dictionary=cells[key][1 if glow and not lite else 0]
		if surface.is_empty():
			surface.v=PackedVector3Array()
			surface.n=PackedVector3Array()
			surface.c=PackedColorArray()
			surface.i=PackedInt32Array()
		var source:=_shape(kind)
		var origin:=at-Vector3((key.x+.5)*CELL,0,(key.y+.5)*CELL)
		var place:=Transform3D(basis*Basis.from_scale(size),origin)
		var base:int=surface.v.size()
		var verts:PackedVector3Array=source[0]
		surface.v.append_array(place*verts)
		# Inverse-transpose keeps lighting right under uneven scale.
		var normals:PackedVector3Array=source[1]
		surface.n.append_array(Transform3D(basis*Basis.from_scale(Vector3.ONE/size),Vector3.ZERO)*normals)
		var shades:=PackedColorArray()
		shades.resize(verts.size())
		shades.fill(color)
		surface.c.append_array(shades)
		var index:PackedInt32Array=source[2].duplicate()
		for k in index.size():index[k]+=base
		surface.i.append_array(index)
		pieces+=1

	func box(at:Vector3,size:Vector3,color:Color,yaw:=0.0,glow:=false)->void:
		add("box",at,size,color,Basis(Vector3.UP,yaw),glow)
	func cyl(at:Vector3,wide:float,high:float,color:Color,glow:=false)->void:
		add("cyl",at,Vector3(wide,high,wide),color,Basis.IDENTITY,glow)
	func ball(at:Vector3,size:Vector3,color:Color,glow:=false)->void:
		add("ball",at,size,color,Basis.IDENTITY,glow)
	func cone(at:Vector3,wide:float,high:float,color:Color)->void:
		add("cone",at,Vector3(wide,high,wide),color)

	## True when a ground footprint stays off roads, doors, services and walking circuits.
	func clear(x:float,z:float,r:float)->bool:
		if absf(x)+r>71.6 or absf(z)+r>65.6:return false
		if absf(absf(x)-19.0)<2.5+r or absf(absf(z)-18.0)<2.5+r:return false
		if absf(absf(x)-57.0)<2.0+r or absf(absf(z)-52.0)<2.0+r:return false
		if absf(x)<4.0+r or (absf(x)<24.0 and absf(z)<6.0):return false
		var p:=Vector2(x,z)
		for c in blocks:
			if absf(x-c.x)<14.9 and absf(z-c.y)<12.9 and (absf(x-c.x)<3.6 or absf(z-c.y)<3.0):return false
		for b:Dictionary in buildings:
			var bx:=float(b.x)
			var bz:=float(b.z)
			var front:=bz+float(b.d)/2.0
			if absf(x-bx)<float(b.w)/2.0+r-.05 and absf(z-bz)<float(b.d)/2.0+r-.05:return false
			if absf(x-bx)<1.3+r and z+r>front and z-r<front+4.0:return false
		for n:Vector2 in npcs:
			if p.distance_to(n)<2.5+r:return false
		for n:Vector2 in points:
			if p.distance_to(n)<4.0+r:return false
		# Ward pocket is 2.7 x 2.1; the extra width allows for its resident stepping aside.
		for row:Array in Ward.WARDS:
			var w:Vector2=row[2]
			if absf(x-w.x)<2.6+r and absf(z-w.y)<1.3+r:return false
		for s:Array in segments:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,s[0],s[1]))<1.3+r:return false
		return true

	func spot(x:float,z:float,r:float)->bool:
		if not clear(x,z,r):return false
		for other:Array in placed:
			if Vector2(x,z).distance_to(Vector2(other[0],other[1]))<r+float(other[2])-.1:return false
		placed.append([x,z,r])
		return true

	# ---- props. Each takes the ground point it stands on. ----
	func shrub(p:Vector3,flower:Color,s:=1.0)->void:
		ball(p+Vector3(0,.27*s,0),Vector3(.72,.58,.68)*s,LEAF)
		ball(p+Vector3(.2*s,.45*s,.06*s),Vector3(.42,.38,.4)*s,LEAF2)
		if not lite:
			for o in [Vector3(-.18,.55,.18),Vector3(.22,.66,.1)]:
				ball(p+o*s,Vector3.ONE*.15*s,flower)
	func flowers(p:Vector3,long:float,deep:float,color:Color)->void:
		box(p+Vector3(0,.07,0),Vector3(long,.14,deep),SOIL)
		box(p+Vector3(0,.16,0),Vector3(long-.14,.07,deep-.14),LEAF)
		var count:=int(maxf(long,deep)/(.7 if lite else .45))
		for i in count:
			var t:=(float(i)+.5)/count-.5
			var o:=Vector3(t*long,0,.12*(i%3-1)) if long>deep else Vector3(.12*(i%3-1),0,t*deep)
			ball(p+o+Vector3(0,.27,0),Vector3(.26,.2,.26),color if i%4 else CLOTH)
			ball(p+o*.6+Vector3(.1 if long<=deep else 0.0,.23,0 if long<=deep else .16),Vector3(.2,.16,.2),LEAF2 if i%2 else color)
	func topiary(p:Vector3)->void:
		cyl(p+Vector3(0,.22,0),.62,.44,STONE)
		cyl(p+Vector3(0,.6,0),.12,.36,DARK)
		ball(p+Vector3(0,.88,0),Vector3(.7,.62,.7),LEAF)
		ball(p+Vector3(0,1.31,0),Vector3(.44,.4,.44),LEAF2)
	func crate(p:Vector3,s:float,yaw:=0.0)->void:
		box(p+Vector3(0,s*.5,0),Vector3.ONE*s,PALE,yaw)
		box(p+Vector3(0,s*.5,0),Vector3(s*1.05,s*.16,s*1.05),WOOD,yaw)
	func barrel(p:Vector3)->void:
		cyl(p+Vector3(0,.4,0),.62,.8,WOOD)
		for y in [.18,.62]:cyl(p+Vector3(0,y,0),.66,.07,IRON)
	func produce(p:Vector3,fruit:Color)->void:
		for i in 2:
			var o:=Vector3(0,0,(float(i)-.5)*.72)
			box(p+o+Vector3(0,.22,0),Vector3(.66,.44,.62),PALE)
			for j in (3 if lite else 4):
				ball(p+o+Vector3(-.14+.28*(j%2),.49,-.13+.26*int(j/2.0)),Vector3.ONE*.24,fruit if i==0 else LEAF2)
		if not lite:
			ball(p+Vector3(0,.66,0),Vector3(.42,.46,.42),CLOTH)
	func parcels(p:Vector3)->void:
		crate(p,.62,.1)
		crate(p+Vector3(.08,.62,0),.42,-.3)
		box(p+Vector3(.05,.2,.6),Vector3(.5,.4,.36),CLOTH,.4)
		box(p+Vector3(.05,.2,.6),Vector3(.52,.08,.38),Color("a8433f"),.4)
	func books(p:Vector3,accent:Color)->void:
		for y in [.3,.82]:box(p+Vector3(0,y,0),Vector3(.62,.07,1.3),WOOD)
		for z in [-.62,.62]:box(p+Vector3(0,.55,z),Vector3(.62,1.1,.08),DARK)
		var tints:=[accent,Color("a8433f"),Color("3d7a6a"),CLOTH,GOLD]
		for i in (5 if lite else 10):
			var row:=i%2
			var z:=-.46+.23*int(i/2.0)
			box(p+Vector3(0,.53+.52*row,z),Vector3(.42,.34+.04*(i%3),.15),tints[i%5])
	func bench(p:Vector3,along_z:bool)->void:
		var yaw:=PI/2 if along_z else 0.0
		var turn:=Basis(Vector3.UP,yaw)
		box(p+Vector3(0,.4,0),Vector3(1.4,.1,.46),PALE,yaw)
		box(p+turn*Vector3(0,.72,-.2),Vector3(1.4,.3,.07),WOOD,yaw)
		for x in [-.58,.58]:box(p+turn*Vector3(x,.2,0),Vector3(.1,.4,.42),DARK,yaw)
	func weapons(p:Vector3)->void:
		for y in [.45,.95]:box(p+Vector3(0,y,0),Vector3(.1,.09,1.3),WOOD)
		for z in [-.66,.66]:box(p+Vector3(0,.6,z),Vector3(.14,1.2,.12),DARK)
		for i in 4:
			var z:=-.42+.28*i
			cyl(p+Vector3(.09,.75,z),.06,1.4,PALE)
			if i%2:cone(p+Vector3(.09,1.56,z),.17,.24,Color("c8d0da"))
			else:box(p+Vector3(.09,1.42,z),Vector3(.07,.2,.26),IRON)
	func dummy(p:Vector3,accent:Color)->void:
		cyl(p+Vector3(0,.06,0),.62,.12,DARK)
		cyl(p+Vector3(0,.5,0),.14,.9,WOOD)
		cyl(p+Vector3(0,.95,0),.46,.6,Color("c9a35e"))
		box(p+Vector3(0,1.08,0),Vector3(1.0,.1,.1),WOOD)
		ball(p+Vector3(0,1.42,0),Vector3(.34,.34,.34),Color("c9a35e"))
		cyl(p+Vector3(0,.92,.24),.24,.08,accent)
	func anvil(p:Vector3)->void:
		cyl(p+Vector3(0,.24,0),.56,.48,WOOD)
		box(p+Vector3(0,.56,0),Vector3(.3,.18,.34),IRON)
		box(p+Vector3(0,.72,0),Vector3(.72,.16,.38),IRON)
		add("cone",p+Vector3(.5,.72,0),Vector3(.2,.34,.2),IRON,Basis(Vector3.BACK,-PI/2))
		box(p+Vector3(-.12,.85,0),Vector3(.3,.11,.14),Color("8b93a0"),.5)
		box(p+Vector3(.1,.83,.04),Vector3(.5,.06,.06),PALE,.5)
	func kiln(p:Vector3)->void:
		box(p+Vector3(0,.45,0),Vector3(.95,.9,.9),Color("9c5945"))
		ball(p+Vector3(0,.9,0),Vector3(.95,.7,.9),Color("b46a50"))
		box(p+Vector3(0,.4,.44),Vector3(.44,.42,.06),DARK)
		box(p+Vector3(0,.34,.47),Vector3(.3,.24,.04),FLAME,0.0,true)
		cyl(p+Vector3(-.25,1.45,-.2),.26,.7,Color("7a4638"))
	func glass(p:Vector3)->void:
		for y in [.55,1.05]:box(p+Vector3(0,y,0),Vector3(.45,.07,1.2),PALE)
		for z in [-.57,.57]:box(p+Vector3(0,.55,z),Vector3(.45,1.1,.07),WOOD)
		var tints:=[Color("7fd4cf"),Color("e8a84c"),Color("a98be0"),Color("8fd07a")]
		for i in 8:
			var at:=p+Vector3(0,.75+.5*(i%2),-.4+.27*int(i/2.0))
			ball(at,Vector3(.2,.26,.2),tints[i%4])
			cyl(at+Vector3(0,.16,0),.07,.12,tints[i%4])
	func woodpile(p:Vector3)->void:
		var lie:=Basis(Vector3.BACK,PI/2)
		for row in 3:
			for i in 5-row:
				var z:float=-.52+.26*i+.13*row
				add("cyl",p+Vector3(0,.13+.22*row,z),Vector3(.25,.66,.25),WOOD if (i+row)%2 else PALE,lie)
	func tea(p:Vector3,accent:Color)->void:
		cyl(p+Vector3(0,.3,0),.12,.6,DARK)
		cyl(p+Vector3(0,.62,0),.86,.07,CLOTH)
		ball(p+Vector3(-.1,.76,0),Vector3(.24,.2,.24),accent)
		for z in [-.14,.18]:cyl(p+Vector3(.18,.71,z),.11,.1,Color("7fb0c4"))
		for o in [Vector3(0,0,-.62),Vector3(0,0,.62)]:
			cyl(p+o+Vector3(0,.21,0),.38,.42,WOOD)
			cyl(p+o+Vector3(0,.45,0),.42,.07,accent)
	func lamp(p:Vector3,arm:=0.0)->void:
		cyl(p+Vector3(0,.08,0),.32,.16,STONE)
		cyl(p+Vector3(0,1.0,0),.1,1.9,DARK)
		box(p+Vector3(arm,2.05,0),Vector3(.3,.34,.3),FLAME,0.0,true)
		cone(p+Vector3(arm,2.34,0),.52,.24,DARK)
	func flag(p:Vector3,color:Color,stripe:Color)->void:
		cyl(p+Vector3(0,.12,0),.46,.24,STONE)
		cyl(p+Vector3(0,1.45,0),.09,2.7,PALE)
		ball(p+Vector3(0,2.86,0),Vector3.ONE*.18,GOLD)
		box(p+Vector3(.44,2.42,0),Vector3(.8,.56,.05),color)
		box(p+Vector3(.44,2.42,0),Vector3(.82,.14,.07),stripe)
	func cairn(p:Vector3)->void:
		ball(p+Vector3(0,.2,0),Vector3(.78,.44,.72),STONE)
		ball(p+Vector3(.04,.52,0),Vector3(.56,.32,.5),Color("837f76"))
		ball(p+Vector3(-.02,.77,0),Vector3(.36,.24,.34),STONE)
		ball(p+Vector3(.02,.95,0),Vector3(.2,.16,.2),CLOTH)
	func chart(p:Vector3)->void:
		for x in [-.55,.55]:
			for z in [-.3,.3]:box(p+Vector3(x,.35,z),Vector3(.09,.7,.09),DARK)
		box(p+Vector3(0,.74,0),Vector3(1.35,.09,.82),WOOD)
		box(p+Vector3(0,.8,0),Vector3(1.0,.02,.62),CLOTH)
		box(p+Vector3(-.15,.815,.02),Vector3(.55,.01,.05),Color("3d7a6a"),.6)
		add("cyl",p+Vector3(.38,.9,-.12),Vector3(.13,.55,.13),GOLD,Basis(Vector3.BACK,PI/2.6))
	func brazier(p:Vector3)->void:
		for x in [-.2,.2]:box(p+Vector3(x,.3,0),Vector3(.08,.62,.08),IRON)
		cyl(p+Vector3(0,.68,0),.66,.22,IRON)
		cone(p+Vector3(-.08,.98,0),.34,.5,FLAME)
		ball(p+Vector3(.1,.86,.05),Vector3(.26,.3,.26),Color("ff8a48"),true)
	func wagon(p:Vector3)->void:
		box(p+Vector3(0,.52,0),Vector3(1.1,.14,1.75),WOOD)
		for x in [-.54,.54]:box(p+Vector3(x,.74,0),Vector3(.08,.32,1.75),PALE)
		var axle:=Basis(Vector3.BACK,PI/2)
		for x in [-.66,.66]:
			for z in [-.55,.55]:
				add("cyl",p+Vector3(x,.34,z),Vector3(.66,.14,.66),DARK,axle)
				add("cyl",p+Vector3(x*1.13,.34,z),Vector3(.18,.05,.18),GOLD,axle)
		crate(p+Vector3(.05,.59,-.4),.62,.12)
		ball(p+Vector3(0,.82,.42),Vector3(.66,.5,.6),CLOTH)
	func signpost(p:Vector3,accent:Color)->void:
		cyl(p+Vector3(0,.8,0),.16,1.6,WOOD)
		for i in 3:
			var side:=1.0 if i%2 else -1.0
			box(p+Vector3(side*.34,1.48-.3*i,0),Vector3(.78,.22,.08),accent if i==1 else CLOTH,side*.18)
		cone(p+Vector3(0,1.7,0),.3,.22,GOLD)
	func trellis(p:Vector3,flower:Color)->void:
		for z in [-.7,0.0,.7]:box(p+Vector3(0,.8,z),Vector3(.09,1.6,.09),PALE)
		for y in [.55,1.05,1.55]:box(p+Vector3(0,y,0),Vector3(.07,.07,1.55),PALE)
		for i in (6 if lite else 11):
			var at:=p+Vector3(.04*(i%3-1),.35+.21*((i*5)%7),-.65+.16*((i*3)%9))
			ball(at,Vector3(.34,.3,.34),LEAF if i%2 else LEAF2)
			if i%3==0:ball(at+Vector3(.17,.04,0),Vector3.ONE*.15,flower)
	func hedge(p:Vector3,long:float,flower:Color)->void:
		box(p+Vector3(0,.34,0),Vector3(long,.68,.62),LEAF)
		for i in int(long/(1.0 if lite else .55)):
			var x:=-long/2.0+.3+(1.0 if lite else .55)*i
			ball(p+Vector3(x,.68,.04*(i%3-1)),Vector3(.6,.42,.66),LEAF2)
			if i%2 and not lite:ball(p+Vector3(x,.84,.24),Vector3.ONE*.14,flower)
	func pond(p:Vector3,flower:Color)->void:
		cyl(p+Vector3(0,.09,0),3.0,.18,STONE)
		cyl(p+Vector3(0,.12,0),2.6,.16,WATER)
		for o in [Vector3(-.6,0,.3),Vector3(.55,0,-.45),Vector3(.35,0,.6)]:
			cyl(p+o+Vector3(0,.22,0),.55,.05,LEAF2)
			ball(p+o+Vector3(0,.29,0),Vector3(.24,.18,.24),flower)
		for i in (3 if lite else 7):
			var at:=p+Vector3(-.95+.09*i,0,-.75+.04*(i%3))
			cyl(at+Vector3(0,.5,0),.05,.8+.08*(i%3),LEAF)
			ball(at+Vector3(0,.95+.04*(i%3),0),Vector3(.1,.24,.1),DARK)
	## Bulb string between two points. Only hung well above head height.
	func string_lights(a:Vector3,b:Vector3,tint:Color)->void:
		var prev:=a
		var count:=6 if lite else 10
		for i in range(1,count+1):
			var t:=float(i)/count
			var next:=a.lerp(b,t)-Vector3(0,sin(t*PI)*.45,0)
			var run:=next-prev
			add("box",prev+run*.5,Vector3(run.length(),.025,.025),DARK,Basis(Quaternion(Vector3.RIGHT,run.normalized())))
			if i<count:ball(next-Vector3(0,.12,0),Vector3(.17,.21,.17),FLAME if i%2 else tint,true)
			prev=next

static func _xz(v:Array)->Vector2:
	return Vector2(float(v[0]),float(v[1]))

static func _gather(bake:Bake)->void:
	var layout:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
	bake.buildings=layout.buildings
	for n in layout.npcs:bake.npcs.append(Vector2(float(n.x),float(n.z)))
	for d in layout.districts:
		if str(d.id) in BLOCKS:bake.blocks.append(Vector2(float(d.x),float(d.z)))
	# Arrival point, city gate and the three festival stops.
	bake.points=[Vector2(0,45),Vector2(0,33),Vector2(-38,32),Vector2(0,14),Vector2(0,52)]
	for r:Array in Civic.ROUTES:bake.segments.append([Vector2(r[6],r[7]),Vector2(r[8],r[9])])
	for row in Population.records():bake.segments.append([_xz(row.a),_xz(row.b)])
	for r:Array in Eco.profiles.lebellia.routes:bake.segments.append([Vector2(r[1],r[2]),Vector2(r[3],r[4])])
	for row in Activity.records("lebellia",false):
		var path:Array=Activity.points(row)
		for i in path.size()-1:
			bake.segments.append([Vector2(path[i].x,path[i].z),Vector2(path[i+1].x,path[i+1].z)])
	for r in [[-53,7,-53,12],[-25,30,-25,35],[9,-55,14,-55],[7,54,12,54]]:
		bake.segments.append([Vector2(r[0],r[1]),Vector2(r[2],r[3])])

## Flat colour patches so every district's ground is not the same grey square.
static func _ground(bake:Bake)->void:
	for d in [["archive",-38,-36],["guild",38,-36],["market",-38,0],["artisan",38,0],["lodge",38,36]]:
		var c:=Vector3(float(d[1]),.036,float(d[2]))
		var tint:=Color(ACCENT[d[0]][0]).lerp(Color("8f8268"),.35)
		for s in [-1.0,1.0]:
			bake.box(c+Vector3(s*5.35,0,0),Vector3(.55,.012,11.2),tint)
			bake.box(c+Vector3(0,0,s*5.35),Vector3(10.2,.012,.55),tint)
			# Inlaid diamonds mark the walk without raising anything.
			for i in (2 if bake.lite else 4):
				bake.box(c+Vector3(s*4.55,.014,-3.6+2.4*i),Vector3(.5,.012,.5),tint.lightened(.25),PI/4)
		for x in [-1.0,1.0]:
			for z in [-1.0,1.0]:
				bake.box(c+Vector3(x*4.4,-.004,z*9.0),Vector3(1.0,.012,7.6),tint.darkened(.3))
	# Garden, court and commons get their own paving shapes.
	for i in (5 if bake.lite else 11):
		bake.cyl(Vector3(-38+.5*sin(i*2.1),.04,26.0+1.15*i),.85,.012,STONE.lightened(.12))
	for z in [-33.0,-30.6,-28.2,-25.8]:
		for x in [-6.6,6.6]:
			bake.box(Vector3(x,.036,z),Vector3(.75,.012,.75),Color("a8433f").lerp(STONE,.35),PI/4)
			bake.box(Vector3(x,.046,z),Vector3(.3,.012,.3),GOLD,PI/4)
	for s in [-1.0,1.0]:
		bake.box(Vector3(s*6.2,.04,36),Vector3(.5,.012,15),Color(ACCENT.transit[0]))

## Window boxes, wall banners or awnings and planting along every house's side walls.
static func _walls(bake:Bake,compact:bool)->void:
	var i:=0
	for b:Dictionary in bake.buildings:
		var district:=str(b.district)
		var accent:=Color(ACCENT[district][0])
		var flower:=Color(ACCENT[district][1])
		var bz:=float(b.z)
		var depth:=float(b.d)
		for side in [-1.0,1.0]:
			i+=1
			var face:float=float(b.x)+side*float(b.w)/2.0
			# The outward side of the two rim rows faces the perimeter wall and is never seen.
			if absf(face)>68.0:continue
			if bake.lite and i%3!=0:continue
			# Side windows only exist on the full-detail facades.
			if not compact:
				for off in [-.27,.27]:
					var p:=Vector3(face+side*.19,.93,bz+off*depth)
					bake.box(p,Vector3(.24,.2,.9),WOOD)
					bake.box(p+Vector3(side*.02,.14,0),Vector3(.18,.1,.8),LEAF2)
					for k in (1 if bake.lite else 3):
						bake.ball(p+Vector3(side*.06,.23,0.0 if bake.lite else -.28+.28*k),Vector3(.16,.14,.18),flower)
			var x:float=face+side*.13
			match district:
				"market","exchange":
					for k in 5:
						var at:=Vector3(face+side*.5,2.42,bz-1.0+.5*k)
						bake.add("box",at,Vector3(.95,.07,.5),accent if k%2 else CLOTH,Basis(Vector3.BACK,-side*.42))
						bake.box(at+Vector3(side*.44,-.3,0),Vector3(.05,.18,.4),accent if k%2 else CLOTH)
				"artisan":
					bake.box(Vector3(x,2.45,bz),Vector3(.07,.75,1.9),WOOD)
					for k in 5:
						var z:=bz-.72+.36*k
						bake.box(Vector3(x+side*.07,2.4,z),Vector3(.05,.5,.07),PALE)
						bake.box(Vector3(x+side*.08,2.68,z),Vector3(.07,.14,.24 if k%2 else .14),IRON)
				"garden","commons":
					for k in (5 if bake.lite else 9):
						var at:=Vector3(x,1.95+.17*((k*5)%8),bz-1.2+.3*((k*3)%9))
						bake.ball(at,Vector3(.24,.34,.42),LEAF if k%2 else LEAF2)
						if k%4==0:bake.ball(at+Vector3(side*.13,0,0),Vector3.ONE*.16,flower)
				_:
					bake.box(Vector3(x,3.36,bz),Vector3(.1,.09,1.05),GOLD)
					bake.box(Vector3(x,2.68,bz),Vector3(.05,1.3,.82),accent)
					for k in [-1,1]:
						bake.box(Vector3(x,1.96,bz+k*.2),Vector3(.05,.24,.24),accent)
					bake.box(Vector3(x+side*.04,2.82,bz),Vector3(.04,.34,.34),GOLD)
					bake.box(Vector3(x+side*.05,2.82,bz),Vector3(.04,.16,.16),CLOTH)
			for off in [-.4,.4]:
				if bake.lite and off>0.0:continue
				var sx:float=face+side*.42
				var sz:float=bz+off*depth
				if bake.spot(sx,sz,.34):bake.shrub(Vector3(sx,0,sz),flower)

## Themed props for the four-house districts, in the front yards and along the side walls.
static func _yards(bake:Bake)->void:
	var lists:={
		"archive":["books","bench","books","lamp","books","bench"],
		"guild":["weapons","dummy","lamp","weapons","dummy","lamp"],
		"market":["produce","produce","barrel","produce","crates","produce"],
		"artisan":["kiln","anvil","glass","anvil","kiln","glass"],
		"lodge":["tea","barrel","woodpile","tea","lamp","woodpile"]
	}
	var centres:={"archive":Vector2(-38,-36),"guild":Vector2(38,-36),"market":Vector2(-38,0),"artisan":Vector2(38,0),"lodge":Vector2(38,36)}
	# Front yards first (they face the camera), then the lane beside the side walls.
	var slots:=[[-6.2,-4.3],[6.2,-4.3],[-4.4,-7.2],[4.4,-7.2],[-4.4,9.0],[4.4,9.0],[-13.6,-4.3],[13.6,-4.3],[-4.4,-11.0],[4.4,-11.0],[-4.4,6.0],[4.4,6.0]]
	for id:String in lists:
		var c:Vector2=centres[id]
		var accent:=Color(ACCENT[id][0])
		var flower:=Color(ACCENT[id][1])
		var next:=0
		for n in slots.size():
			if bake.lite and n%3!=0:continue
			var x:float=c.x+slots[n][0]
			var z:float=c.y+slots[n][1]
			if not bake.spot(x,z,.62):continue
			var p:=Vector3(x,0,z)
			match lists[id][next%6]:
				"books":bake.books(p,accent)
				"bench":bake.bench(p,absf(slots[n][0])<5.0)
				"lamp":bake.lamp(p)
				"weapons":bake.weapons(p)
				"dummy":bake.dummy(p,accent)
				"produce":bake.produce(p,flower if next%2 else Color("d9483c"))
				"barrel":
					bake.barrel(p+Vector3(0,0,-.28))
					bake.barrel(p+Vector3(.05,0,.38))
				"crates":
					bake.crate(p,.7,.15)
					bake.crate(p+Vector3(.05,.7,0),.46,-.25)
				"kiln":bake.kiln(p)
				"anvil":
					bake.anvil(p)
					if bake.spot(x,z+1.15,.4):bake.barrel(p+Vector3(0,0,1.15))
				"glass":bake.glass(p)
				"tea":bake.tea(p,accent)
				"woodpile":bake.woodpile(p)
			next+=1
	# Guild grass sits in deep shade; lodge and artisan get warm strings over the lane.
	for x in [34.0,42.0]:
		for z in [-41.5,-30.0]:
			if bake.spot(x,z,.35):bake.lamp(Vector3(x,0,z))
	for z in ([31.0] if bake.lite else [28.0,31.0,42.5]):
		bake.string_lights(Vector3(33.1,3.45,z),Vector3(42.9,3.45,z),Color(ACCENT.lodge[1]))

static func _garden(bake:Bake)->void:
	var flower:=Color(ACCENT.garden[1])
	var blooms:=[flower,Color("f2d58b"),Color("b6d9ed"),Color("e98fb0")]
	for x in [-45.5,-30.5]:
		if bake.spot(x,28.0,1.6):bake.pond(Vector3(x,0,28),flower)
	for x in [-51.5,-24.5]:
		for z in [24.0,28.5,33.0,37.5]:
			if (z==24.0 or z==33.0 or not bake.lite) and bake.spot(x,z,.8):bake.trellis(Vector3(x,0,z),blooms[int(z)%4])
	var i:=0
	for x in [-52.0,-48.5,-45.0,-41.5,-34.5,-31.0,-27.5,-24.0]:
		i+=1
		if bake.lite and i%3:continue
		if bake.spot(x,22.4,1.35):bake.hedge(Vector3(x,0,22.4),2.7,blooms[i%4])
	for r in [[-43,24.6],[-33,24.6],[-49,32],[-27,32],[-47,36],[-30,36],[-43,33.5],[-33,33.5],[-43,45],[-33,45],[-43,49],[-33,49],[-54,30],[-54,40],[-22.8,36]]:
		i+=1
		if bake.lite and i%3:continue
		if bake.spot(r[0],r[1],.9):bake.flowers(Vector3(r[0],0,r[1]),1.7,.8,blooms[i%4])
	for r in [[-42.5,29],[-33.5,29],[-44,39],[-32,39],[-44,42],[-32,42]]:
		if bake.spot(r[0],r[1],.45):bake.topiary(Vector3(r[0],0,r[1]))
	for r in [[-43,26.5],[-33,26.5]]:
		if not bake.lite and bake.spot(r[0],r[1],.75):bake.bench(Vector3(r[0],0,r[1]),false)
	# Lantern posts carry strings above the garden walk.
	for z in ([31.0] if bake.lite else [25.0,31.0,43.0]):
		var ends:=[]
		for x in [-43.0,-33.0]:
			if bake.spot(x,z,.3):
				bake.lamp(Vector3(x,0,z))
				ends.append(x)
		if ends.size()==2:bake.string_lights(Vector3(-43,2.5,z),Vector3(-33,2.5,z),flower)

static func _crown(bake:Bake)->void:
	var red:=Color(ACCENT.crown[0])
	var i:=0
	for z in [-37.6,-33.0,-28.5,-24.0]:
		for x in [-9.0,-5.6,5.6,9.0]:
			i+=1
			if bake.lite and i%3:continue
			var tall:=absf(x)>8.0
			if not bake.spot(x,z,.45):continue
			if tall:bake.flag(Vector3(x,0,z),red,GOLD)
			else:bake.topiary(Vector3(x,0,z))
	for r in [[-12,-31],[12,-31],[-12,-26],[12,-26]]:
		if bake.spot(r[0],r[1],.8):bake.flowers(Vector3(r[0],0,r[1]),1.6,.8,Color(ACCENT.crown[1]))
	for x in [-10.5,10.5]:
		if bake.spot(x,-34.5,.75):bake.bench(Vector3(x,0,-34.5),true)
	# Long banners on the Council Hall front.
	for x in [-6.8,-3.6,3.6,6.8]:
		var p:=Vector3(x,4.4,-38.86)
		bake.box(p+Vector3(0,1.36,.02),Vector3(1.25,.12,.12),GOLD)
		bake.box(p,Vector3(1.0,2.6,.06),red)
		bake.box(p+Vector3(0,.35,.05),Vector3(.5,.5,.04),GOLD,0.0)
		for s in [-1.0,1.0]:bake.box(p+Vector3(s*.3,-1.45,0),Vector3(.3,.36,.06),red)

static func _arrival(bake:Bake)->void:
	var teal:=Color(ACCENT.transit[0])
	var flower:=Color(ACCENT.transit[1])
	# Welcome arch just north of the arrival point, well outside the walk lane.
	var half:=7.4
	for wide in [7.2,7.4,7.6]:
		half=wide
		if bake.clear(-wide,37.8,.45) and bake.clear(wide,37.8,.45):break
	for x in [-half,half]:
		if not bake.spot(x,37.8,.45):continue
		var p:=Vector3(x,0,37.8)
		bake.cyl(p+Vector3(0,.25,0),.9,.5,STONE)
		bake.cyl(p+Vector3(0,1.85,0),.34,3.2,WOOD)
		bake.cone(p+Vector3(0,4.05,0),.7,.5,teal)
		for k in (3 if bake.lite else 8):
			bake.ball(p+Vector3(.2*sin(k*2.3),.7+(3.6 if bake.lite else 1.3)*k/4.0,.2*cos(k*2.3)),Vector3(.34,.3,.34),LEAF2)
	bake.box(Vector3(0,3.62,37.8),Vector3(half*2.0,.22,.22),WOOD)
	for i in 11:
		var x:=-5.0+i
		bake.box(Vector3(x,3.28,37.8),Vector3(.52,.42,.05),teal if i%2 else CLOTH)
		bake.ball(Vector3(x+.5,3.78,37.8),Vector3(.3,.24,.3),flower if i%2 else GOLD)
	if bake.spot(-6.6,48.5,.6):bake.signpost(Vector3(-6.6,0,48.5),teal)
	for r in [[6.6,48.0],[-6.8,35.5],[9.6,35.0],[-6.6,42.6]]:
		if bake.spot(r[0],r[1],.65):bake.parcels(Vector3(r[0],0,r[1]))
	var i:=0
	for r in [[-7.3,44.5],[7.3,44.5],[-7.3,46.8],[7.3,46.8],[-7.3,30.5],[7.3,30.5]]:
		i+=1
		if bake.lite and i%3:continue
		if bake.spot(r[0],r[1],.65):bake.flowers(Vector3(r[0],0,r[1]),.8,1.9,flower if i%2 else Color("f2d58b"))
	for r in [[-9.5,37.5],[9.5,37.5],[-9.5,50],[9.5,50]]:
		if bake.spot(r[0],r[1],.4):bake.lamp(Vector3(r[0],0,r[1]))

static func _rims(bake:Bake)->void:
	var kingdoms:=[Color("7d5fa0"),Color("3d8b8f"),Color("c2603f"),Color("5c9a48"),Color("c39236"),Color("a8433f")]
	var i:=0
	# Embassy: flags of visiting kingdoms. Exchange: wagons and freight. Both get a green wall strip.
	for z in [-43.0,-27.0,-23.0,-10.0,10.0,23.0,27.0,43.0]:
		i+=1
		if bake.lite and i%2:continue
		for x in [-61.0,-68.0]:
			if bake.spot(x,z,.45):bake.flag(Vector3(x,0,z),kingdoms[(i+int(absf(x)))%6],CLOTH if i%2 else GOLD)
		if i%2:
			if bake.spot(61.4,z,1.1):bake.wagon(Vector3(61.4,0,z))
		elif bake.spot(61.0,z,.7):
			bake.crate(Vector3(61,0,z-.4),.8,.2)
			bake.crate(Vector3(61.1,0,z+.45),.7,-.1)
			bake.crate(Vector3(61,.8,z-.3),.55,-.3)
		if bake.spot(68.0,z,.55):bake.barrel(Vector3(68,0,z))
	for side in [-1.0,1.0]:
		var z:=-62.0
		var n:=0
		while z<=62.0:
			n+=1
			if (not bake.lite or n%3==0) and bake.spot(side*70.7,z,.6):
				bake.shrub(Vector3(side*70.7,0,z),Color(ACCENT.embassy[1] if side<0 else ACCENT.exchange[1]),1.35 if n%4 else 1.8)
			z+=2.6
		for at in [-6.5,6.5,-30.0,30.0]:
			if bake.spot(side*61.2,at,.7):bake.flowers(Vector3(side*61.2,0,at),.8,2.0,Color(ACCENT.embassy[1] if side<0 else ACCENT.exchange[1]))
	# Northwatch: cairns, chart tables and braziers.
	for x in [-17.0,-12.0,12.0,17.0,-36.0,36.0]:
		if bake.spot(x,-62.5,.5):bake.cairn(Vector3(x,0,-62.5))
	for x in [-9.5,9.5,-40.0,40.0]:
		if (not bake.lite or x<0) and bake.spot(x,-59.5,.9):bake.chart(Vector3(x,0,-59.5))
	for x in [-14.5,-7.0,7.0,14.5]:
		if bake.spot(x,-57.0,.45):bake.brazier(Vector3(x,0,-57))
	for x in [-33.5,-21.8,21.8,33.5]:
		if bake.spot(x,-58.0,.45):bake.flag(Vector3(x,0,-58),Color(ACCENT.watch[0]),CLOTH)
	# South Commons: two story circles and a soft planted edge below the walk.
	for x in [-11.0,11.0]:
		var c:=Vector3(x,0,61)
		if bake.spot(x,61.0,.5):bake.brazier(c)
		for k in (4 if bake.lite else 7):
			var a:=k*TAU/(4.0 if bake.lite else 7.0)
			var p:=c+Vector3(cos(a)*1.65,0,sin(a)*1.45)
			if bake.spot(p.x,p.z,.3):
				bake.cyl(p+Vector3(0,.19,0),.5,.38,WOOD)
				bake.cyl(p+Vector3(0,.4,0),.46,.05,PALE)
	var n:=0
	for x in [-44.0,-40.0,-36.0,-17.0,-13.0,-9.0,-5.5,5.5,9.0,13.0,17.0,36.0,40.0,44.0]:
		n+=1
		if (not bake.lite or n%3==0) and bake.spot(x,64.4,.7):bake.shrub(Vector3(x,0,64.4),Color(ACCENT.commons[1]),1.2)
	for x in [-35.5,-18.5,18.5,35.5]:
		if bake.spot(x,59.0,.7):bake.flowers(Vector3(x,0,59),1.4,.8,Color(ACCENT.commons[1]))

static func plan(lite:bool,compact:bool=false)->Bake:
	var bake:=Bake.new()
	bake.lite=lite
	_gather(bake)
	_ground(bake)
	_walls(bake,compact)
	_crown(bake)
	_arrival(bake)
	_yards(bake)
	_garden(bake)
	_rims(bake)
	return bake

static func build(w:Node,lite:bool)->void:
	var bake:=plan(lite,preload("res://scripts/lite.gd").capital_compact())
	var solid:=StandardMaterial3D.new()
	solid.vertex_color_use_as_albedo=true
	solid.vertex_color_is_srgb=true
	solid.roughness=.9
	var glow:=StandardMaterial3D.new()
	glow.vertex_color_use_as_albedo=true
	glow.vertex_color_is_srgb=true
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for key:Vector2i in bake.cells:
		var mesh:=ArrayMesh.new()
		for i in 2:
			var surface:Dictionary=bake.cells[key][i]
			if surface.is_empty():continue
			var data:=[]
			data.resize(Mesh.ARRAY_MAX)
			data[Mesh.ARRAY_VERTEX]=surface.v
			data[Mesh.ARRAY_NORMAL]=surface.n
			data[Mesh.ARRAY_COLOR]=surface.c
			data[Mesh.ARRAY_INDEX]=surface.i
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			mesh.surface_set_material(mesh.get_surface_count()-1,glow if i else solid)
		var node:=MeshInstance3D.new()
		node.name="LebelliaIdentity_%d_%d"%[key.x,key.y]
		node.mesh=mesh
		node.position=CENTER+Vector3((key.x+.5)*CELL,0,(key.y+.5)*CELL)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(node)
