extends Node3D
## Cosmetic small life: finches, butterflies, fireflies, and short strolls for the
## outer-land residents. No collision, interaction, lights, textures or authority.
const Pixel3D:=preload("res://scripts/capital_species_3d.gd")
const BIRD:=0
const BUTTERFLY:=1
const FIREFLY:=2
const STEP:=0.066
const CULL:=32.0
## Residents start home while a visitor is this close to their talking spot.
const RECALL:=9.0
const WALK_SPEED:=1.3
const POST_REST:=7.0

# [kind, x, z, count, lite count] relative to the region centre.
const CITY:=[
	[BUTTERFLY,-43.0,31.0,9,4],
	[FIREFLY,-33.0,43.0,14,0],
	[BIRD,9.0,42.0,5,3],
	[BIRD,-11.0,57.0,6,0],
	[FIREFLY,11.0,61.0,12,4],
	[BUTTERFLY,8.0,-42.0,6,0],
	[BUTTERFLY,33.0,-31.0,6,0],
]
const OUTER:={
	"crown_north":[[BIRD,4.0,4.5,5,3],[BIRD,-13.0,-3.5,4,0]],
	"crown_northeast":[[BUTTERFLY,-10.0,7.0,9,4],[BIRD,8.0,4.0,4,0]],
	"crown_southeast":[[BIRD,-7.0,8.0,6,3],[BUTTERFLY,9.0,4.0,7,0]],
	"crown_south":[[BIRD,7.0,4.0,4,3],[FIREFLY,-9.0,7.0,10,0]],
	"crown_southwest":[[FIREFLY,-7.0,7.0,16,6],[BUTTERFLY,9.0,4.0,7,0]],
	"crown_west":[[BIRD,7.0,4.0,6,3],[BIRD,-10.0,4.0,4,0]],
	"crown_northwest":[[FIREFLY,7.0,6.0,14,5],[BUTTERFLY,-9.0,5.0,6,0]],
	"lebellia_rootwalk":[[BUTTERFLY,-9.0,5.0,8,4],[FIREFLY,9.0,5.0,10,0]],
	"lebellia_silkterrace":[[BUTTERFLY,9.0,5.0,9,4],[BIRD,-10.0,4.0,4,0]],
	"lebellia_orchard":[[BIRD,8.0,4.5,6,3],[BUTTERFLY,-9.0,5.0,8,0]],
}

var viewer:Node3D
var hud:Node
var clusters:Array=[]
var strollers:Array=[]
var clock:=0.0
var accumulator:=0.0

static func city(parent:Node3D,centre:Vector3,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	var n=load("res://scripts/lebellia_small_life.gd").new()
	n.name="LebelliaSmallLife"
	n._setup(parent,centre,lite,CITY,player,options)
	return n

static func outer(parent:Node3D,id:String,centre:Vector3,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	var n=load("res://scripts/lebellia_small_life.gd").new()
	n.name="CrownlandSmallLife"
	n._setup(parent,centre,lite,OUTER.get(id,[]),player,options)
	return n

func _setup(parent:Node3D,centre:Vector3,lite:bool,rows:Array,player:Node3D,options:Node)->void:
	position=centre
	viewer=player
	hud=options
	parent.add_child(self)
	for index in rows.size():
		var row:Array=rows[index]
		var count:int=row[4] if lite else row[3]
		if count>0:_cluster(int(row[0]),Vector3(row[1],0,row[2]),count,index)
	set_process(is_instance_valid(viewer))

func _cluster(kind:int,at:Vector3,count:int,index:int)->void:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=_bird_mesh() if kind==BIRD else (_wing_mesh() if kind==BUTTERFLY else _dot_mesh())
	mm.instance_count=count
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=1.0
	if kind!=BIRD:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind==BUTTERFLY:mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var node:=MultiMeshInstance3D.new()
	node.name="Small_%d_%d"%[kind,index]
	node.position=at
	node.multimesh=mm
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Local cluster (12 m AABB at `at`): range-cull like kit landmarks so
	# far bird/butterfly/firefly batches stop drawing (opt 2026-12-18).
	node.visibility_range_end=58.0
	node.visibility_range_end_margin=6.0
	node.custom_aabb=AABB(Vector3(-6,-.5,-6),Vector3(12,7,12))
	add_child(node)
	var rng:=RandomNumberGenerator.new()
	rng.seed=7717+index*131+kind
	var homes:Array=[]
	var palette:Array=[
		[Color("8a6a4f"),Color("b49b70"),Color("6d7f86"),Color("c78a62")],
		[Color("f5bfda"),Color("f7d56f"),Color("a9d8f0"),Color("fff4dc")],
		[Color("ffe9a0"),Color("e6f59a")]][kind]
	for i in count:
		var spread:=2.2 if kind==BIRD else 2.8
		homes.append(Vector3(rng.randf_range(-spread,spread),0,rng.randf_range(-spread*.7,spread*.7)))
		mm.set_instance_color(i,palette[i%palette.size()])
	var cluster:={"kind":kind,"node":node,"mm":mm,"homes":homes,"flight":0.0}
	clusters.append(cluster)
	_pose(cluster,float(index)*1.7,false)

static func _bird_mesh()->ArrayMesh:
	var ball:=SphereMesh.new()
	ball.radius=.5;ball.height=1.0;ball.radial_segments=6;ball.rings=3
	var tail:=BoxMesh.new()
	tail.size=Vector3(.09,.04,.18)
	var st:=SurfaceTool.new()
	st.append_from(ball,0,Transform3D(Basis.IDENTITY.scaled(Vector3(.2,.2,.3)),Vector3(0,.13,0)))
	st.append_from(ball,0,Transform3D(Basis.IDENTITY.scaled(Vector3(.15,.15,.15)),Vector3(0,.26,.12)))
	st.append_from(tail,0,Transform3D(Basis(Vector3.RIGHT,.45),Vector3(0,.17,-.2)))
	return st.commit()

static func _wing_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0,1.0]:
		for v in [Vector3.ZERO,Vector3(side*.17,0,.1),Vector3(side*.11,0,-.11)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

static func _dot_mesh()->Mesh:
	var dot:=SphereMesh.new()
	dot.radius=.035;dot.height=.07;dot.radial_segments=4;dot.rings=2
	return dot

func _pose(cluster:Dictionary,seconds:float,reduced:bool)->void:
	var mm:MultiMesh=cluster.mm
	var t:=0.0 if reduced else seconds
	for i in mm.instance_count:
		var home:Vector3=cluster.homes[i]
		var phase:=float(i)*2.39
		var at:=home
		var basis:=Basis.IDENTITY
		match int(cluster.kind):
			BIRD:
				var lift:float=cluster.flight
				# Hop about and peck, or scatter upward in a loose ring from a visitor.
				var hop:=fposmod(t*.45+phase,1.0)
				var yaw:=phase+floorf(t*.45+phase)*1.9
				at+=Vector3(sin(yaw),0,cos(yaw))*(.22*minf(hop*4.0,1.0))
				at.y=absf(sin(minf(hop*4.0,1.0)*PI))*.09
				basis=Basis(Vector3.UP,yaw)
				if hop>.6 and fposmod(t*2.0+phase,1.0)<.4:basis=basis*Basis(Vector3.RIGHT,.5)
				if lift>0.0:
					var arc:=t*1.7+phase
					at=at.lerp(home*1.4+Vector3(cos(arc)*1.3,2.6+.4*sin(arc*2.0),sin(arc)*1.3),smoothstep(0.0,1.0,lift))
					basis=Basis(Vector3.UP,-arc)
			BUTTERFLY:
				var a:=t*.6+phase
				at+=Vector3(cos(a)*.7,.7+.3*sin(t*1.9+phase),sin(a*1.3)*.5)
				basis=Basis(Vector3.UP,-a).scaled_local(Vector3(.35+.65*absf(sin(t*9.0+phase)),1,1))
			FIREFLY:
				at+=Vector3(sin(t*.5+phase)*.5,.55+fposmod(phase,1.0)+.25*sin(t*.8+phase*3.0),cos(t*.37+phase)*.5)
				basis=Basis.IDENTITY.scaled(Vector3.ONE*(.55+.45*maxf(0.0,sin(t*2.2+phase*4.0))))
		mm.set_instance_transform(i,Transform3D(basis,at))

## actor keeps its interaction spot: it only wanders to `away` while nobody is near.
func add_stroller(actor:Sprite3D,away:Vector3,sign_label:Label3D=null,delay:=0.0)->void:
	if not is_instance_valid(actor):return
	var sign_offset:=Vector3.ZERO
	if is_instance_valid(sign_label):sign_offset=sign_label.position-actor.position
	strollers.append({"actor":actor,"home":actor.position,"away":actor.position+away,"label":sign_label,"offset":sign_offset,
		"at":0.0,"goal":0.0,"rest":2.0+delay,"facing":0,"frame":-1})

func _stroll(s:Dictionary,delta:float,reduced:bool)->void:
	var actor:Sprite3D=s.actor
	var home:Vector3=s.home
	var away:Vector3=s.away
	var parent:=actor.get_parent() as Node3D
	var post:=parent.to_global(home)
	var visitor:=viewer.global_position.distance_to(post)<RECALL
	if reduced:
		s.at=0.0;s.goal=0.0
	elif visitor:
		s.goal=0.0;s.rest=POST_REST
	elif s.rest>0.0:
		s.rest-=delta
	elif is_equal_approx(s.at,s.goal):
		s.goal=1.0-float(s.goal);s.rest=0.0
	var previous:float=s.at
	s.at=move_toward(previous,float(s.goal),delta*WALK_SPEED/maxf(home.distance_to(away),.1))
	var walking:=not is_equal_approx(previous,s.at) and not reduced
	if walking:
		var heading:Vector3=(away-home)*signf(float(s.at)-previous)
		s.facing=Pixel.dir_from(Vector2(heading.x,heading.z))
		if is_equal_approx(s.at,s.goal) and not visitor:s.rest=POST_REST
	elif visitor and not reduced:
		var to_viewer:=viewer.global_position-actor.global_position
		if Vector2(to_viewer.x,to_viewer.z).length()>.05:s.facing=Pixel.dir_from(Vector2(to_viewer.x,to_viewer.z))
	actor.position=home.lerp(away,float(s.at))
	if is_instance_valid(s.label):s.label.position=actor.position+s.offset
	var col:=0 if reduced else (4+int(clock*7.0)%6 if walking else int(clock*3.0)%4)
	var frame:int=int(s.facing)*100+col
	if frame!=int(s.frame):
		s.frame=frame
		Pixel3D.select_frame(actor,int(s.facing),col)

func tick(delta:float,reduced:bool)->void:
	clock+=delta
	for cluster:Dictionary in clusters:
		var node:MultiMeshInstance3D=cluster.node
		var distance:=viewer.global_position.distance_to(node.global_position) if is_instance_valid(viewer) else 0.0
		if distance>CULL:continue
		if int(cluster.kind)==BIRD:
			cluster.flight=move_toward(float(cluster.flight),1.0 if distance<4.5 and not reduced else 0.0,delta*(1.6 if distance<4.5 else .5))
		_pose(cluster,clock,reduced)
	for s:Dictionary in strollers:
		if is_instance_valid(s.actor) and viewer.global_position.distance_to(s.actor.global_position)<CULL:_stroll(s,delta,reduced)

func _process(delta:float)->void:
	if not is_instance_valid(viewer):return
	accumulator+=delta
	if accumulator<STEP:return
	var passed:=minf(accumulator,.25)
	accumulator=0.0
	tick(passed,is_instance_valid(hud) and bool(hud.get("access_motion")))
