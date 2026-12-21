extends RefCounted
## Swamp ambience and marsh-edge dressing for Willowmere.
## Ring flora stands in the water outside every walkable rail (no colliders, no lane
## blockers); mist cards, fireflies, lantern glows and a murkier water shader make the
## region read as a fen without touching the fixed weather mechanic.
const Kit=preload("res://scripts/lebellia_environment.gd")
const ROW_BASE:=Vector3(-140,0,-75)
const GARDEN_BASE:=Vector3(-65,0,-76)
const QUAY_BASE:=Vector3(-100,0,-110)
const SEDGE_BASE:=Vector3(-61,0,-129)
const FEN_CENTRE:=Vector3(-100,0,-140)
const REEDGATE_CENTRE:=Vector3(-100,0,-75)
const WATER_Y:=-1.03
static var _soft_texture:ImageTexture

static func water_mat()->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://shaders/water.gdshader")
	m.set_shader_parameter("deep_tone",Color("0c2a22"))
	m.set_shader_parameter("shallow_tone",Color("245a46"))
	m.set_shader_parameter("sky_glint",Color("a8c8a0"))
	m.set_shader_parameter("wave_speed",0.32)
	m.set_shader_parameter("foam_width",0.03)
	return m

## Soft radial sprite used by both the mist cards and the firefly dots.
static func soft_texture()->ImageTexture:
	if _soft_texture!=null:
		return _soft_texture
	var n:=48
	var img:=Image.create(n,n,false,Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d:=Vector2((x+0.5)/n-0.5,(y+0.5)/n-0.5).length()*2.0
			var a:=clampf(1.0-d,0.0,1.0)
			img.set_pixel(x,y,Color(1,1,1,a*a*(3.0-2.0*a)))
	_soft_texture=ImageTexture.create_from_image(img)
	return _soft_texture

static func flora(world:Node3D,id:String,at:Vector3,yaw:float,scale_by:float)->Node3D:
	var n:=Kit.prop(world,"swamp_"+id,at,scale_by,yaw,"willowmere_swamp")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("swamp_asset",id)
		if world.has_meta("swamp_life") and is_instance_valid(world.get_meta("swamp_life")):
			(world.get_meta("swamp_life") as Node).call("register",n,id)
	return n

## True when this water point must stay clear (rails, bridges or any district ground).
## Island footprints (world-space rects) that get a marsh ring, backdrop wall and lily rafts.
static func islands(kind:String)->Array:
	if kind=="reedgate":
		return [Rect2(-120,-93,40,36)]
	return [Rect2(-124.8,-161.8,49.6,43.6),Rect2(-70.6,-137.6,19.2,17.2),Rect2(-70,-157,18,20),Rect2(-52,-157,28,20),Rect2(-52,-137.6,28,16.4),Rect2(-112,-118,24,16)]

static func _blocked(p:Vector3)->bool:
	if absf(p.x-REEDGATE_CENTRE.x)<=21.2 and absf(p.z-REEDGATE_CENTRE.z)<=19.2:return true
	if absf(p.x-ROW_BASE.x)<=13.2 and absf(p.z-ROW_BASE.z)<=12.2:return true
	if p.x>=-129.5 and p.x<=-119.2 and absf(p.z-ROW_BASE.z)<=3.2:return true
	if absf(p.x-GARDEN_BASE.x)<=12.4 and absf(p.z-GARDEN_BASE.z)<=11.4:return true
	if p.x>=-81.2 and p.x<=-75.6 and absf(p.z-GARDEN_BASE.z)<=3.2:return true
	if load("res://scripts/willowmere_fen.gd").holds(p):return true
	return false

static func _in_water(p:Vector3,kind:String)->bool:
	var reed:=Rect2(-138,-106,76,62)
	var row:=Rect2(-158,-90,20,30)
	var fen:=Rect2(-136,-171,124,62)
	if kind=="reedgate":
		return reed.has_point(Vector2(p.x,p.z)) or row.has_point(Vector2(p.x,p.z))
	return fen.has_point(Vector2(p.x,p.z)) or reed.has_point(Vector2(p.x,p.z))

## Ring of marsh flora around rectangular islands: walks each edge and scatters a
## weighted pick of cypress, mangrove, root knees, reed beds, lily rafts, logs and herons.
static func ring(world:Node3D,islands:Array,kind:String,lite:bool,seed_value:int)->int:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var used:Array[Vector2]=[]
	var step:=7.0 if lite else 3.4
	var placed:=0
	for rect in islands:
		var r:Rect2=rect
		var corners:=[r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
		for side in 4:
			var from:Vector2=corners[side]
			var along:Vector2=corners[(side+1)%4]-from
			var length:=along.length()
			var dir:=along/length
			var out:=Vector2(dir.y,-dir.x)
			var at:=0.0
			while at<length:
				at+=step+rng.randf_range(-.6,.9)
				var p2:=from+dir*at+out*rng.randf_range(1.7,3.7)
				var p:=Vector3(p2.x,WATER_Y,p2.y)
				if not _in_water(p,kind) or _blocked(p):continue
				var clash:=false
				for u in used:
					if u.distance_to(p2)<2.3:
						clash=true
						break
				if clash:continue
				used.append(p2)
				if _pick(world,p,rng):placed+=1
	return placed

static func _pick(world:Node3D,p:Vector3,rng:RandomNumberGenerator)->bool:
	var roll:=rng.randf()
	var yaw:=rng.randf_range(0.0,TAU)
	var n:Node3D
	if roll<0.26:
		n=flora(world,"cypress",p,rng.randf_range(0,TAU),rng.randf_range(.85,1.25))
	elif roll<0.46:
		n=flora(world,"mangrove",p,rng.randf_range(0,TAU),rng.randf_range(.85,1.15))
	elif roll<0.58:
		n=flora(world,"knees",p+Vector3(0,.35,0),rng.randf_range(0,TAU),rng.randf_range(.9,1.2))
	elif roll<0.80:
		n=flora(world,"reeds",p,rng.randf_range(0,TAU),rng.randf_range(.9,1.35))
	elif roll<0.90:
		n=flora(world,"lilies",p+Vector3(0,-.02,0),rng.randf_range(0,TAU),rng.randf_range(1.0,1.55))
	elif roll<0.95:
		n=flora(world,"log",p,rng.randf_range(0,TAU),rng.randf_range(.9,1.2))
	elif roll<0.975:
		n=flora(world,"heron",p,rng.randf_range(-.5,.5),1.0)
	else:
		n=flora(world,"fungus",p+Vector3(0,.55,0),rng.randf_range(0,TAU),rng.randf_range(.9,1.15))
	return n!=null

## Low translucent fog cards drifting over an area.
static func mist(world:Node3D,at:Vector3,extent:Vector2,count:int)->void:
	var mesh:=QuadMesh.new()
	mesh.size=Vector2(1,1)
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=soft_texture()
	mat.albedo_color=Color(0.78,0.88,0.80,0.52)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale=true
	mat.disable_receive_shadows=true
	mat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
	mesh.material=mat
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=count
	var rng:=RandomNumberGenerator.new()
	rng.seed=int(absf(at.x)*13.0+absf(at.z)*7.0+extent.x)
	for i in count:
		var s:=rng.randf_range(6.0,11.5)
		var h:=s*rng.randf_range(.32,.46)
		var pos:=Vector3(rng.randf_range(-extent.x,extent.x),rng.randf_range(.35,1.2),rng.randf_range(-extent.y,extent.y))
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(s,h,1.0)),pos))
	var node:=MultiMeshInstance3D.new()
	node.name="SwampMist"
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Draw-call ratchet: cards are local to `at` and the node sits
	# there, so mist range-culls at 58 m + patch spread (margin 6)
	# instead of drawing from any distance -- and Lite's 52 m sweep
	# no longer measures from the world origin and hides it in-region.
	node.position=at
	node.visibility_range_end=58.0+ceilf(extent.length())
	node.visibility_range_end_margin=6.0
	node.custom_aabb=AABB(Vector3(-extent.x-6.0,-3.0,-extent.y-6.0),Vector3(extent.x*2.0+12.0,8.0,extent.y*2.0+12.0))
	world.add_child(node)

## Drifting green-gold fireflies (soft glow dots), scoped to the region group.
static func fireflies(world:Node3D,at:Vector3,extent:Vector3,amount:int)->void:
	var p:=GPUParticles3D.new()
	p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # fx never cast (wave 37)
	p.amount=maxi(amount,8)
	p.lifetime=9.0
	p.preprocess=9.0
	p.local_coords=false
	p.visibility_aabb=AABB(Vector3(-extent.x-2,-2.5,-extent.z-2),Vector3(extent.x*2+4,6.5,extent.z*2+4))
	# Fixed at region centre: range-cull 58m+spread like the mist cards
	# instead of simulating/drawing map-wide (QA 2026-12-21).
	p.visibility_range_end=58.0+ceilf(Vector2(extent.x,extent.z).length())
	p.visibility_range_end_margin=6.0
	var pm:=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=extent
	pm.gravity=Vector3(0.02,0.05,0)
	pm.initial_velocity_min=0.06
	pm.initial_velocity_max=0.32
	pm.spread=180.0
	pm.scale_min=0.55
	pm.scale_max=1.35
	p.process_material=pm
	var q:=QuadMesh.new()
	q.size=Vector2(0.085,0.085)
	var m:=StandardMaterial3D.new()
	m.albedo_texture=soft_texture()
	m.albedo_color=Color("e2f294")
	m.emission_enabled=true
	m.emission=Color("cdea7a")
	m.emission_energy_multiplier=2.4
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	q.material=m
	p.set_meta("swamp_fx","fireflies")
	p.draw_pass_1=q
	p.position=at
	world.add_child(p)

## Warm flickering glows for the region's lanterns (tracked with world.lamps).
static func glow(world:Node3D,points:Array,tint:Color=Color("ffc27a"),energy:float=1.5)->void:
	for pos in points:
		var l:OmniLight3D=world._light(pos,tint,energy,6.5,false)
		if l!=null and world.get("lamps")!=null:
			world.lamps.append(l)

## Whole-region swamp dressing, shared by the Reedgate and Fen region builders.
## kind: "reedgate" (Reedgate + Lilygate Row + Dewfall Garden) or "fen" (Lilyglass Fen,
## Lantern Quay, Sedgewater Gardens and the eastern annex).
## Creates the SwampLife node first so every ring prop registers for gentle sway.
static func _life(world:Node3D,kind:String,lite:bool)->Node3D:
	var life:Node3D=preload("res://scripts/swamp_life.gd").new()
	life.name="SwampLife"
	world.add_child(life)
	world.set_meta("swamp_life",life)
	var tex:=soft_texture()
	var spots:Array
	if kind=="reedgate":
		spots=[Vector2(-121,-88),Vector2(-79,-62),Vector2(-118,-60),Vector2(-80,-90),Vector2(-140,-63),Vector2(-65,-65)]
	else:
		spots=[Vector2(-126,-150),Vector2(-126,-128),Vector2(-100,-163),Vector2(-76,-161),Vector2(-45,-155),Vector2(-30,-144),Vector2(-46,-123)]
	if lite:
		spots=spots.slice(0,3)
	var rng:=RandomNumberGenerator.new()
	rng.seed=901+kind.length()
	for s in spots:
		var p:Vector2=s
		life.call("add_wisp",Vector3(p.x,0,p.y),rng.randf_range(2.8,5.2),rng.randf_range(.75,1.5),rng.randf_range(.12,.30),rng.randf_range(.20,.30),tex)
	return life

static func decorate(world:Node3D,kind:String,lite:bool)->void:
	_life(world,kind,lite)
	if kind=="reedgate":
		ring(world,islands("reedgate"),"reedgate",lite,55031)
		mist(world,REEDGATE_CENTRE,Vector2(21,17),7 if lite else 16)
		mist(world,ROW_BASE,Vector2(12,11),3 if lite else 8)
		mist(world,GARDEN_BASE,Vector2(11,10),3 if lite else 7)
		fireflies(world,REEDGATE_CENTRE+Vector3(0,1.4,0),Vector3(20,1.1,17),36 if lite else 90)
		fireflies(world,ROW_BASE+Vector3(0,1.4,0),Vector3(12,1.0,11),18 if lite else 44)
		fireflies(world,GARDEN_BASE+Vector3(0,1.4,0),Vector3(11,1.0,10),16 if lite else 40)
		glow(world,[ROW_BASE+Vector3(-10.4,1.8,2.9),ROW_BASE+Vector3(10.2,1.8,2.9),GARDEN_BASE+Vector3(-9.6,1.5,2.8),GARDEN_BASE+Vector3(9.6,1.5,2.8)],Color("ffc27a"),1.35)
	else:
		ring(world,islands("fen"),"fen",lite,80517)
		mist(world,FEN_CENTRE,Vector2(25,21),8 if lite else 16)
		mist(world,QUAY_BASE,Vector2(12,8),3 if lite else 8)
		mist(world,SEDGE_BASE,Vector2(10,9),3 if lite else 6)
		fireflies(world,FEN_CENTRE+Vector3(0,1.4,0),Vector3(24,1.1,21),40 if lite else 100)
		fireflies(world,QUAY_BASE+Vector3(0,1.4,0),Vector3(12,1.0,8),18 if lite else 44)
		fireflies(world,SEDGE_BASE+Vector3(0,1.4,0),Vector3(10,1.0,9),16 if lite else 38)
		fireflies(world,Vector3(-44,1.4,-142),Vector3(15,1.0,13),18 if lite else 40)
		glow(world,[QUAY_BASE+Vector3(-10.2,1.8,3.2),QUAY_BASE+Vector3(10.2,1.8,-3.2),QUAY_BASE+Vector3(7.4,1.6,3.6),SEDGE_BASE+Vector3(-6.0,2.0,0.0),SEDGE_BASE+Vector3(6.2,2.0,0.0)],Color("ffc27a"),1.35)
	preload("res://scripts/swamp_deep.gd").decorate(world,kind,lite)
