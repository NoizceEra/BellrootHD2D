extends Node3D
## Read-only, private QA encounter view. No gameplay or reward mutation.
const R=preload("res://scripts/underroot/routes.gd")
const P=preload("res://scripts/underroot/attack_patterns.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const E=preload("res://scripts/enemy.gd")
const Policy=preload("res://scripts/underroot/campaign_policy.gd")
const ROSTER={"underroot_lumenwater":["bonewatch","root_husk","sporeling","root_crawler","lantern_moth"],"underroot_archive":["brass_revenant"]}
var actors:Dictionary={}
var warnings:Dictionary={}
var casts:Dictionary={}
var health:Dictionary={}
static func number(v:Variant,lo:float,hi:float)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi
static func point(v:Variant)->Vector3:
	if not v is Dictionary or not number(v.get("x"),-2000,2000) or not number(v.get("z"),-2000,2000):return Vector3(INF,0,INF)
	return Vector3(float(v.x),0,float(v.z))
static func valid_packet(data:Dictionary,region:String,instance:String)->bool:
	if data.get("type")!="underroot_encounters" or data.get("region")!=region or data.get("instance")!=instance or instance.is_empty() or not ROSTER.has(region):return false
	var rows:Variant=data.get("foes")
	var events:Variant=data.get("events")
	if not rows is Array or rows.size()>ROSTER[region].size() or not events is Array or events.size()>ROSTER[region].size()*2:return false
	var seen:Dictionary={}
	for row in rows:
		if not row is Dictionary or not row.get("id") is String or not row.id in ROSTER[region] or seen.has(row.id):return false
		if R.at(point(row))!=region or not number(row.get("max_hp"),1,180) or not number(row.get("hp"),0,float(row.max_hp)):return false
		seen[row.id]=true
		var wind:Variant=row.get("windup")
		if wind==null:continue
		if not wind is Dictionary or not number(wind.get("cast"),1,9007199254740991) or int(wind.cast)!=wind.cast or not number(wind.get("remaining"),0,2):return false
		if R.at(point(wind.get("origin")))!=region:return false
		var axis:=point(wind.get("axis"))
		if not axis.is_finite() or axis.length()>12:return false
	for event in events:
		if not event is Dictionary or not event.get("id") in ROSTER[region] or not event.get("kind") in ["tell","resolve"] or not number(event.get("cast"),1,9007199254740991):return false
	return true
static func valid_vitals(data:Dictionary,region:String,instance:String)->bool:
	return data.get("type")=="underroot_encounter_vitals" and data.get("region")==region and data.get("instance")==instance and not instance.is_empty() and number(data.get("hp"),0,100) and data.get("max_hp")==100 and number(data.get("shield"),0,100) and data.get("downed") is bool and data.downed==(data.hp==0) and number(data.get("recovery_ms"),0,20000)
func clear()->void:
	for n in get_children():n.free()
	actors.clear()
	warnings.clear()
	casts.clear()
	health.clear()
func remove_warning(id:String)->void:
	if warnings.has(id):
		warnings[id].free()
		warnings.erase(id)
	casts.erase(id)
func _warning(id:String,wind:Dictionary)->void:
	var spec:Dictionary=P.spec(id)
	var origin:=point(wind.origin)
	var axis:=point(wind.axis)
	var root:=Node3D.new()
	add_child(root)
	root.global_position=origin
	var mat:=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(1,.53,.19,.48)
	var m:=MeshInstance3D.new()
	if spec.shape=="line":
		var mesh:=BoxMesh.new()
		mesh.size=Vector3(spec.width,.035,spec.length)
		m.mesh=mesh
		m.rotation.y=atan2(axis.x,axis.z) if axis.length()>.01 else 0.0
	elif spec.shape=="ring":
		var mesh:=TorusMesh.new()
		mesh.inner_radius=spec.inner
		mesh.outer_radius=spec.radius
		m.mesh=mesh
		m.scale.y=.025
	else:
		var mesh:=CylinderMesh.new()
		mesh.top_radius=spec.radius
		mesh.bottom_radius=spec.radius
		mesh.height=.035
		m.mesh=mesh
	m.material_override=mat
	root.add_child(m)
	m.position.y=.1
	var label:=Label3D.new()
	label.text=spec.name+" | "+("SIDESTEP" if spec.shape=="line" else ("CENTER / OUT" if spec.shape=="ring" else "STEP OUT"))
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=40
	label.outline_size=9
	label.pixel_size=.009
	root.add_child(label)
	label.position.y=1.7
	warnings[id]=root
	casts[id]=int(wind.cast)
func apply(data:Dictionary,region:String,instance:String)->bool:
	if not valid_packet(data,region,instance):return false
	var seen:Dictionary={}
	for row in data.foes:
		var id:String=row.id
		if row.hp==0:continue
		seen[id]=true
		if not actors.has(id):
			var sprite:=Sprite3D.new()
			sprite.texture=E.frame_of("deep_"+str(C.FOES[id].art) if Policy.deep_combat_enabled() else "imp",0,0)
			sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sprite.pixel_size=.022
			sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			add_child(sprite)
			actors[id]=sprite
			var label:=Label3D.new()
			label.name="Vitals"
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.font_size=28
			label.outline_size=8
			label.pixel_size=.008
			sprite.add_child(label)
			label.position.y=1.0
		actors[id].get_node("Vitals").text="%s  %d/%d" % [C.FOES[id].name,int(row.hp),int(row.max_hp)]
		actors[id].global_position=point(row)+Vector3.UP*.9
		var wind:Variant=row.get("windup")
		if wind==null:remove_warning(id)
		elif casts.get(id,-1)!=int(wind.cast):
			remove_warning(id)
			_warning(id,wind)
	for id in actors.keys():
		if not seen.has(id):
			remove_warning(id)
			actors[id].free()
			actors.erase(id)
	return true
func nearest(at:Vector3)->String:
	var best:=""
	var distance:=7.2
	for id in actors:
		var pos:Vector3=actors[id].global_position
		pos.y=at.y
		var d:=at.distance_to(pos)
		if d<distance:
			best=id
			distance=d
	return best
func apply_health(data:Dictionary,region:String,instance:String)->bool:
	if not valid_vitals(data,region,instance):return false
	health=data.duplicate(true)
	return true
