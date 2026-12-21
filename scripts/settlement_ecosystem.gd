extends RefCounted
## Cosmetic local ecosystem. Fixed service NPCs and authoritative routes are untouched.
const Willow:=preload("res://scripts/willowmere.gd")
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Lite:=preload("res://scripts/lite.gd")
const FERN:=preload("res://art/models/fern.glb")
const FLOWER:=preload("res://art/models/flowers_pink.glb")
const BLUE:=preload("res://art/models/flowers_blue.glb")
const LANTERN:=preload("res://art/models/spirit_lantern.glb")
const BOARD:=preload("res://art/models/noticeboard.glb")
const profiles:={
 "lebellia":{"center":Vector3(420,0,0),"routes":[
 ["merchant",-4.5,9.2,-7,12.4],["brewer",4.5,9.7,7,12.6],["farmer",-12.8,5,-12.5,9],["gatherer",12.8,5,12.5,9],
 ["turtle_bracken",-8,-14,-8,-18],["owl_archivist",8,-14,8,-18],["merchant",-40,2,-40.8,5],["brewer",-36,-2,-35.2,-5],
 ["tinker",38,3,38,6],["farmer",38,-3,38,-6],["turtle_talla",-38,33,-38,30],["gatherer",38,33,38,30],
 ["merchant",-65,-4,-65,-8],["tinker",65,-4,65,-8],["gatherer",-8,-55,-12,-55],["farmer",8,58,12,58]]},
 "chimecross":{"center":Vector3.ZERO,"routes":[["farmer",-3,6,-3,8],["brewer",2,4,3,4],["merchant",-9,3,-9,5],["gatherer",-12,11,-10,11]]},
 "cloudgrove":{"center":Vector3(30,0,-170),"routes":[["owl_archivist",3,12,3,16],["owl_archivist",-5,-3,-5,0],["gatherer",8,-3,8,0],["owl_archivist",23,-1,23,2],["farmer",-31,1,-28,1],["gatherer",95,2,98,2]]},
 "willowmere":{"center":Vector3(-100,0,-75),"routes":[["turtle_talla",-5,6,-5,9],["turtle_bracken",5,6,5,9],["turtle_bracken",-13,0,-13,2],["farmer",12,0,12,2]]}
}
static func build(w:Node,id:String)->void:
	if not profiles.has(id):return
	var profile:Dictionary=profiles[id]
	var center:Vector3=profile.center
	var i:=0
	for route in profile.routes:
		var a:Vector3=center+Vector3(route[1],0,route[2])
		var b:Vector3=center+Vector3(route[3],0,route[4])
		var key:="%s_ecosystem_%02d"%[id,i]
		var points:Array[Vector3]=[a,b]
		Willow._resident(w,str(route[0]),a,"",key,points)
		var resident:Node=w.get_node_or_null(key)
		if resident!=null:
			resident.configure_ecosystem(i,str(route[0]) if id=="lebellia" else "")
			if is_instance_valid(resident.sign):resident.sign.hide()
		i+=1
	# A second, bounded group of local citizens. Stable original circuits remain intact.
	var Activity:=preload("res://scripts/settlement_activity_data.gd")
	var layout:Dictionary={}
	if id in ["lebellia","willowmere"]:
		var path:String="res://content/regions/lebellia.json" if id=="lebellia" else "res://content/regions/willowmere_reedgate.json"
		var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:layout=parsed
	for row in Activity.records(id,Lite.on()):
		if not Activity.clear(id,row,layout):continue
		var key:="%s_activity_%02d"%[id,i]
		var points:Array[Vector3]=Activity.points(row)
		for k in points.size():points[k]+=center
		Willow._resident(w,str(row[0]),points[0],"",key,points)
		var resident:Node=w.get_node_or_null(key)
		if resident!=null:
			resident.configure_ecosystem(200+i,str(row[1]))
			if is_instance_valid(resident.sign):resident.sign.hide()
		i+=1
	# Local fauna belongs to this streamed region and is not a gameplay actor.
	if id in ["lebellia","willowmere","cloudgrove"]:
		var viewer:Node3D=null
		var options:Node=null
		if is_instance_valid(w.game):
			viewer=w.game.player
			options=w.game.hud
		preload("res://scripts/settlement_fauna.gd").attach(w as Node3D,id,Lite.on(),viewer,options)
		if id=="lebellia":preload("res://scripts/lebellia_small_life.gd").city(w as Node3D,center,Lite.on(),viewer,options)
		if id=="cloudgrove":preload("res://scripts/cloudgrove_life_wave2.gd").attach(w as Node3D,center,Lite.on(),viewer,options)
	# Quiet corners remain local to the settlement stream; no new interaction.
	var quiet_viewer:Node3D=null
	var quiet_hud:Node=null
	if is_instance_valid(w.game):
		quiet_viewer=w.game.player
		quiet_hud=w.game.hud
	preload("res://scripts/settlement_quiet_corner.gd").attach(w as Node3D,id,Lite.on(),quiet_viewer,quiet_hud)
	# Local environmental details, no service or collision changes.
	var spots:Array=[]
	match id:
		"chimecross":spots=[[-3,8],[-9,6],[-12,12],[3,6]]
		"cloudgrove":spots=[[-4,17],[4,17],[-11,-10],[11,-10],[24,2],[-31,2]]
		"willowmere":spots=[[-6,10],[6,10],[-13,3],[13,3]]
	for j in spots.size():
		var pos:Vector3=center+Vector3(spots[j][0],0,spots[j][1])
		w._prop(BLUE if id=="cloudgrove" else FLOWER,pos,.6)
		w._prop(FERN,pos+Vector3(.55,0,.45),.55)
	# A single lightweight drifting mote group is owned by each settlement scene.
	var particles:=GPUParticles3D.new()
	particles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # motes never cast (wave 37)
	particles.name=id+"_ecosystem_motes"
	particles.position=center+Vector3(0,1.7,0)
	particles.amount=Lite.particles(48 if id=="lebellia" else 24,12)
	particles.lifetime=6.0
	particles.local_coords=true
	particles.visibility_aabb=AABB(Vector3(-22,-2,-22),Vector3(44,8,44))
	# Fixed at settlement centre: range-cull 58m+spread like props/mist
	# instead of simulating/drawing from across the map (QA 2026-12-21).
	particles.visibility_range_end=58.0+ceilf(Vector2(16,16).length() if id=="lebellia" else Vector2(7,7).length())
	particles.visibility_range_end_margin=6.0
	var pm:=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=Vector3(16,1.1,16) if id=="lebellia" else Vector3(7,1,7)
	pm.direction=Vector3(.8,.18,.25) if id=="cloudgrove" else Vector3(.2,.35,.15)
	pm.spread=35
	pm.initial_velocity_min=.12
	pm.initial_velocity_max=.36
	pm.gravity=Vector3.ZERO
	pm.scale_min=.55
	pm.scale_max=1.0
	particles.process_material=pm
	var dot:=SphereMesh.new()
	dot.radius=.035
	dot.height=.07
	dot.radial_segments=4
	dot.rings=2
	var mat:Material=w._glow(Color("a9d8e7") if id=="cloudgrove" else Color("e8d59b"),.6)
	dot.material=mat
	particles.draw_pass_1=dot
	w.add_child(particles)

	load("res://scripts/town_daily_life.gd").attach(w as Node3D,id,Lite.on(),quiet_viewer,quiet_hud)
	load("res://scripts/town_commons.gd").attach(w as Node3D,id,Lite.on(),quiet_viewer,quiet_hud)
	load("res://scripts/town_domestic_courts.gd").attach(w as Node3D,id,Lite.on(),quiet_viewer,quiet_hud)
	load("res://scripts/regional_festivals.gd").attach(w as Node3D,id,Lite.on(),quiet_viewer,quiet_hud)
