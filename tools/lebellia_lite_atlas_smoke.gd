extends SceneTree
const City=preload("res://scripts/lebellia.gd")
const Lite=preload("res://scripts/lite.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Population=preload("res://scripts/lebellia_population.gd")
class RoomHost extends Node3D:
	var game:Node=null
	var lamps:Array=[]
	var mats:Dictionary={}
	func _init()->void:
		for key in ["wood","plaster","brick","window","roof_blue","roof_red","stone","cobble","gold","dark","grass","water","leaf","seed_glow"]:
			mats[key]=StandardMaterial3D.new()
	func _glow(c:Color,energy:float)->StandardMaterial3D:
		var m:=StandardMaterial3D.new()
		m.albedo_color=c;m.emission_enabled=true;m.emission=c;m.emission_energy_multiplier=energy
		return m
	func _mesh(m:Mesh,pos:Vector3,mat:Material)->MeshInstance3D:
		var n:=MeshInstance3D.new();n.mesh=m;n.position=pos;n.material_override=mat;add_child(n)
		return n
	func _box(pos:Vector3,size:Vector3,mat:Material,solid:=false)->MeshInstance3D:
		var m:=BoxMesh.new();m.size=size
		if solid:_collider(pos,size)
		return _mesh(m,pos,mat)
	func _cyl(pos:Vector3,top:float,bottom:float,h:float,mat:Material,sides:=10)->MeshInstance3D:
		var m:=CylinderMesh.new();m.top_radius=top;m.bottom_radius=bottom;m.height=h;m.radial_segments=sides
		return _mesh(m,pos,mat)
	func _collider(pos:Vector3,size:Vector3)->StaticBody3D:
		var b:=StaticBody3D.new();var c:=CollisionShape3D.new();var s:=BoxShape3D.new()
		s.size=size;c.shape=s;b.add_child(c);b.position=pos;add_child(b);return b
	func _prop(scene:PackedScene,pos:Vector3,scale_by:=1.0,yaw:=0.0)->Node3D:
		var n:=scene.instantiate() as Node3D
		n.position=pos;n.scale=Vector3.ONE*scale_by;n.rotation.y=yaw;add_child(n);return n
	func _light(pos:Vector3,color:Color,energy:float,reach:float,shadows:bool)->OmniLight3D:
		var n:=OmniLight3D.new();n.position=pos;n.light_color=color;n.light_energy=energy;n.omni_range=reach;n.shadow_enabled=shadows;add_child(n);return n
	func _mat(tex:Texture2D,scale_uv:=.5,rough:=.9)->StandardMaterial3D:
		var m:=StandardMaterial3D.new()
		m.albedo_texture=tex;m.roughness=rough
		return m
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CAPITAL_LITE_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		Models.release_cache()
		var host:=RoomHost.new();root.add_child(host)
		Population.build(host,City.layout())
		var ids:Dictionary={}
		var textures:Dictionary={}
		for raw in host.get_children():
			var actor:=raw as Sprite3D
			if actor==null:continue
			var id:String=actor.get_meta("capital_model_id","")
			ids[id]=true
			var expected:String=Models.atlas_id(id,lite)
			check(actor.cast_shadow==(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if lite else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED),"shadow profile")
			for direction in 8:
				for col in [0,3,4,9]:
					check(Models.select_frame(actor,direction,col),"frame "+id)
					var f:=actor.texture as AtlasTexture
					check(f!=null and f.atlas.resource_path.ends_with("/"+expected+".png"),"correct source "+id)
					check(f.region==Rect2(col*80,direction*80,80,80),"frame geometry")
			textures[expected]=true
		check(ids.size()==24,"all unique identities preserved")
		check(textures.size()==(4 if lite else 24),"atlas budget")
		check(Models.frames.size()<=(128 if lite else 512),"cache budget")
		var first:=host.get_child(0) as Sprite3D
		var old:=first.texture
		Models.release_cache()
		check(Models.frames.is_empty() and first.texture==old,"cache clear preserves visible frame")
		check(Models.select_frame(first,1,2),"animation resumes")
		print("ATLAS_PROFILE lite=",lite," identities=",ids.size()," atlas_count=",textures.size())
		host.free()
		await process_frame
	# Build actual capital geometry and residents with minimal material host in Lite.
	Lite.cached=1
	Models.release_cache()
	var capital:=RoomHost.new();root.add_child(capital)
	var started:=Time.get_ticks_msec()
	City.build(capital)
	print("CAPITAL_BUILD_MS ",Time.get_ticks_msec()-started," nodes=",capital.get_child_count())
	check(capital.get_node_or_null("LebelliaHeartroot")!=null,"heartroot")
	check(capital.get_node_or_null("lebellia_gate")!=null,"gate steward")
	check(capital.get_node_or_null("CapitalWardLife")!=null,"ward residents")
	check(City.nearby(City.GATE)=="entry" and City.nearby(City.WILLOW_GATE)=="entry","both entrances")
	await physics_frame
	await physics_frame
	for x in [-.65,0.0,.65]:
		for z in [-.65,0.0,.65]:
			var point:=PhysicsPointQueryParameters3D.new()
			point.position=City.ARRIVAL+Vector3(x,.65,z)
			point.collision_mask=1
			check(capital.get_world_3d().direct_space_state.intersect_point(point).is_empty(),"arrival clearance")
	capital.free()
	Models.release_cache()
	Lite.cached=-1
	print("CAPITAL_LITE_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
