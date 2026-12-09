extends SubViewportContainer
## Isometric private expedition view, separate from the outdoor world and local saves.
const Actor := preload("res://scripts/online_visual.gd")
var viewport: SubViewport
var room: Node3D
var figures := {}
var floor_ready := false
var enemy: Node3D
var warning: MeshInstance3D
var rune_nodes := {}
var checkpoint: MeshInstance3D
var gate: MeshInstance3D
var enemy_wave:=-1
var materials := {}
var current_id := ""

func _ready() -> void:
	custom_minimum_size=Vector2(340,230)
	stretch=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	viewport=SubViewport.new()
	viewport.size=Vector2i(340,230)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	room=Node3D.new()
	viewport.add_child(room)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("111d24")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("b8c7c7")
	env.environment.ambient_light_energy=.72
	room.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-35,0)
	sun.light_color=Color("ffe2ae")
	sun.light_energy=1.2
	room.add_child(sun)
	var camera:=Camera3D.new()
	room.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=10.6
	camera.position=Vector3(8.4,12.8,15.5)
	camera.look_at(Vector3(4,0,4.5))
	camera.current=true

func _mat(color: Color,glow := false) -> StandardMaterial3D:
	var key:=str(color)+str(glow)
	if not materials.has(key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=color
		mat.roughness=.85
		mat.emission_enabled=glow
		mat.emission=color*.6
		materials[key]=mat
	return materials[key]

func _mesh(mesh: Mesh,at: Vector3,tint: Color,glow := false) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=_mat(tint,glow)
	node.position=at
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(node)
	return node

func _box(at: Vector3,size: Vector3,tint: Color) -> MeshInstance3D:
	var mesh:=BoxMesh.new()
	mesh.size=size
	return _mesh(mesh,at,tint)

func _ring(at: Vector3,radius: float,tint: Color) -> MeshInstance3D:
	var ring:=TorusMesh.new()
	ring.inner_radius=radius*.85
	ring.outer_radius=radius
	return _mesh(ring,at,tint,true)

func _build(space: Dictionary) -> void:
	floor_ready=true
	var wall_keys:={}
	for w in space.get("walls",[]):
		wall_keys[Vector2i(int(w[0]),int(w[1]))]=true
	for z in range(1,9):
		for x in range(1,8):
			var tile:=Vector2i(x,z)
			_box(Vector3(x,-.12,z),Vector3(.97,.2,.97),Color("454e4c") if (x+z)%2==0 else Color("3b4544"))
			if wall_keys.has(tile):
				_box(Vector3(x,.5,z),Vector3(.94,1.05,.94),Color("675951"))
				_box(Vector3(x,1.04,z),Vector3(.99,.14,.99),Color("b49b73"))
	for x in range(0,9):
		_box(Vector3(x,.35,0),Vector3(.96,.75,.96),Color("5b5551"))
		_box(Vector3(x,.35,9),Vector3(.96,.75,.96),Color("5b5551"))
	for z in range(1,9):
		_box(Vector3(0,.35,z),Vector3(.96,.75,.96),Color("5b5551"))
		_box(Vector3(8,.35,z),Vector3(.96,.75,.96),Color("5b5551"))
	for rune in space.get("runes",[]):
		var tint:=Color("e6bb72") if rune.id=="anchor" else Color("86cbd3")
		rune_nodes[str(rune.id)]=_ring(Vector3(float(rune.x),.07,float(rune.z)),.44,tint)
	checkpoint=_ring(Vector3(4,.08,3),.48,Color("a8e5aa"))
	gate=_box(Vector3(4,.5,2.5),Vector3(.9,1,.12),Color("a58454"))
	var crystal:=PrismMesh.new()
	crystal.size=Vector3(.45,.8,.45)
	for pos in [Vector3(1,.65,1),Vector3(7,.65,1),Vector3(1,.65,8),Vector3(7,.65,8)]:
		_mesh(crystal,pos,Color("a9c4bd"),true)
	warning=_ring(Vector3(4,.04,4),2.5,Color("ff8b68"))
	warning.hide()

func apply_state(data: Dictionary) -> void:
	var space: Dictionary=data.get("space",{})
	visible=not space.is_empty() and data.get("phase","")!="invite"
	if space.is_empty():
		return
	var id:=str(data.get("id",""))
	if id!=current_id:
		for child in room.get_children():
			if child is MeshInstance3D or child is Actor:
				room.remove_child(child)
				child.queue_free()
		figures.clear()
		rune_nodes.clear()
		enemy=null
		enemy_wave=-1
		floor_ready=false
		current_id=id
	if not floor_ready:
		_build(space)
	var roster: Dictionary={}
	for entry in data.get("roster",[]):
		roster[str(entry.id)]=entry
	for p in space.get("players",[]):
		var pid:=str(p.id)
		var member: Dictionary=roster.get(pid,{})
		if not figures.has(pid):
			var actor:=Actor.new()
			actor.configure(str(member.get("name","Ally")),str(member.get("class_id","hammer")))
			actor.presence_only=true
			room.add_child(actor)
			figures[pid]=actor
		var figure: Node3D=figures[pid]
		figure.scale=Vector3.ONE*1.20
		figure.visible=bool(member.get("online",true))
		figure.apply_snapshot({"x":p.x,"z":p.z})
		if pid==str(space.get("self","")):
			figure.plate.modulate=Color("f2d281")
	for rune_id in rune_nodes:
		var lit:=false
		for member in roster.values():
			if str(member.get("rune",""))==rune_id:
				lit=true
		rune_nodes[rune_id].scale=Vector3.ONE*(1.16 if lit else 1.0)
	var foe: Dictionary=space.get("enemy",{})
	var wave:=int(data.get("wave",0))
	if enemy==null or enemy_wave!=wave:
		if enemy!=null:
			room.remove_child(enemy)
			enemy.queue_free()
		enemy=Actor.new()
		enemy.configure("Vault Guardian","boss" if wave==1 else "golem",true)
		room.add_child(enemy)
		enemy_wave=wave
	gate.visible=wave==0
	enemy.label_name=str(data.get("enemy","Guardian"))
	enemy.apply_snapshot({"x":foe.get("x",4),"z":foe.get("z",4),"hp":data.get("hp",0),"max_hp":maxi(1,int(data.get("max_hp",1)))})
	enemy.visible=data.get("phase","")=="combat"
	warning.position=Vector3(float(foe.get("x",4)),.04,float(foe.get("z",4)))
	warning.visible=int(data.get("pulse_ms",0))>0 and enemy.visible
	checkpoint.visible=data.get("phase","")=="checkpoint"
