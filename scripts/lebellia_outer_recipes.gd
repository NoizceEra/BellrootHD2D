extends RefCounted
## Per-map decoration for the crownlands and outskirts. Cosmetic only: no colliders, lights
## or new art. Repeats are MultiMeshes split west/east (24 m); one-off primitives are merged.
## Every position is relative to the map centre.
const P=preload("res://scripts/underroot/props.gd")
const Batch=preload("res://scripts/static_batch.gd")
const Model=preload("res://scripts/lebellia_environment.gd")
const RECIPES={
	"crown_north":{"facade":"watch","cover":"ridge","trees":8,"patch":"dfe8ea","bloom":"e8eef7","window":"stone"},
	"crown_northeast":{"facade":"garden","cover":"meadow","trees":12,"patch":"7fb29a","bloom":"d8f0ff","window":"arched"},
	"crown_southeast":{"facade":"market","cover":"wheat","trees":8,"patch":"c4ac62","bloom":"ffd66b","window":"wood"},
	"crown_south":{"facade":"archive","cover":"ridge","trees":8,"patch":"8a7560","bloom":"e8b48a","window":"stone"},
	"crown_southwest":{"facade":"lodge","cover":"forest","trees":24,"patch":"4f7042","bloom":"b8f0d0","window":"wood"},
	"crown_west":{"facade":"exchange","cover":"meadow","trees":8,"patch":"b89458","bloom":"ffb25e","window":"arched"},
	"crown_northwest":{"facade":"guild","cover":"forest","trees":22,"patch":"67689a","bloom":"d9c8ff","window":"arched"},
	"lebellia_rootwalk":{"facade":"commons","cover":"forest","trees":14,"patch":"5c7f4c","bloom":"f6dc96","window":"wood"},
	"lebellia_silkterrace":{"facade":"artisan","cover":"meadow","trees":8,"patch":"9aae8a","bloom":"f0b8e0","window":"arched"},
	"lebellia_orchard":{"facade":"crown","cover":"meadow","trees":6,"patch":"a3b06a","bloom":"fff0d8","window":"wood"}
}

static func build(root:Node3D,id:String,c:Vector3,lite:bool)->void:
	if not RECIPES.has(id):return
	var recipe:Dictionary=RECIPES[id]
	var n:=Node3D.new();n.name="OuterDressing";n.position=c;root.add_child(n)
	var rng:=RandomNumberGenerator.new();rng.seed=hash(id)
	_ground(n,id,recipe,rng,lite)
	_road(n,id,lite)
	_greenery(n,id,recipe,rng,lite)
	_hall(n,id,recipe,lite)
	match id:
		"crown_north":_observatory(n,rng,lite)
		"crown_northeast":_cascades(n,id,rng,lite)
		"crown_southeast":_fields(n,id,rng,lite)
		"crown_south":_survey(n,id,rng,lite)
		"crown_southwest":_moss(n,id,rng,lite)
		"crown_west":_caravan(n,rng,lite)
		"crown_northwest":_scriptorium(n,rng,lite)
		"lebellia_rootwalk":_rootwalk(n,id,rng,lite)
		"lebellia_silkterrace":_silk(n,lite)
		"lebellia_orchard":_orchard(n,id,rng,lite)
	for piece in n.get_children():
		if piece is MeshInstance3D:piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Batch.merge(n)

# ---------------------------------------------------------------- helpers
## False on roads, halls, people, gates, doors and the older planting.
static func clear(id:String,x:float,z:float,r:float=0.4)->bool:
	var crown:=id.begins_with("crown_")
	if absf(x)>22.0 or absf(z)>16.8 or absf(z)<2.7+r:return false
	if crown and z>0.0 and absf(x)<1.8+r:return false
	if absf(x)<5.0+r and z<-6.6+r:return false
	var spots:Array=[[-8.0,-5.6,1.9],[8.0,-5.6,1.9],[-20.0,0.0,2.4],[20.0,0.0,2.4]]
	if crown:
		spots.append_array([[-4.0,6.0,1.6],[6.0,8.0,1.7],[0.0,13.0,2.6],[-9.0,-12.0,1.2],[9.0,10.0,1.2],[-9.0,10.0,1.2],[-15.0,-12.0,1.2],[15.0,10.0,1.2],[-15.0,10.0,1.2]])
		if id in ["crown_north","crown_northeast","crown_south"]:spots.append([10.0,-9.0,3.4])
		if id=="crown_west":spots.append([-10.0,-9.0,3.4])
		if id=="crown_south":spots.append([12.0,6.0,2.8])
	else:
		spots.append([0.0,6.0,1.6])
		for sx in [-1.0,1.0]:
			spots.append([sx*5.5,10.0,1.6])
			for sz in [-10.0,10.0]:
				spots.append([sx*7.0,sz,1.6])
				spots.append([sx*14.0,sz,1.4])
	for s in spots:
		if Vector2(x-s[0],z-s[1]).length()<s[2]+r:return false
	return true

static func scatter(id:String,rng:RandomNumberGenerator,count:int,area:Rect2,r:float=0.4,size:=Vector2(.8,1.15),y:float=0.0)->Array[Transform3D]:
	var out:Array[Transform3D]=[]
	for i in count*8:
		if out.size()>=count:break
		var x:=rng.randf_range(area.position.x,area.end.x)
		var z:=rng.randf_range(area.position.y,area.end.y)
		if clear(id,x,z,r):out.append(xf(x,y,z,rng.randf_range(-PI,PI),Vector3.ONE*rng.randf_range(size.x,size.y)))
	return out

static func xf(x:float,y:float,z:float,yaw:float=0.0,size:Vector3=Vector3.ONE)->Transform3D:
	return Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(size),Vector3(x,y,z))

static func many(n:Node3D,mesh:Mesh,mat:Material,places:Array[Transform3D])->void:
	for east in [false,true]:
		var side:=places.filter(func(t:Transform3D):return (t.origin.x>=0.0)==east)
		if side.is_empty():continue
		# Recentre on the half's centroid (instance world positions
		# unchanged) so far halves range-cull instead of always drawing.
		var centre:=Vector3.ZERO
		for xf in side:centre+=xf.origin
		centre/=side.size()
		var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=mesh;mm.instance_count=side.size()
		for i in side.size():
			var xf:Transform3D=side[i]
			xf.origin-=centre
			mm.set_instance_transform(i,xf)
		var batch:=MultiMeshInstance3D.new();batch.multimesh=mm;batch.material_override=mat
		batch.position=centre
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Half-map spread ~15 m: nearest instance visible to ~58 m.
		batch.visibility_range_end=73.0
		batch.visibility_range_end_margin=6.0
		n.add_child(batch)

## Instances of an already shipped vertex-colour model.
static func art(n:Node3D,folder:String,id:String,places:Array[Transform3D])->void:
	var path:="res://art/"+folder+"/"+id+".glb"
	if places.is_empty() or not ResourceLoader.exists(path,"PackedScene"):return
	var source:Node=(load(path) as PackedScene).instantiate()
	var mesh:Mesh=source.find_children("*","MeshInstance3D",true,false)[0].mesh
	source.free()
	var mat:=ShaderMaterial.new();mat.shader=Model.SHADER
	many(n,mesh,mat,places)

static func drum(top:float,bottom:float,height:float,sides:int=8)->CylinderMesh:
	var m:=CylinderMesh.new();m.top_radius=top;m.bottom_radius=bottom;m.height=height;m.radial_segments=sides;m.rings=0
	return m
static func block(size:Vector3)->BoxMesh:
	var m:=BoxMesh.new();m.size=size
	return m
static func ball(radius:float,height:float,sides:int=7)->SphereMesh:
	var m:=SphereMesh.new();m.radius=radius;m.height=height;m.radial_segments=sides;m.rings=3
	return m
static func mat(hex:String,glow:float=0.0)->StandardMaterial3D:
	return P.material(Color(hex),glow)
static func tilted(n:Node3D,at:Vector3,size:Vector3,m:Material,rot:Vector3)->void:
	P.box(n,at,size,m).rotation=rot

# ---------------------------------------------------------------- shared layers
static func _ground(n:Node3D,id:String,recipe:Dictionary,rng:RandomNumberGenerator,lite:bool)->void:
	var patches:Array[Transform3D]=[]
	for i in (14 if lite else 34):
		var x:=rng.randf_range(-20,20);var z:=rng.randf_range(-15,15)
		var w:=rng.randf_range(.8,2.4)
		# Height varies per patch so overlapping discs never z-fight.
		if absf(z)>2.4+w and (z<0 or absf(x)>1.5+w):patches.append(xf(x,.002+i*.0002,z,rng.randf_range(-PI,PI),Vector3(w,1,w*rng.randf_range(.45,.8))))
	many(n,drum(1,1,.006,9),mat(recipe.patch),patches)

static func _road(n:Node3D,id:String,lite:bool)->void:
	var kerb:Array[Transform3D]=[]
	var step:=2.4 if lite else 1.2
	var x:=-22.0
	while x<=22.0:
		for z in [-2.55,2.55]:
			if z<0 or absf(x)>2.0 or not id.begins_with("crown_"):kerb.append(xf(x,.05,z,sin(x*7.0)*.12,Vector3(1,1,.9+.2*absf(sin(x*3.0+z)))))
		x+=step
	if id.begins_with("crown_"):
		var z:=3.4
		while z<=13.6:
			for sx in [-1.75,1.75]:kerb.append(xf(sx,.05,z,PI/2+sin(z*5.0)*.1))
			z+=step
	many(n,block(Vector3(.95,.1,.3)),mat("cdbb97"),kerb)
	# Worn flagstones down the middle of the road.
	var flags:Array[Transform3D]=[]
	for i in (10 if lite else 30):
		var fx:=-21.0+i*(42.0/(9.0 if lite else 29.0))
		flags.append(xf(fx,.045,sin(i*2.3)*1.1,sin(i*1.7)*.6,Vector3(1.0,1,.8)))
	many(n,drum(.5,.55,.02,7),mat("d9c7a0"),flags)
	var lamps:Array[Transform3D]=[]
	for lx in [-14.0,-5.8,5.8,14.0]:lamps.append(xf(lx,0,-3.5))
	for lx in [-17.5,17.5]:lamps.append(xf(lx,0,3.6))
	art(n,"royal_detail","royal_lamp",lamps)
	art(n,"royal_detail","royal_bench",[xf(-11.6,0,-3.5),xf(11.6,0,-3.5)])

static func _greenery(n:Node3D,id:String,recipe:Dictionary,rng:RandomNumberGenerator,lite:bool)->void:
	var tufts:Array[Transform3D]=[]
	tufts.append_array(scatter(id,rng,4 if lite else 12,Rect2(-13,3,12,9),.35))
	tufts.append_array(scatter(id,rng,4 if lite else 12,Rect2(1,3,12,9),.35))
	tufts.append_array(scatter(id,rng,8 if lite else 24,Rect2(-22,-16,44,32),.35,Vector2(.9,1.35)))
	art(n,"frontier_polish","cover_"+recipe.cover,tufts)
	var blooms:=scatter(id,rng,24 if lite else 80,Rect2(-15,-11,30,22),.15,Vector2(.7,1.3),.13)
	many(n,ball(.09,.13,5),mat(recipe.bloom,.15),blooms)
	var trees:Array[Transform3D]=[]
	# Back rows and far corners only: the camera looks north, so nothing tall sits in front.
	var spots:Array=[[-21,-15.5],[-17,-16],[17,-16],[21,-15],[-12.5,-15.8],[12.5,-15.8],[-20.5,-9],[20.5,-9],
		[-6.5,-15.8],[6.5,-15.8],[-21,14.5],[21,14.5],[-19.5,-5],[19.5,-5.5],[-20.5,8],[20.5,8],
		[-17,-12.5],[17,-12],[-2.5,-16.2],[2.5,-16.2],[-18.5,12],[18.5,12],[-9.5,-16],[9.5,-16]]
	var count:int=recipe.trees
	if lite:count=ceili(count/3.0)
	for i in count:
		var s:Array=spots[i]
		trees.append(xf(s[0]+rng.randf_range(-.5,.5),0,s[1]+rng.randf_range(-.4,.4),rng.randf_range(-.6,.6),Vector3.ONE*rng.randf_range(.62,.95)*(.45 if s[1]>0 else 1.0)))
	art(n,"frontier_polish","woodland_tree",trees)
	# Low stones where the ground meets the side walls.
	var stones:Array[Transform3D]=[]
	for i in (10 if lite else 30):
		var side:=-1.0 if i%2==0 else 1.0
		stones.append(xf(side*rng.randf_range(22.6,23.3),.12,-17.0+float(i)*(34.0/(10.0 if lite else 30.0)),rng.randf_range(-PI,PI),Vector3.ONE*rng.randf_range(.6,1.2)))
	many(n,ball(.45,.55,6),mat("8d8577"),stones)

## Face, windows, eaves, chimney and forecourt for the existing hall block.
static func _hall(n:Node3D,id:String,recipe:Dictionary,lite:bool)->void:
	var crown:=id.begins_with("crown_")
	var half_w:=4.0 if crown else 4.5
	var high:=3.2 if crown else 3.3
	var half_d:=2.5 if crown else 3.0
	var front:=-10.0+half_d
	art(n,"royal_architecture","facade_"+recipe.facade,[xf(0,0,front+.02,0,Vector3.ONE*half_w*2.0/10.06)])
	var wood:=mat("6b4a36");var pale:=mat("d8c49a");var ember:=mat("ffcf80",.7)
	P.box(n,Vector3(0,high+.06,front+.12),Vector3(half_w*2+.5,.16,.55),wood)
	for sx in [-1.0,1.0]:
		P.box(n,Vector3(sx*(half_w+.02),high+.06,-10),Vector3(.45,.16,half_d*2+.4),wood)
		P.box(n,Vector3(sx*half_w,high*.5,front+.04),Vector3(.3,high,.3),wood)
		P.box(n,Vector3(sx*(half_w+.05),.18,-10),Vector3(.16,.36,half_d*2),pale)
	P.box(n,Vector3(half_w-1.1,high+1.0,-11),Vector3(.7,2.0,.7),mat("8d6a55"))
	P.box(n,Vector3(half_w-1.1,high+2.08,-11),Vector3(.95,.18,.95),wood)
	var panes:Array[Transform3D]=[]
	for sx in [-1.0,1.0]:
		for dz in [-1.1,1.1]:panes.append(xf(sx*(half_w+.01),1.1,-10+dz,sx*PI/2))
	art(n,"hospitality_lodgings","window_"+recipe.window,panes)
	# Flat forecourt, step and door-side planting.
	P.box(n,Vector3(0,.028,front+1.75),Vector3(half_w*2+1.2,.018,3.4),mat("b7a98c"))
	P.box(n,Vector3(0,.07,front+.55),Vector3(2.4,.14,.7),pale)
	for sx in [-1.0,1.0]:
		Model.prop(n,"flower_planter",Vector3(sx*(half_w+.35),0,front+.85),.6)
		var px:float=sx*(half_w+1.15)
		P.cylinder(n,Vector3(px,1.3,front+.3),.05,.07,2.6,wood,6)
		P.box(n,Vector3(px,2.05,front+.34),Vector3(.55,.95,.05),mat(recipe.bloom))
		P.box(n,Vector3(px,2.66,front+.34),Vector3(.22,.28,.22),ember)

# ---------------------------------------------------------------- district recipes
static func _tent(n:Node3D,at:Vector3,canvas:Material,wood:Material)->void:
	var cloth:=PrismMesh.new();cloth.size=Vector3(2.2,1.25,2.0)
	P.mesh(n,cloth,at+Vector3(0,.625,0),canvas)
	P.box(n,at+Vector3(0,.42,1.01),Vector3(.55,.82,.03),wood)
	P.cylinder(n,at+Vector3(0,1.4,.95),.04,.04,.4,wood,6)

static func _table(n:Node3D,at:Vector3,wood:Material,top:Material)->void:
	for x in [-.7,.7]:P.box(n,at+Vector3(x,.36,0),Vector3(.14,.72,.7),wood)
	P.box(n,at+Vector3(0,.76,0),Vector3(1.8,.12,.9),wood)
	P.box(n,at+Vector3(-.2,.83,0),Vector3(1.0,.02,.62),top)

static func _observatory(n:Node3D,rng:RandomNumberGenerator,lite:bool)->void:
	var wood:=mat("5d463a");var canvas:=mat("dfd8c2");var blue:=mat("56719c");var stone:=mat("8a8f98");var fire:=mat("ff9a4a",1.2)
	_tent(n,Vector3(-12.5,0,6.5),canvas,wood);_tent(n,Vector3(-13.5,0,-7.5),blue,wood)
	for i in 8:
		var a:=i*TAU/8
		P.box(n,Vector3(-9.4+cos(a)*.55,.12,7.8+sin(a)*.55),Vector3(.28,.22,.28),stone)
	P.cylinder(n,Vector3(-9.4,.3,7.8),.02,.28,.5,fire,6)
	_table(n,Vector3(11.5,0,7.0),wood,blue)
	# Brass sighting rings and a second spyglass on a tripod.
	for x in [10.8,12.2]:P.cylinder(n,Vector3(x,.93,7.0),.16,.16,.16,mat("e3c06b"),10)
	for dx in [-.35,.35]:tilted(n,Vector3(13.2+dx,.55,-4.6),Vector3(.09,1.2,.09),wood,Vector3(0,0,dx*.8))
	tilted(n,Vector3(13.2,1.25,-4.6),Vector3(.3,.3,1.3),blue,Vector3(.45,0,0))
	art(n,"frontier_polish","ridge_cairn",[xf(-11,0,-9.5,0,Vector3.ONE*.9),xf(14.5,0,4.5,1,Vector3.ONE*.7),xf(-16,0,4.5,2,Vector3.ONE*.8),xf(15.5,0,-4,.5,Vector3.ONE*1.1)])
	art(n,"capital_environment","ward_survey",[xf(12,0,9.5,-.4)])
	var drifts:=scatter("crown_north",rng,8 if lite else 22,Rect2(-20,-15,40,30),.6,Vector2(.6,1.3),.05)
	many(n,ball(.6,.22,7),mat("eef4f6"),drifts)

static func _cascades(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var water:=mat("6fc3d6",.25);var bank:=mat("b9c4b0");var lily:=mat("5f9a58")
	var reeds:Array[Transform3D]=[];var heads:Array[Transform3D]=[];var pads:Array[Transform3D]=[]
	for pond in [[-12.0,7.0,2.6],[12.0,7.5,2.3],[14.0,-4.8,1.7],[-13.5,-7.5,2.4]]:
		var at:=Vector3(pond[0],0,pond[1]);var r:float=pond[2]
		var rim:=P.cylinder(n,at+Vector3(0,.035,0),r+.28,r+.34,.07,bank,14);rim.scale=Vector3(1,1,.7)
		var top:=P.cylinder(n,at+Vector3(0,.075,0),r,r,.02,water,14);top.scale=Vector3(1,1,.7)
		for i in (3 if lite else 7):
			var a:=rng.randf_range(PI*.8,PI*2.2)
			var x:float=at.x+cos(a)*(r+.1);var z:float=at.z+sin(a)*(r*.7+.1)
			var h:=rng.randf_range(.7,1.25)
			for j in 3:
				reeds.append(xf(x+j*.11,h*.5,z+(j%2)*.1,0,Vector3(1,h-(j*.12),1)))
			heads.append(xf(x,h,z))
		for i in (1 if lite else 4):pads.append(xf(at.x+rng.randf_range(-r,r)*.6,.095,at.z+rng.randf_range(-r,r)*.35))
	# Stone channel feeding the ponds from the back wall.
	for part in [[-13.5,-13.0,7.0],[-12.0,13.0,7.0]]:
		P.box(n,Vector3(part[0],.03,part[1]),Vector3(1.5,.05,part[2]),bank)
		P.box(n,Vector3(part[0],.062,part[1]),Vector3(.9,.02,part[2]),water)
	many(n,drum(.02,.035,1.0,5),mat("8fae5e"),reeds)
	many(n,drum(.075,.075,.28,6),mat("8a5a3c"),heads)
	many(n,drum(.26,.26,.015,8),lily,pads)
	var field:Array[Transform3D]=[]
	for x in [-16.5,-9.5,9.5,16.0]:field.append(xf(x,0,8.5,x,Vector3.ONE*.95))
	art(n,"inner_environment","field_reed",field)

static func _fields(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var soil:=mat("8a6842");var straw:=mat("e2bd5c");var rope:=mat("9a6b3a")
	var crops:Array[Transform3D]=[]
	for plot in [[-12.0,7.5],[12.5,7.0],[-13.0,-7.5],[13.5,-6.0]]:
		for row in 3:
			var z:float=plot[1]-1.4+row*1.35
			P.box(n,Vector3(plot[0],.04,z),Vector3(5.2,.08,.7),soil)
			for i in (3 if lite else 6):
				var x:float=plot[0]-2.3+i*(4.6/(2.0 if lite else 5.0))
				if clear(id,x,z,0):crops.append(xf(x,.05,z,rng.randf_range(-PI,PI),Vector3.ONE*rng.randf_range(.85,1.15)))
	art(n,"frontier_polish","cover_wheat",crops)
	for bale in [[-8.2,7.0],[-8.6,8.4],[9.2,6.0],[16.5,4.0],[-16.8,-4.6]]:
		var b:=P.cylinder(n,Vector3(bale[0],.55,bale[1]),.55,.55,.95,straw,10);b.rotation.z=PI/2
		for dx in [-.25,.25]:
			var band:=P.cylinder(n,Vector3(bale[0]+dx,.55,bale[1]),.57,.57,.07,rope,10);band.rotation.z=PI/2
	art(n,"capital_environment","ward_produce",[xf(-6.6,0,9.3,.3),xf(10.6,0,9.6,-.3),xf(-4.6,0,-4.6),xf(4.6,0,-4.6)])
	art(n,"inner_environment","field_amber",[xf(-16.5,0,5),xf(-16.5,0,8),xf(17,0,6,1),xf(-16.5,0,-9,2)])

static func _survey(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var wood:=mat("c9a46e");var red:=mat("d35d48");var cord:=mat("efe3c0");var stone:=mat("9a8b7c")
	for plot in [Rect2(-15.5,4.2,7,5.5),Rect2(-16,-9.5,6,5),Rect2(3.2,3.8,5,2.2)]:
		var a:Vector2=plot.position;var b:Vector2=plot.end
		for q in [a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]:
			P.box(n,Vector3(q.x,.45,q.y),Vector3(.1,.9,.1),wood)
			P.box(n,Vector3(q.x+.2,.8,q.y),Vector3(.3,.2,.04),red)
		for z in [a.y,b.y]:P.box(n,Vector3((a.x+b.x)*.5,.6,z),Vector3(plot.size.x,.025,.025),cord)
		for x in [a.x,b.x]:P.box(n,Vector3(x,.6,(a.y+b.y)*.5),Vector3(.025,.025,plot.size.y),cord)
		P.box(n,Vector3((a.x+b.x)*.5,.02,(a.y+b.y)*.5),Vector3(plot.size.x-1.6,.02,plot.size.y-1.6),mat("5a4a3c"))
	# Broken columns and fallen drums from the older roots.
	for col in [[-13.5,7.0,1.3],[-11.0,5.8,.7],[-13.0,-7.0,2.1],[14.0,-4.6,1.6],[15.8,-6.2,.8]]:
		P.cylinder(n,Vector3(col[0],col[2]*.5,col[1]),.34,.4,col[2],stone,9)
		P.box(n,Vector3(col[0],.1,col[1]),Vector3(1.0,.2,1.0),stone)
	var fallen:=P.cylinder(n,Vector3(-9.6,.34,8.6),.34,.34,1.7,stone,9);fallen.rotation.z=PI/2;fallen.rotation.y=.4
	var rubble:=scatter(id,rng,14 if lite else 44,Rect2(-17,-11,34,22),.3,Vector2(.5,1.5),.1)
	many(n,ball(.24,.3,5),stone,rubble)
	art(n,"capital_environment","ward_survey",[xf(-8.6,0,9.0,.5),xf(9.4,0,9.6,-.2),xf(-4.6,0,-4.6)])
	_table(n,Vector3(-10.5,0,-4.6),wood,mat("d8e0c8"))

static func _mushrooms(n:Node3D,id:String,rng:RandomNumberGenerator,count:int,cap:String)->void:
	var places:=scatter(id,rng,count,Rect2(-17,-12,34,23),.35,Vector2(.6,1.7))
	var stems:Array[Transform3D]=[];var caps:Array[Transform3D]=[]
	for t in places:
		var s:=t.basis.get_scale().x
		stems.append(t.translated(Vector3(0,.18*s,0)))
		caps.append(t.translated(Vector3(0,.4*s,0)))
	many(n,drum(.07,.1,.36,6),mat("e6d6b4"),stems)
	many(n,drum(.04,.3,.2,8),mat(cap,.35),caps)

static func _log(n:Node3D,at:Vector3,length:float,yaw:float,bark:Material,moss:Material)->void:
	var l:=P.cylinder(n,at+Vector3(0,.3,0),.3,.34,length,bark,8);l.rotation=Vector3(0,yaw,PI/2)
	tilted(n,at+Vector3(0,.6,0),Vector3(length*.6,.1,.38),moss,Vector3(0,yaw,0))

static func _moss(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var bark:=mat("5e4634");var moss:=mat("6f9a48")
	for l in [[-12.0,7.0,3.2,.3],[12.5,6.0,2.6,-.5],[-13.5,-6.5,2.8,.9],[13.5,-6.0,2.4,-.2]]:
		_log(n,Vector3(l[0],0,l[1]),l[2],l[3],bark,moss)
	_mushrooms(n,id,rng,12 if lite else 36,"7fd8c0")
	var mounds:=scatter(id,rng,10 if lite else 30,Rect2(-18,-13,36,26),.7,Vector2(.6,1.3),.02)
	many(n,ball(.75,.55,7),moss,mounds)
	var ferns:=scatter(id,rng,10 if lite else 30,Rect2(-15,-11,30,21),.45,Vector2(1.1,1.7))
	art(n,"frontier_polish","cover_forest",ferns)
	art(n,"inner_environment","field_root",[xf(-9,0,6.5,.4),xf(10,0,10,1.2),xf(-16,0,-7),xf(16,0,5,2)])

static func _wagon(n:Node3D,at:Vector3,wood:Material,iron:Material,cloth:Material,covered:bool)->void:
	P.box(n,at+Vector3(0,.72,0),Vector3(2.5,.28,1.35),wood)
	for z in [-.68,.68]:P.box(n,at+Vector3(0,.98,z),Vector3(2.5,.3,.08),wood)
	for x in [-.85,.85]:
		for z in [-.8,.8]:
			var w:=P.cylinder(n,at+Vector3(x,.48,z),.48,.48,.12,iron,12);w.rotation.x=PI/2
			var hub:=P.cylinder(n,at+Vector3(x,.48,z*1.09),.13,.13,.1,wood,8);hub.rotation.x=PI/2
	P.box(n,at+Vector3(1.75,.55,0),Vector3(1.2,.09,.09),wood)
	if covered:
		var roll:=P.cylinder(n,at+Vector3(-.1,1.05,0),.55,.55,2.0,cloth,12);roll.rotation.z=PI/2
	else:
		for x in [-.75,.05,.8]:P.box(n,at+Vector3(x,1.13,0),Vector3(.62,.55,.8),cloth)

static func _caravan(n:Node3D,rng:RandomNumberGenerator,lite:bool)->void:
	var wood:=mat("7a5436");var iron:=mat("4b4341");var linen:=mat("e8d9b0");var teal:=mat("4f8f8a");var gold:=mat("d6a44e")
	_wagon(n,Vector3(-12.0,0,6.8),wood,iron,linen,true)
	_wagon(n,Vector3(12.2,0,7.4),wood,iron,teal,false)
	_wagon(n,Vector3(13.8,0,-5.2),wood,iron,linen,true)
	var crates:Array[Transform3D]=[]
	for stack in [[-9.0,8.6],[9.2,5.0],[-13.5,-7.0],[15.5,4.6]]:
		for q in [[0.0,.35,0.0],[.75,.35,.1],[.35,1.05,.05],[-.1,.35,.8]]:
			crates.append(xf(stack[0]+q[0],q[1],stack[1]+q[2],rng.randf_range(-.2,.2)))
	many(n,block(Vector3(.7,.7,.7)),mat("a8763f"),crates)
	for b in [[-15.0,5.0],[-14.4,4.4],[-15.6,4.3],[10.8,9.8],[-10.5,-9.8]]:
		P.cylinder(n,Vector3(b[0],.46,b[1]),.3,.34,.92,wood,10)
		P.cylinder(n,Vector3(b[0],.66,b[1]),.36,.36,.08,gold,10)
	art(n,"capital_environment","ward_freight",[xf(-6.6,0,9.4,.3),xf(-4.6,0,-4.6),xf(4.6,0,-4.6),xf(10.2,0,4.4,-.4),xf(-10.5,0,4.6,.2)])
	art(n,"capital_environment","ward_freight",[xf(-6.6,0,5.6,.6),xf(6.2,0,6.6,-.5)])
	# Caravan signpost.
	P.cylinder(n,Vector3(-3.0,1.0,-3.6),.08,.1,2.0,wood,6)
	P.box(n,Vector3(-2.55,1.8,-3.6),Vector3(.9,.24,.07),gold)
	P.box(n,Vector3(-3.45,1.48,-3.6),Vector3(.9,.24,.07),teal)

static func _scriptorium(n:Node3D,rng:RandomNumberGenerator,lite:bool)->void:
	var wood:=mat("5f4638");var paper:=mat("f0e6c8");var moon:=mat("c9bcff",.8);var stone:=mat("8f8aa8")
	_table(n,Vector3(-11.5,0,6.5),wood,paper);_table(n,Vector3(11.5,0,7.0),wood,paper)
	art(n,"royal_detail","royal_bench",[xf(-11.5,0,7.6,PI),xf(11.5,0,8.1,PI)])
	art(n,"capital_environment","ward_books",[xf(-9.3,0,8.8,.3),xf(9.6,0,4.6,-.3),xf(-13.5,0,-6.5),xf(13.5,0,-5),xf(-4.6,0,-4.6),xf(4.6,0,-4.6)])
	# Paper lanterns on cords and old writing stones.
	for x in [-13.5,13.5]:
		for dx in [-1.6,1.6]:P.cylinder(n,Vector3(x+dx,1.1,-8.0),.05,.07,2.2,wood,6)
		P.box(n,Vector3(x,2.18,-8.0),Vector3(3.2,.03,.03),wood)
		for i in 4:P.box(n,Vector3(x-1.1+i*.73,1.95,-8.0),Vector3(.24,.34,.24),moon)
	for s in [[-14.0,5.0,1.1],[14.5,6.0,1.4],[-16.0,8.5,.8],[16.0,9.0,1.0]]:
		P.box(n,Vector3(s[0],s[2]*.5,s[1]),Vector3(.65,s[2],.24),stone)
		for j in 3:P.box(n,Vector3(s[0],s[2]*(.35+j*.2),s[1]+.13),Vector3(.4,.05,.02),moon)
	var pages:=scatter("crown_northwest",rng,8 if lite else 24,Rect2(-14,-9,28,19),.3,Vector2(.8,1.1),.02)
	many(n,block(Vector3(.3,.01,.4)),paper,pages)

static func _rootwalk(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var bark:=mat("7d5b40");var moss:=mat("78a052")
	art(n,"frontier_polish","cover_forest",scatter(id,rng,8 if lite else 26,Rect2(-16,-11,32,21),.5,Vector2(1.2,1.8)))
	art(n,"inner_environment","field_root",[xf(-17,0,-6,.6),xf(17,0,-6,2),xf(-17,0,9,1.4),xf(17,0,9,.2)])
	# Stone-ringed seed gardens either side of the path, within sight of the gardener.
	for sx in [-5.8,5.8]:
		P.cylinder(n,Vector3(sx,.05,6.4),1.25,1.35,.1,mat("a79a80"),12)
		P.cylinder(n,Vector3(sx,.1,6.4),1.05,1.05,.04,mat("6a4d36"),12)
		for i in 7:
			var a:=i*TAU/7
			P.mesh(n,ball(.2,.34,6),Vector3(sx+cos(a)*.7,.24,6.4+sin(a)*.7),moss)
		P.mesh(n,ball(.3,.55,6),Vector3(sx,.34,6.4),mat("e8b25a",.3))
	var Land=load("res://scripts/lebellia_landmarks.gd")
	# Knee-high roots that curl through the gardens.
	for run in [[-17.0,6.0,-9.0,8.5],[10.0,5.0,18.0,7.0],[-18.0,-6.5,-11.0,-8.0],[10.5,-8.0,17.0,-5.0]]:
		var a:=Vector3(run[0],.02,run[1]);var b:=Vector3(run[2],.02,run[3])
		var pts:Array[Vector3]=[a,a.lerp(b,.33)+Vector3(0,.24,.8),a.lerp(b,.66)+Vector3(0,.18,-.7),b]
		var radii:Array[float]=[.24,.2,.14,.05]
		Land.tube(n,pts,radii,bark)
	for l in [[-12.5,-5.0,2.0,.7],[12.5,9.0,2.4,-.3]]:_log(n,Vector3(l[0],0,l[1]),l[2],l[3],bark,moss)
	_mushrooms(n,id,rng,6 if lite else 18,"e8b25a")
	art(n,"capital_environment","ward_garden",[xf(-3.6,0,9.0,.2),xf(3.6,0,9.0,-.2),xf(-10.5,0,4.8),xf(10.5,0,4.8)])

static func _silk(n:Node3D,lite:bool)->void:
	var wood:=mat("6d4c3b")
	var dyes:Array=[mat("c85f8e"),mat("7d6fc4"),mat("e6b552"),mat("54a5a0")]
	var racks:Array=[[-12.0,6.0],[12.0,6.5],[-13.0,-6.0],[13.0,-6.0],[-15.5,8.6],[15.5,8.8]]
	for i in (4 if lite else racks.size()):
		var at:=Vector3(racks[i][0],0,racks[i][1])
		for x in [-1.5,1.5]:P.cylinder(n,at+Vector3(x,.7,0),.06,.09,1.4,wood,6)
		P.box(n,at+Vector3(0,1.36,0),Vector3(3.2,.08,.08),wood)
		for j in 4:
			var drop:float=.65+(j*7+i*3)%4*.1
			P.box(n,at+Vector3(-1.1+j*.73,1.32-drop*.5,0),Vector3(.6,drop,.05),dyes[(i+j)%4])
	for i in 4:
		var at:=Vector3(-6.4+(i%2)*1.25,0,4.6+i*1.1)
		P.cylinder(n,at+Vector3(0,.28,0),.55,.45,.56,wood,10)
		P.cylinder(n,at+Vector3(0,.57,0),.46,.46,.03,dyes[i],10)
	# Dyed lengths laid flat to dry.
	for i in 4:
		P.box(n,Vector3(5.0+i*.85,.03+i*.002,6.2+sin(i*2.0)*.25),Vector3(.65,.02,2.3),dyes[i])
	# Bolts of finished cloth by the loom house.
	for side in [-1.0,1.0]:
		for i in 4:
			var roll:=P.cylinder(n,Vector3(side*(3.2+(i%3)*.15),.22+(i/3)*.36,-4.7+(i%3)*.42),.19,.19,1.1,dyes[i],8)
			roll.rotation.z=PI/2
	art(n,"civic_work","station_weave",[xf(-3.6,0,9.2,.3),xf(3.6,0,9.2,-.3),xf(9.4,0,4.4),xf(-9.0,0,-9.0)])

static func _orchard(n:Node3D,id:String,rng:RandomNumberGenerator,lite:bool)->void:
	var trunks:Array[Transform3D]=[];var crowns:Array[Transform3D]=[];var fruit:Array[Transform3D]=[]
	var spots:Array=[]
	for x in [-17.0,-11.0,11.0,17.0]:
		for z in [-13.0,-7.0,6.5,13.0]:
			# Southern rows stay low so the hero is never behind a canopy.
			if not (absf(x)<12.0 and z>10.0):spots.append([x,z])
	for i in spots.size():
		if lite and i%2==1:continue
		var x:float=spots[i][0];var z:float=spots[i][1]
		var s:float=rng.randf_range(.85,1.1)*(.68 if z>0 else 1.0)
		trunks.append(xf(x,.6*s,z,0,Vector3.ONE*s))
		crowns.append(xf(x,1.7*s,z,rng.randf_range(-PI,PI),Vector3.ONE*s))
		for j in (4 if lite else 9):
			var a:=rng.randf_range(-.3,PI+.3);var h:=rng.randf_range(-.4,.55)
			var rad:=sqrt(1.0-h*h/.9)*1.08
			fruit.append(xf(x+cos(a)*rad*s,(1.7+h*.9)*s,z+sin(a)*rad*s))
	many(n,drum(.16,.24,1.2,7),mat("7b5638"),trunks)
	many(n,ball(1.1,1.9,8),mat("6d9a45"),crowns)
	many(n,ball(.11,.22,6),mat("e9693f",.2),fruit)
	var basket:=mat("a9783f")
	for b in [[-6.6,4.6],[-5.6,5.4],[-6.9,5.9],[6.4,6.6],[13.8,4.0],[-13.8,3.9],[3.4,-4.8]]:
		P.cylinder(n,Vector3(b[0],.2,b[1]),.38,.3,.4,basket,10)
		for j in 5:P.mesh(n,ball(.12,.22,6),Vector3(b[0]+cos(j*1.26)*.2,.45,b[1]+sin(j*1.26)*.2),mat("e9693f"))
	art(n,"capital_environment","ward_produce",[xf(-3.6,0,9.0,.2),xf(3.6,0,9.0,-.2),xf(-3.6,0,-4.7)])
	art(n,"capital_environment","ward_garden",[xf(-4.4,0,7.6,.2),xf(5.4,0,5.0,-.3)])
	# Ladders resting against the front rows.
	var wood:=mat("b58a54")
	for x in [-11.0,11.0]:
		for dx in [-.25,.25]:tilted(n,Vector3(x+dx,.95,-5.8),Vector3(.07,2.0,.07),wood,Vector3(-.35,0,0))
		for j in 4:P.box(n,Vector3(x,.35+j*.4,-5.8+.34-j*.14),Vector3(.55,.06,.07),wood)
