extends Node3D
## Cloudgrove ambient life, wave 2: sky creatures and strolling background residents.
## Cosmetic and client-side only: no collision, no interaction prompts, no lights, no saves,
## no quests. Creatures follow bounded closed-form flight boxes; residents follow short
## anchored walks on walkable() ground and hold still while a panel is open or a visitor is near.
const Pixel3D:=preload("res://scripts/capital_species_3d.gd")
const Cloud:=preload("res://scripts/cloudgrove.gd")

const MOTH:=0
const FINCH:=1
const JELLY:=2
const RAY:=3
const STEP:=0.066
const LITE_STEP:=0.14
const CREATURE_CULL:=72.0
const RESIDENT_CULL:=44.0
## Residents stand still, facing the visitor, while one is this close.
const YIELD_RADIUS:=2.2
const MAX_CREATURES_FULL:=80
const MAX_CREATURES_LITE:=32
const MAX_RESIDENTS_FULL:=14
const MAX_RESIDENTS_LITE:=6

## [kind, cx, cy, cz, rx, ry, rz, count, lite count], relative to Cloud.CENTRE.
## The flight box is centre +/- radius; every pose stays inside it. Moths work the gardens,
## kite-finches circle the civic skies, jellies drift off the rims, skyrays glide wide loops.
const CREATURES:=[
	[MOTH,28.0,2.2,-5.0,5.0,.9,4.0,6,3],
	[MOTH,-50.0,2.0,-4.0,5.0,.9,4.0,6,3],
	[MOTH,216.0,2.3,38.0,6.0,1.0,4.0,7,3],
	[MOTH,0.0,2.4,32.0,5.0,1.0,4.0,5,0],
	[MOTH,99.0,2.4,-3.0,7.0,1.0,6.0,6,0],
	[MOTH,126.0,2.3,20.0,5.0,1.0,4.0,5,0],
	[FINCH,0.0,6.5,-5.0,10.0,1.5,6.0,5,3],
	[FINCH,50.0,5.8,-4.0,8.0,1.2,6.0,4,0],
	[FINCH,216.0,6.5,20.0,10.0,1.5,5.0,5,3],
	[FINCH,128.0,6.4,-2.0,9.0,1.5,7.0,4,0],
	[FINCH,244.0,6.8,20.0,8.0,1.5,5.0,4,0],
	[FINCH,270.0,6.4,20.0,7.0,1.2,5.0,3,0],
	[JELLY,-17.0,3.2,-26.0,3.0,1.4,3.0,3,2],
	[JELLY,16.0,3.2,-26.0,3.0,1.4,3.0,3,0],
	[JELLY,-12.0,3.0,18.0,3.0,1.3,3.0,3,2],
	[JELLY,216.0,3.0,50.0,6.0,1.5,2.0,3,0],
	[JELLY,50.0,3.0,9.0,5.0,1.5,2.0,3,0],
	[RAY,0.0,9.0,50.0,12.0,2.5,6.0,2,1],
	[RAY,-66.0,8.0,-4.0,6.0,2.0,10.0,2,0],
	[RAY,240.0,8.5,52.0,14.0,2.5,5.0,2,1],
	[RAY,99.0,8.5,-24.0,10.0,2.5,5.0,2,0],
]

## [id, sheet, lite, speed, [rest per waypoint], [[x, z] waypoints]], relative to Cloud.CENTRE.
## The first waypoint is the home post. Walks loop back to it, like the five quest-giver routes.
const RESIDENTS:=[
	["quay_hand","roam_var_turtle_ivory",true,0.52,[2.6,2.0,3.2,2.2],[[207.0,19.0],[211.0,19.0],[211.0,21.0],[207.0,21.0]]],
	["quay_porter","roam_var_owl_umber",false,0.64,[1.8,2.8,2.2,1.6],[[222.0,19.0],[226.0,19.0],[226.0,21.0],[222.0,21.0]]],
	["garden_hand","roam_var_frog_moss",true,0.5,[2.4,3.0,2.0,2.6],[[211.0,33.0],[217.0,33.0],[217.0,35.0],[211.0,35.0]]],
	["garden_sweep","roam_var_turtle_jade",false,0.46,[3.0,2.2,2.8],[[207.0,43.0],[213.0,43.0],[221.0,43.0]]],
	["aerie_clerk","roam_var_owl_snow",true,0.6,[2.2,3.0,2.4,1.8],[[185.0,15.0],[191.0,15.0],[191.0,17.0],[185.0,17.0]]],
	["exchange_runner","roam_var_frog_jade",false,0.78,[1.2,2.0,1.6,2.2],[[185.0,33.0],[193.0,33.0],[193.0,34.0],[185.0,34.0]]],
	["royal_page","roam_var_owl_ash",true,0.58,[2.8,2.2,3.0,2.0],[[236.0,19.0],[240.0,19.0],[240.0,21.0],[236.0,21.0]]],
	["festival_hand","roam_var_turtle_coral",false,0.54,[2.0,2.6,2.2,2.8],[[241.0,41.0],[245.0,41.0],[245.0,43.0],[241.0,43.0]]],
	["silkwind_weaver","roam_var_frog_rose",true,0.48,[3.2,2.0,2.6,2.4],[[263.0,15.0],[270.0,15.0],[270.0,16.0],[263.0,16.0]]],
	["silkwind_courier","roam_var_owl_dusk",false,0.74,[1.4,2.4,1.8],[[270.0,17.0],[270.0,20.0],[270.0,23.0]]],
	["academy_scribe","roam_var_owl_barn",true,0.55,[2.6,2.2,2.8,2.0],[[123.0,15.0],[129.0,15.0],[129.0,17.0],[123.0,17.0]]],
	["academy_gardener","roam_var_turtle_olive",false,0.47,[3.0,2.4],[[121.0,25.0],[125.0,25.0]]],
	["larkglass_walker","roam_var_frog_amber",false,0.62,[2.0,2.8,2.4,1.6],[[122.0,-9.0],[130.0,-9.0],[130.0,-8.0],[122.0,-8.0]]],
	["silverwind_walker","roam_var_turtle_ochre",false,0.5,[2.4,2.0,3.0,2.2],[[96.0,-12.0],[104.0,-12.0],[104.0,-11.0],[96.0,-11.0]]],
]

var viewer:Node3D
var hud:Node
var lite:=false
var clusters:Array=[]
var walkers:Array=[]
var clock:=0.0
var accumulator:=0.0
var tick_no:=0
var frozen:=false

static func attach(parent:Node3D,centre:Vector3,use_lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	var found:=parent.get_node_or_null("CloudgroveLifeWave2") as Node3D
	if found!=null:return found
	var n:=load("res://scripts/cloudgrove_life_wave2.gd").new() as Node3D
	n.name="CloudgroveLifeWave2"
	n._setup(parent,centre,use_lite,player,options)
	return n

func _setup(parent:Node3D,centre:Vector3,use_lite:bool,player:Node3D,options:Node)->void:
	position=centre
	viewer=player
	hud=options
	lite=use_lite
	parent.add_child(self)
	var made:=0
	for index in CREATURES.size():
		var row:Array=CREATURES[index]
		var count:int=int(row[8]) if lite else int(row[7])
		if count<=0 or made+count>(MAX_CREATURES_LITE if lite else MAX_CREATURES_FULL):continue
		_cluster(index,row,count)
		made+=count
	for index in RESIDENTS.size():
		var row:Array=RESIDENTS[index]
		if lite and not bool(row[2]):continue
		if walkers.size()>=(MAX_RESIDENTS_LITE if lite else MAX_RESIDENTS_FULL):break
		_walker(index,row)
	set_process(is_instance_valid(viewer))

## --- creatures -----------------------------------------------------------------------

func _cluster(index:int,row:Array,count:int)->void:
	var kind:=int(row[0])
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=_mesh_for(kind)
	mm.instance_count=count
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if kind==JELLY:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var node:=MultiMeshInstance3D.new()
	node.name="Life_%d_%d"%[kind,index]
	node.multimesh=mm
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Draw-call ratchet (placement 2026-12-19): local cluster, range-cull
	# like lebellia_small_life so far moth/finch/jelly batches stop drawing.
	node.visibility_range_end=58.0+ceilf(Vector2(float(row[4]),float(row[6])).length())
	node.visibility_range_end_margin=6.0
	var box_centre:=Vector3(float(row[1]),float(row[2]),float(row[3]))
	node.position=box_centre
	node.custom_aabb=AABB(-Vector3(float(row[4]),float(row[5]),float(row[6]))-Vector3(1,1,1),(Vector3(float(row[4]),float(row[5]),float(row[6]))+Vector3.ONE)*2.0)
	add_child(node)
	var palette:Array=_palette(kind)
	for i in count:mm.set_instance_color(i,palette[i%palette.size()])
	var spots:=PackedVector3Array()
	spots.resize(count)
	var cluster:={"kind":kind,"row":row,"node":node,"mm":mm,"count":count,"index":index,"seed":index*37+kind*11,"spots":spots,"stamp":-1.0}
	clusters.append(cluster)
	_pose(cluster,0.0,true)

static func _palette(kind:int)->Array:
	match kind:
		MOTH:return [Color("e6dcff"),Color("fff0d4"),Color("cfe4f7"),Color("f5d9ec")]
		FINCH:return [Color("f2c46b"),Color("e08a6a"),Color("f4ecd6"),Color("9cc4d8")]
		JELLY:return [Color(.78,.9,1.0,.62),Color(.9,.8,1.0,.58),Color(.8,1.0,.92,.6)]
		_:return [Color("b9c9e8"),Color("d9d2f0"),Color("a8d0dc")]

static func _mesh_for(kind:int)->Mesh:
	match kind:
		MOTH:return _wing_mesh(.2,.12,0.0)
		FINCH:return _finch_mesh()
		JELLY:return _jelly_mesh()
		_:return _ray_mesh()

static func _wing_mesh(span:float,chord:float,body:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0,1.0]:
		for v in [Vector3(0,0,body),Vector3(side*span,0,chord),Vector3(side*span*.6,0,-chord)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

static func _finch_mesh()->ArrayMesh:
	var ball:=SphereMesh.new()
	ball.radius=.5;ball.height=1.0;ball.radial_segments=6;ball.rings=3
	var st:=SurfaceTool.new()
	st.append_from(ball,0,Transform3D(Basis.IDENTITY.scaled(Vector3(.13,.12,.24)),Vector3.ZERO))
	st.append_from(ball,0,Transform3D(Basis.IDENTITY.scaled(Vector3(.1,.1,.1)),Vector3(0,.05,.14)))
	st.append_from(_wing_mesh(.3,.1,.02),0,Transform3D.IDENTITY)
	return st.commit()

static func _jelly_mesh()->ArrayMesh:
	var dome:=SphereMesh.new()
	dome.radius=.5;dome.height=1.0;dome.is_hemisphere=true;dome.radial_segments=8;dome.rings=3
	var strand:=CylinderMesh.new()
	strand.top_radius=.02;strand.bottom_radius=.005;strand.height=.5;strand.radial_segments=3;strand.rings=1
	var st:=SurfaceTool.new()
	st.append_from(dome,0,Transform3D(Basis.IDENTITY.scaled(Vector3(.5,.4,.5)),Vector3.ZERO))
	for k in 3:
		var a:=float(k)*2.094
		st.append_from(strand,0,Transform3D(Basis.IDENTITY,Vector3(cos(a)*.1,-.25,sin(a)*.1)))
	return st.commit()

static func _ray_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri in [
		[Vector3(0,0,.5),Vector3(-.9,0,-.1),Vector3(0,0,-.3)],
		[Vector3(0,0,.5),Vector3(0,0,-.3),Vector3(.9,0,-.1)],
		[Vector3(-.04,0,-.3),Vector3(.04,0,-.3),Vector3(0,0,-1.1)]]:
		for v in tri:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

## Pure closed-form position inside the flight box (relative to the box centre).
## `i` is the creature index in the cluster, `seed` the cluster seed, `t` seconds.
static func creature_offset(kind:int,row:Array,i:int,seed_value:int,t:float)->Vector3:
	var rx:=float(row[4])
	var ry:=float(row[5])
	var rz:=float(row[6])
	var phase:=float(i)*2.399+float(seed_value)*.73
	var share:=.55+.45*fposmod(float(i)*.37+float(seed_value)*.11,1.0)
	match kind:
		MOTH:
			var a:=t*.35+phase
			return Vector3(sin(a)*rx*share,sin(a*2.3+phase)*ry,sin(a*1.31+phase*1.7)*rz*share)
		FINCH:
			var a:=t*(.42+.05*fposmod(float(seed_value),3.0))+float(seed_value)*.9+float(i)*.35
			return Vector3(cos(a)*rx*share,sin(a*3.0+phase)*ry,sin(a)*rz*share)
		JELLY:
			var a:=t*.12+phase
			return Vector3(sin(a)*rx*share,sin(t*.5+phase)*ry,cos(a*.8)*rz*share)
		_:
			var a:=t*.16+phase
			return Vector3(cos(a)*rx*share,sin(a*2.0)*ry,sin(a)*rz*share)

func _pose(cluster:Dictionary,seconds:float,still:bool)->void:
	var mm:MultiMesh=cluster.mm
	var row:Array=cluster.row
	var kind:int=cluster.kind
	var sd:int=cluster.seed
	var t:=0.0 if still else seconds
	var spots:PackedVector3Array=cluster.spots
	cluster.stamp=t
	for i in mm.instance_count:
		var at:=creature_offset(kind,row,i,sd,t)
		spots[i]=at
		var ahead:=creature_offset(kind,row,i,sd,t+.4)-at
		var yaw:=atan2(ahead.x,ahead.z) if Vector2(ahead.x,ahead.z).length_squared()>.00001 else float(i)
		var basis:=Basis(Vector3.UP,yaw)
		var phase:=float(i)*2.399
		match kind:
			MOTH:
				basis=basis.scaled_local(Vector3(.35+.65*absf(sin(t*9.0+phase)),1,1))
			FINCH:
				basis=basis.scaled_local(Vector3(.45+.55*absf(sin(t*11.0+phase)),1,1))
			JELLY:
				basis=Basis(Vector3.UP,phase).scaled_local(Vector3(1,.8+.2*sin(t*1.6+phase),1)*(.9+.15*float(i%3)))
			_:
				basis=basis*Basis(Vector3.FORWARD,sin(t*.16+phase)*.25)
				basis=basis.scaled_local(Vector3(.85+.15*sin(t*1.4+phase),1,1)*(.85+.3*float(i%2)))
		mm.set_instance_transform(i,Transform3D(basis,at))

## --- residents -----------------------------------------------------------------------

func _walker(index:int,row:Array)->void:
	var points:Array[Vector3]=[]
	for p:Array in row[5]:points.append(Vector3(float(p[0]),0,float(p[1])))
	var actor:=Sprite3D.new()
	actor.name="LifeResident_"+str(row[0])
	add_child(actor)
	Pixel3D.attach(actor,str(row[1]))
	actor.position=points[0]
	var rests:Array[float]=[]
	for r in row[4]:rests.append(float(r))
	var state:={"actor":actor,"points":points,"rests":rests,"speed":float(row[3]),"next":1,"rest":1.0+float(index%5)*.9,
		"dir":0,"frame":-1,"index":index,"x":points[0].x,"z":points[0].z}
	walkers.append(state)
	_face(state,0,0)

## Advance a route. Returns the movement taken this step. `hold` stops the resident in place.
## Pure of scene state so tests can drive it: it reads and writes only the dictionary.
static func walk_step(state:Dictionary,delta:float,hold:bool)->Vector3:
	if hold:return Vector3.ZERO
	if float(state.rest)>0.0:
		state.rest=maxf(0.0,float(state.rest)-delta)
		return Vector3.ZERO
	var points:Array=state.points
	var here:=Vector3(float(state.x),0,float(state.z))
	var dest:Vector3=points[int(state.next)]
	var stepped:=here.move_toward(dest,float(state.speed)*delta)
	state.x=stepped.x
	state.z=stepped.z
	if stepped.distance_squared_to(dest)<.0001:
		var rests:Array=state.rests
		state.rest=float(rests[int(state.next)%rests.size()])
		state.next=(int(state.next)+1)%points.size()
	return stepped-here

func _face(state:Dictionary,direction:int,column:int)->void:
	var key:int=direction*100+column
	if key==int(state.frame):return
	state.frame=key
	Pixel3D.select_frame(state.actor,direction,column)

func _panel_open()->bool:
	if not is_instance_valid(hud):return false
	var panel:Variant=hud.get("windows")
	return panel is Object and is_instance_valid(panel) and bool(panel.get("visible"))

func _tick_walkers(delta:float,reduced:bool,busy:bool)->void:
	var eye:=viewer.global_position if is_instance_valid(viewer) else Vector3(1e6,0,1e6)
	for state:Dictionary in walkers:
		var actor:Sprite3D=state.actor
		var near:=eye.distance_to(actor.global_position)<RESIDENT_CULL
		if actor.visible!=near:actor.visible=near
		if not near:continue
		var to:=eye-actor.global_position
		var close:=to.x*to.x+to.z*to.z<YIELD_RADIUS*YIELD_RADIUS
		var moved:=walk_step(state,delta,reduced or busy or close)
		actor.position=Vector3(float(state.x),0,float(state.z))
		var walking:=moved.length_squared()>.0000001
		if walking:state.dir=Pixel.dir_from(Vector2(moved.x,moved.z))
		elif close and not reduced:state.dir=Pixel.dir_from(Vector2(to.x,to.z))
		var column:=0 if reduced else (4+int(clock*7.0+float(state.index))%6 if walking else int(clock*3.0+float(state.index))%4)
		_face(state,int(state.dir),column)

## --- scheduling ----------------------------------------------------------------------

func tick(delta:float,reduced:bool)->void:
	clock+=delta
	tick_no+=1
	var eye:=viewer.global_position if is_instance_valid(viewer) else Vector3.ZERO
	for ci in clusters.size():
		var cluster:Dictionary=clusters[ci]
		var node:MultiMeshInstance3D=cluster.node
		var near:=not is_instance_valid(viewer) or eye.distance_to(node.global_position)<CREATURE_CULL
		if node.visible!=near:node.visible=near
		if not near:continue
		if reduced:
			if not frozen:_pose(cluster,0.0,true)
			continue
		# Stagger: each cluster is reposed on alternate ticks (every third in lite).
		if (tick_no+ci)%(3 if lite else 2)!=0:continue
		_pose(cluster,clock,false)
	frozen=reduced
	_tick_walkers(delta,reduced,_panel_open())

func _process(delta:float)->void:
	if not is_instance_valid(viewer):return
	accumulator+=delta
	if accumulator<(LITE_STEP if lite else STEP):return
	var passed:=minf(accumulator,.25)
	accumulator=0.0
	tick(passed,is_instance_valid(hud) and bool(hud.get("access_motion")))
