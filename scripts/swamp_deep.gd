extends RefCounted
## Deep-marsh dressing for Willowmere: background forest wall, mud islets, floating lily
## rafts, dragonfly swarms and hanging vine/moss curtains for streamed interiors.
## Models live in art/willowmere_deep (original Blender GLBs); everything added here is
## decorative, has no colliders and never blocks a lane.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Swamp=preload("res://scripts/willowmere_swamp.gd")
static func prop(world:Node3D,id:String,at:Vector3,scale_by:float=1.0,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"deep_"+id,at,scale_by,yaw,"willowmere_deep")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("deep_asset",id)
		if world.has_meta("swamp_life") and is_instance_valid(world.get_meta("swamp_life")):
			(world.get_meta("swamp_life") as Node).call("register",n,id)
	return n

## Tall forest wall standing 4.6-11 m out in the water behind the near marsh ring.
static func backdrop(world:Node3D,kind:String,lite:bool,seed_value:int)->int:
	if not world.has_meta("swamp_life"):
		return 0
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var step:=5.2 if lite else 2.5
	var placed:=0
	for rect in Swamp.islands(kind):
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
				at+=step+rng.randf_range(-.5,.8)
				var p2:=from+dir*at+out*rng.randf_range(5.6,11.5)
				var p:=Vector3(p2.x,Swamp.WATER_Y,p2.y)
				if not Swamp._in_water(p,kind) or Swamp._blocked(p):
					continue
				var roll:=rng.randf()
				var n:Node3D=null
				if roll<0.40:
					n=prop(world,"giant",p,rng.randf_range(.85,1.2),rng.randf_range(0,TAU))
				elif roll<0.58:
					n=Swamp.flora(world,"cypress",p,rng.randf_range(1.1,1.5),rng.randf_range(0,TAU))
				elif roll<0.76:
					n=Swamp.flora(world,"mangrove",p,rng.randf_range(1.1,1.45),rng.randf_range(0,TAU))
				elif roll<0.90:
					n=prop(world,"snag",p,rng.randf_range(1.0,1.45),rng.randf_range(0,TAU))
				else:
					n=Swamp.flora(world,"knees",p+Vector3(0,.35,0),rng.randf_range(1.0,1.3),rng.randf_range(0,TAU))
				if n!=null:
					placed+=1
	return placed

## True when a water-level point is open water (not on any rail, bridge or district).
static func _open(kind:String,p:Vector3)->bool:
	return not Swamp._blocked(Vector3(p.x,0,p.z)) and Swamp._in_water(Vector3(p.x,0,p.z),kind)

## A low mud islet with ferns, a scrub bush, a stump and marsh critters on top.
static func hummock(world:Node3D,kind:String,p:Vector3,radius:float,rng:RandomNumberGenerator,lite:bool)->void:
	if not world.has_method("_cyl") or not world.has_method("_mat"):
		return
	var mat:Material=world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("4b5940"),"",rng.randi_range(1,99)))
	var top_y:=-0.44
	world._cyl(Vector3(p.x,-0.75,p.z),radius,radius*1.08,0.62,mat,12)
	var spots:=[Vector3(-radius*.34,0,radius*.22),Vector3(radius*.3,0,-radius*.28),Vector3(radius*.12,0,radius*.4)]
	var kinds:=["fern","bush","fern","stump","bush"]
	for i in (1 if lite else 3):
		var off:Vector3=spots[i]
		var k:String=kinds[rng.randi_range(0,kinds.size()-1)]
		if _open(kind,Vector3(p.x+off.x,0,p.z+off.z)):
			prop(world,k,Vector3(p.x+off.x,top_y,p.z+off.z),rng.randf_range(.9,1.3),rng.randf_range(0,TAU))
	for i in (2 if lite else 4):
		var a:=rng.randf_range(0,TAU)
		var rp:=Vector3(p.x+cos(a)*radius*.82,top_y-.1,p.z+sin(a)*radius*.82)
		if _open(kind,rp):
			Swamp.flora(world,"reeds",rp,rng.randf_range(0,TAU),rng.randf_range(.8,1.15))
	if rng.randf()<.7:
		var fp:=Vector3(p.x+radius*.42,top_y,p.z+radius*.46)
		if _open(kind,fp):
			prop(world,"frog",fp,rng.randf_range(1.0,1.4),rng.randf_range(0,TAU))

## Hand-placed mud islets out in the water (world x,z + radius). Bigger ones get a tortoise.
static func islets(world:Node3D,kind:String,lite:bool,seed_value:int)->int:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var spots:Array
	if kind=="reedgate":
		spots=[[Vector3(-131,0,-92),2.4],[Vector3(-74,0,-91),2.3],[Vector3(-101,0,-99),2.9],[Vector3(-90,0,-49.5),2.5],[Vector3(-118,0,-98.5),2.2],[Vector3(-66,0,-52),2.3]]
	else:
		spots=[[Vector3(-128,0,-138),2.5],[Vector3(-100,0,-167),2.8],[Vector3(-85.5,0,-112.5),2.2],[Vector3(-17.5,0,-128),2.5],[Vector3(-19.5,0,-158),2.7],[Vector3(-63,0,-164),2.6],[Vector3(-128,0,-120),2.2]]
	var made:=0
	for s in (spots.slice(0,3) if lite else spots):
		var p:Vector3=s[0]
		if not _open(kind,p):
			continue
		hummock(world,kind,p,float(s[1]),rng,lite)
		if float(s[1])>=2.5 and rng.randf()<.75:
			var tp:=Vector3(p.x-float(s[1])*.3,-0.44,p.z-float(s[1])*.1)
			if _open(kind,tp):
				prop(world,"tortoise",tp,rng.randf_range(1.0,1.25),rng.randf_range(0,TAU))
		made+=1
	return made

## Floating lily rafts sprinkled across the water, some carrying a frog.
static func lily_rafts(world:Node3D,kind:String,lite:bool,seed_value:int)->int:
	if not world.has_meta("swamp_life"):
		return 0
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var step:=8.5 if lite else 4.4
	var placed:=0
	for rect in Swamp.islands(kind):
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
				at+=step+rng.randf_range(-1.0,1.4)
				var p2:=from+dir*at+out*rng.randf_range(3.0,6.5)
				var p:=Vector3(p2.x,Swamp.WATER_Y-.01,p2.y)
				if not Swamp._in_water(p,kind) or Swamp._blocked(p):
					continue
				if not _open(kind,p):
					continue
				var n:=prop(world,"lilybed",p,rng.randf_range(1.0,1.5),rng.randf_range(0,TAU))
				if n!=null:
					placed+=1
					if rng.randf()<.3:
						var fp:=p+Vector3(rng.randf_range(-.3,.3),.03,rng.randf_range(-.3,.3))
						if _open(kind,fp):
							prop(world,"frog",fp,rng.randf_range(.9,1.2),rng.randf_range(0,TAU))
	return placed

## Swift pale-blue dragonflies skimming low over the pools and lanes.
static func dragonflies(world:Node3D,at:Vector3,extent:Vector3,amount:int)->void:
	var p:=GPUParticles3D.new()
	p.amount=maxi(amount,4)
	p.lifetime=4.5
	p.preprocess=4.5
	p.local_coords=false
	p.visibility_aabb=AABB(Vector3(-extent.x-2,-2.0,-extent.z-2),Vector3(extent.x*2+4,5.5,extent.z*2+4))
	p.set_meta("swamp_fx","dragonflies")
	var pm:=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=extent
	pm.gravity=Vector3(0,0.06,0)
	pm.initial_velocity_min=0.45
	pm.initial_velocity_max=1.15
	pm.spread=180.0
	pm.scale_min=0.8
	pm.scale_max=1.4
	p.process_material=pm
	var q:=QuadMesh.new()
	q.size=Vector2(0.16,0.055)
	var m:=StandardMaterial3D.new()
	m.albedo_texture=Swamp.soft_texture()
	m.albedo_color=Color("bff4ee")
	m.emission_enabled=true
	m.emission=Color("9fe6f0")
	m.emission_energy_multiplier=2.0
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	q.material=m
	p.draw_pass_1=q
	p.position=at
	world.add_child(p)

## Hanging vine and moss curtains for streamed interiors (ceiling height 2.75-2.85).
static func ceiling_vines(world:Node3D,c:Vector3)->void:
	for row in [[Vector3(-4.5,2.78,-3.9),.62,"vine_curtain",0.0],[Vector3(4.4,2.8,-4.0),.6,"vine_curtain",0.0],[Vector3(-4.95,2.82,-1.4),.62,"moss_curtain",PI/2],[Vector3(4.95,2.82,-1.4),.58,"moss_curtain",PI/2]]:
		prop(world,row[2],c+(row[0] as Vector3),row[1],row[3])

## Whole-region deep pass (called from Swamp.decorate after the near ring).
static func decorate(world:Node3D,kind:String,lite:bool)->void:
	backdrop(world,kind,lite,4417 if kind=="reedgate" else 9133)
	islets(world,kind,lite,2201 if kind=="reedgate" else 6689)
	lily_rafts(world,kind,lite,7731 if kind=="reedgate" else 1543)
	if kind=="reedgate":
		dragonflies(world,Swamp.REEDGATE_CENTRE+Vector3(0,.9,0),Vector3(19,.4,15),12 if lite else 30)
		dragonflies(world,Swamp.ROW_BASE+Vector3(0,.9,0),Vector3(11,.4,10),6 if lite else 14)
		dragonflies(world,Swamp.GARDEN_BASE+Vector3(0,.9,0),Vector3(10,.4,9),6 if lite else 14)
	else:
		dragonflies(world,Swamp.FEN_CENTRE+Vector3(0,.9,0),Vector3(23,.4,20),14 if lite else 34)
		dragonflies(world,Swamp.QUAY_BASE+Vector3(0,.9,0),Vector3(12,.4,8),6 if lite else 16)
		dragonflies(world,Swamp.SEDGE_BASE+Vector3(0,.9,0),Vector3(10,.4,9),6 if lite else 14)
		dragonflies(world,Vector3(-44,.9,-142),Vector3(15,.4,13),8 if lite else 18)
