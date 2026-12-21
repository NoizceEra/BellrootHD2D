extends RefCounted
## Deep-marsh dressing for Willowmere: background forest wall, mud islets, floating lily
## rafts, dragonfly swarms and hanging vine/moss curtains for streamed interiors.
## Models live in art/willowmere_deep (original Blender GLBs); everything added here is
## decorative, has no colliders and never blocks a lane.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Swamp=preload("res://scripts/willowmere_swamp.gd")
const Marsh=preload("res://scripts/willowmere_marsh.gd")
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
	p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # fx never cast (wave 37)
	p.amount=maxi(amount,4)
	p.lifetime=4.5
	p.preprocess=4.5
	p.local_coords=false
	p.visibility_aabb=AABB(Vector3(-extent.x-2,-2.0,-extent.z-2),Vector3(extent.x*2+4,5.5,extent.z*2+4))
	# Fixed at region centre: range-cull 58m+spread like the mist cards
	# instead of simulating/drawing map-wide (QA 2026-12-21).
	p.visibility_range_end=58.0+ceilf(Vector2(extent.x,extent.z).length())
	p.visibility_range_end_margin=6.0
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
	landscape(world,kind,lite)

## A prop that stands on island ground (no collider, no sway registration). Meta "land_asset".
static func land_prop(world:Node3D,id:String,at:Vector3,scale_by:float=1.0,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"deep_"+id,at,scale_by,yaw,"willowmere_deep")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("land_asset",id)
	return n

## Island-ground dressing: rope garlands between Reedgate's lantern posts, carved stone
## lanterns (with warm glow), mossy benches, marsh flowers and boulders round the plazas.
## Positions are hand-picked clear of lanes, pads, doors, beds, gathers and waystations.
static func landscape(world:Node3D,kind:String,lite:bool)->void:
	if kind=="reedgate":
		for z in ([5,-11] if lite else [5,-2,-11,14]):
			land_prop(world,"garland",Swamp.REEDGATE_CENTRE+Vector3(0,2.32,z),1.0,0.0)
		var row:=[Vector3(-140,0,-75),[["stone_lantern",Vector3(-3.2,0,7.2),1.0,0.0],["stone_lantern",Vector3(3.2,0,7.2),1.0,0.0],["bench",Vector3(-4.9,0,8.6),1.0,.25],["flower",Vector3(-1.4,0,8.4),1.0,.4],["flower",Vector3(1.4,0,8.4),1.0,1.9],["flower",Vector3(-6.8,0,9.4),1.0,2.6],["flower",Vector3(6.8,0,9.2),1.0,.8],["boulder",Vector3(-11.2,0,9.0),1.0,.5],["boulder",Vector3(11.6,0,8.6),1.0,2.1]]]
		var garden:=[Vector3(-65,0,-76),[["stone_lantern",Vector3(-5.2,0,7.2),1.0,0.0],["stone_lantern",Vector3(5.2,0,7.2),1.0,0.0],["flower",Vector3(-2.6,0,7.9),1.0,.3],["flower",Vector3(2.6,0,7.9),1.0,1.4],["flower",Vector3(-8.6,0,6.2),1.0,2.2],["flower",Vector3(8.6,0,6.2),1.0,.9],["boulder",Vector3(-8.8,0,8.0),1.0,1.0],["boulder",Vector3(8.8,0,8.0),1.0,2.7]]]
		for zone in [row,garden]:
			var base:Vector3=zone[0]
			var rows:Array=zone[1]
			var st:=0
			for r in rows:
				if lite and st>=2:
					break
				st+=1
				if land_prop(world,r[0],base+(r[1] as Vector3),r[2],r[3])!=null and r[0]=="stone_lantern":
					Swamp.glow(world,[base+(r[1] as Vector3)+Vector3(0,1.02,0)],Color("ffe0a0"),1.25)
		# Reedgate island edges (clear of the four paths, the shrine and the two lily pools).
		for f in [Vector3(4.4,0,-17.0),Vector3(-4.4,0,-17.0),Vector3(18.2,0,3.4),Vector3(-18.2,0,3.4)]:
			land_prop(world,"flower",Swamp.REEDGATE_CENTRE+f,1.0,f.x)
		for bl in [Vector3(18.0,0,8.2),Vector3(-18.0,0,8.2)]:
			land_prop(world,"boulder",Swamp.REEDGATE_CENTRE+bl,1.0,bl.x)
	else:
		var places:Array=[[Vector3(-56.6,0,-133.6),"stone_lantern"],[Vector3(-66.6,0,-133.4),"stone_lantern"],[Vector3(-60.6,0,-135.6),"flower"],[Vector3(-65.4,0,-126.4),"boulder"],[Vector3(-62.6,0,-122.6),"boulder"],[Vector3(-58.4,0,-122.8),"flower"],[Marsh.MOON+Vector3(3.6,0,-4.8),"boulder"],[Marsh.MOON+Vector3(6.8,0,3.4),"boulder"],[Marsh.MOON+Vector3(5.6,0,-3.4),"flower"],[Marsh.MOON+Vector3(7.2,0,1.5),"flower"],[Marsh.MOON+Vector3(4.6,0,7.8),"flower"],[Marsh.MOON+Vector3(7.0,0,-1.6),"bench"],[Marsh.SHELL+Vector3(4.0,0,-5.4),"boulder"],[Marsh.SHELL+Vector3(4.4,0,9.1),"boulder"],[Marsh.SHELL+Vector3(2.8,0,3.6),"flower"],[Marsh.SHELL+Vector3(7.2,0,-4.6),"flower"],[Marsh.SHELL+Vector3(7.8,0,9.4),"flower"],[Marsh.SHELL+Vector3(4.2,0,-3.2),"bench"],[Marsh.TIDE+Vector3(-6.6,0,-2.4),"boulder"],[Marsh.TIDE+Vector3(5.0,0,3.6),"boulder"],[Marsh.TIDE+Vector3(-5.6,0,-5.8),"flower"],[Marsh.TIDE+Vector3(6.6,0,.8),"flower"],[Marsh.TIDE+Vector3(2.0,0,5.6),"flower"],[Marsh.TIDE+Vector3(5.2,0,-.4),"bench"]]
		if lite:
			places=places.slice(0,6)
		for pl in places:
			var at:Vector3=pl[0]
			if land_prop(world,pl[1],at,1.0,at.x*.7)!=null and pl[1]=="stone_lantern":
				Swamp.glow(world,[at+Vector3(0,1.02,0)],Color("ffe0a0"),1.25)

## Clutter for streamed interiors: woven rug, crate, barrel, jar shelf and two hanging herb
## bundles. Placed off the aisle (x within +-0.75 is the walkway) with no colliders.
static func interior_dressing(world:Node3D,c:Vector3)->void:
	land_prop(world,"rug",c+Vector3(0,.02,.9),1.0,0.0)
	land_prop(world,"crate",c+Vector3(-5.1,0,-3.4),1.0,.35)
	land_prop(world,"barrel",c+Vector3(-5.2,0,2.2),1.0,0.0)
	land_prop(world,"jars",c+Vector3(4.7,0,-3.8),1.0,0.0)
	land_prop(world,"herb_bundle",c+Vector3(-1.9,2.8,-4.05),.9,0.0)
	land_prop(world,"herb_bundle",c+Vector3(1.5,2.82,-4.05),.85,0.0)
