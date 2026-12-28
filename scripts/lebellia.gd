extends RefCounted
## Lebellia: streamed capital, shared presence is negotiated separately.
const NAME:="Lebellia"
const CENTER:=Vector3(420,0,0)
const SIZE:=Vector2(144,132)
const GATE:=Vector3(3,0,7)
const ARRIVAL:=Vector3(420,0,45)
const RETURN:=Vector3(3,0,8.5)
const DATA_PATH:="res://content/regions/lebellia.json"
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Willow:=preload("res://scripts/willowmere.gd")
const Story:=preload("res://scripts/lebellia_story.gd")
const Festival:=preload("res://scripts/capital_festival.gd")
const Dressing:=preload("res://scripts/lebellia_dressing.gd")
const StaticBatch:=preload("res://scripts/static_batch.gd")
const WILLOW_GATE:=Vector3(-97,0,-60)
static var cached:Dictionary={}
static func layout()->Dictionary:
	if cached.is_empty():
		var f:=FileAccess.open(DATA_PATH,FileAccess.READ)
		if f!=null:
			var d:Variant=JSON.parse_string(f.get_as_text())
			if d is Dictionary and d.get("id","")=="lebellia" and d.get("schema",0)==1:cached=d
	return cached
static func holds(p:Vector3)->bool:
	return absf(p.x-CENTER.x)<=SIZE.x/2 and absf(p.z-CENTER.z)<=SIZE.y/2
static func at(x:float,z:float,y:float=0.0)->Vector3:
	return CENTER+Vector3(x,y,z)
static func nearby(p:Vector3)->String:
	if not holds(p):
		if p.distance_to(GATE)<2.2 or p.distance_to(WILLOW_GATE)<1.4:return "entry"
		return ""
	for n in layout().get("npcs",[]):
		if p.distance_to(at(float(n.x),float(n.z)))<2.5:return str(n.id)
	return ""
static func npc(id:String)->Dictionary:
	for n in layout().get("npcs",[]):
		if n.id==id:return n
	return {}
static func prompt(game:Node)->String:
	var festival_prompt:=Festival.prompt(game)
	if festival_prompt!="":return festival_prompt
	var id:=nearby(game.player.global_position)
	if id=="entry":return "[E]  Lebellia wayfarer gate"
	if id!="":return "[E]  "+str(npc(id).get("name","City steward"))+" — "+str(npc(id).get("role",""))
	return load("res://scripts/lebellia_ward_life.gd").prompt(game)
static func available(game:Node)->bool:
	return game.player.alive and not game.in_combat() and not game.dungeon.inside()
static func travel_mark(stage:String)->void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.("+JSON.stringify("travel:lebellia:"+stage)+")")
static func move(game:Node,destination:Vector3,fee:int=0)->bool:
	if not available(game) or game.flags.coins<fee:return false
	if game.world.region_stream.capital_transition:return false
	var stream=game.world.region_stream
	var region:String=stream.destination(destination)
	if region in ["lebellia","cloudgrove","willowmere"] and not game.require_later_pack():
		return false
	var staged:bool=OS.has_feature("web") or (region=="lebellia" and "--qa-staged-capital" in OS.get_cmdline_user_args()) or (region=="cloudgrove" and "--qa-staged-cloud" in OS.get_cmdline_user_args())
	if staged and region in ["lebellia","cloudgrove"] and region!=stream.destination(game.player.global_position) and not stream.live.has(region):
		if not game.save_game():return game._deny("Could not preserve the travel checkpoint")
		_staged_move(game,destination,fee,region)
		return true
	var previous:Vector3=game.player.global_position
	var coins:int=game.flags.coins
	game.flags.coins-=fee
	# End the previous map session before a disconnected region transition.
	var presence:Node=game.shared_presence
	if is_instance_valid(presence) and (presence.connected or presence.connecting):
		presence.socket.close(1000,"Lebellia travel")
		presence._clear()
		presence.reconnect_attempts=0
		presence._retry_later()
	var entering:=holds(destination) and not holds(previous)
	if entering:travel_mark("begin")
	game.dungeon._move(destination)
	if entering:travel_mark("loaded")
	if not game.save_game():
		if entering:travel_mark("failed")
		game.flags.coins=coins
		game.dungeon._move(previous)
		game._deny("Could not save travel checkpoint")
		return false
	if entering:travel_mark("saved")
	game.hud.banner(NAME if holds(destination) else game.zone_at(destination),"City of a Thousand Chimes" if holds(destination) else "Wayfarer passage")
	return true
static func _staged_move(game:Node,destination:Vector3,fee:int,region:String="lebellia")->void:
	var stream=game.world.region_stream
	var tree:SceneTree=game.get_tree()
	var was_paused:=tree.paused
	var source:Vector3=game.player.global_position
	stream.capital_transition=true
	tree.paused=true
	stream.travel_mark(region,"begin")
	await tree.process_frame
	stream.release_for_staged_travel(region)
	# Let queued scene and texture references retire before the first heavy stage.
	await tree.process_frame
	await tree.process_frame
	var ready:bool=false
	if region=="cloudgrove":
		ready=await stream.prepare_cloud()
	else:
		ready=await stream.prepare_capital()
	stream.capital_transition=false
	var ok:=false
	if ready and is_instance_valid(game) and game.player.alive and game.player.global_position==source:
		stream.travel_mark(region,"loaded")
		ok=move(game,destination,fee)
	if not ok:
		stream.cancel_prepared(region)
		if is_instance_valid(game):stream.update(game.player.global_position)
	stream.travel_mark(region,"saved" if ok else "failed")
	tree.paused=was_paused
static func route_names(game:Node)->Array:
	var names:Array=["Chimecross"]
	for id in game.WAYSTONES:
		if id!="Chimecross" and id in game.waystones:names.append(id)
	if game.player.level>=Cloud.LEVEL:names.append("Cloudgrove")
	if Willow.open(game.flags,game.player.level):names.append("Willowmere")
	return names
static func ferry_to_city(game:Node)->bool:
	if game.town.nearby() not in ["hopper","gale"]:return false
	var chain:GDScript=load("res://scripts/story_chain.gd")
	if not chain.lebellia_open(game.flags):return game._deny(chain.lebellia_lock(game.flags))
	return move(game,ARRIVAL)
static func travel(game:Node,id:String)->bool:
	if nearby(game.player.global_position)!="gate" or not id in route_names(game):return false
	if id=="Chimecross":return move(game,RETURN)
	if id=="Cloudgrove":return move(game,Cloud.landing(),Cloud.FEE)
	if id=="Willowmere":return move(game,Willow.landing())
	return move(game,game.WAYSTONES[id]+Vector3(0,0,1.2),game.ferry_fee(id))
static func interact(game:Node)->bool:
	if Festival.interact(game):return true
	var id:=nearby(game.player.global_position)
	if id=="":return load("res://scripts/lebellia_ward_life.gd").interact(game)
	if not available(game):
		game._deny("Cannot use city services in combat")
		return true
	if id=="entry":
		var chain:GDScript=load("res://scripts/story_chain.gd")
		if not chain.lebellia_open(game.flags):
			game.hud.show_dialog("The Wayfarer Gate",chain.lebellia_lock(game.flags))
			return true
		move(game,ARRIVAL)
		return true
	if id in Story.VOICES:Story.record(game,id)
	if id=="lodge":
		game.hud.windows.open("companions")
	else:
		game.hud.windows.open("lebellia")
		if id in ["guide","garden","gate"] and is_instance_valid(game.shared_presence) and game.shared_presence.connected and game.shared_presence.joined_map=="lebellia":game.shared_presence._send({"type":"lebellia_get"})
	return true
static func _material(c:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=.9
	return m
static func decorate_season(world:Node,season:String)->void:
	var region:Dictionary=world.region_stream.live.get("lebellia",{})
	var parent:Node=region.get("root")
	if not is_instance_valid(parent):return
	var display:Node3D=parent.get_node_or_null("LebelliaFestival") as Node3D
	if not is_instance_valid(display):return
	for child in display.get_children():
		child.visible=child.name==season

## Festival seasons (22 prims each) and the parked caravan (29
## prims) were raw multi-node GLB instances: range-0, shadow-on,
## and excluded from the streamed join (JOIN_EXCLUDE), so the
## visible season + caravan cost ~51 main-pass draws plus shadow
## draws whenever Lebellia streamed. Join each into one surface
## per material like region_vistas _scenic_model, cull at the
## streamed-scenery radius, skip the shadow pass (2 m props).
## The named holder keeps decorate_season's visibility toggle and
## the smoke contract; scenes the join refuses keep authored
## nodes but still get the cull + shadow-off.
static func _joined_model(path:String,node_name:String)->Node3D:
	var scene:PackedScene=load(path)
	if scene==null:return null
	var holder:=Node3D.new()
	holder.name=node_name
	var merged:=StaticBatch.merged_prop_mesh(scene)
	if merged!=null:
		var mi:=MeshInstance3D.new()
		mi.mesh=merged
		mi.visibility_range_end=58.0
		mi.visibility_range_end_margin=6.0
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi)
		return holder
	var model:Node3D=scene.instantiate()
	for node in model.find_children("*","GeometryInstance3D",true,false):
		var gi:=node as GeometryInstance3D
		gi.visibility_range_end=58.0
		gi.visibility_range_end_margin=6.0
		gi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(model)
	return holder

static func _festival_models(world:Node)->void:
	var display:=Node3D.new()
	display.name="LebelliaFestival"
	display.position=at(-38,29)
	world.add_child(display)
	var seasons:=["Seedwake","Highbough","Harvestsong","Stillwater"]
	var season:String=seasons[posmod(int(floor((Time.get_unix_time_from_system()-345600.0)/604800.0)),4)]
	for name in seasons:
		var node:=_joined_model("res://art/living_world/models/season_"+name.to_lower()+".glb",name)
		if node==null:continue
		node.visible=name==season
		display.add_child(node)
	var caravan:=_joined_model("res://art/living_world/models/windwright_caravan.glb","LebelliaParkedCaravan")
	if caravan!=null:
		caravan.position=at(-12,31)
		world.add_child(caravan)

static func build_steps(world:Node)->Array[Callable]:
	var data:=layout()
	var pixel:=preload("res://scripts/pixel.gd")
	var stone:Material=world._mat(pixel.noise_tex(Color("b7a88a"),"cobble",413),.34,.85)
	var grass:Material=world._mat(pixel.noise_tex(Color("65885b"),"",414),.35,.95)
	var white:Material=world._mat(pixel.noise_tex(Color("e6d1ae"),"",415),.7,.85)
	var plaza:Material=world._mat(pixel.noise_tex(Color("c9b58d"),"cobble",418),.43,.90)
	var moss:=_material(Color("6b8b59"))
	var gold:=_material(Color("d9b76d"))
	var teal:Material=world._mat(pixel.noise_tex(Color("497d78"),"cobble",419),.52,.86)
	var wall:=_material(Color("88785b"))
	var steps:Array[Callable]=[]
	steps.append(func():
		world._box(CENTER+Vector3(0,-2.0,0),Vector3(SIZE.x+2,3,SIZE.y+2),wall)
		world._box(CENTER+Vector3(0,-.5,0),Vector3(SIZE.x,1,SIZE.y),grass)
		# Connected avenues, broad central square and uninterrupted north/south walk.
		for x in [-19.0,19.0]:
			world._box(at(x,0,.018),Vector3(5,.036,SIZE.y-4),stone)
		for z in [-18.0,18.0]:
			world._box(at(0,z,.018),Vector3(SIZE.x-4,.036,5),stone)
		world._box(at(0,0,.026),Vector3(34,.052,34),stone)
		# Low, flat mosaic bands under the civic bell. No extra collision.
		world._cyl(at(0,0,.055),14.2,14.2,.04,wall,48)
		world._cyl(at(0,0,.080),13.7,13.7,.04,plaza,48)
		world._cyl(at(0,0,.105),8.6,8.6,.04,teal,48)
		world._cyl(at(0,0,.130),7.9,7.9,.04,plaza,48)
		preload("res://scripts/lebellia_environment.gd").prop(world,"plaza_mosaic",at(0,0,.14),1.0,0.0,"royal_detail")
		for d in data.get("districts",[]):
			world._box(at(float(d.x),float(d.z),.014),Vector3(float(d.get("width",35)),.028,float(d.get("depth",29))),grass)
			world._box(at(float(d.x),float(d.z),.019),Vector3(minf(float(d.get("width",35)),10),.038,minf(float(d.get("depth",29)),10)),stone)
			Cloud._landmark_label(world,at(float(d.x),float(d.z)+(2.0 if str(d.id)=="crown" else -3.0),2.6),str(d.name))
	)
	var roofs:Dictionary={}
	for b in data.get("buildings",[]):
		steps.append(func():
			var x:=float(b.x)
			var z:=float(b.z)
			var w:=float(b.w)
			var depth:=float(b.d)
			var h:=float(b.h)
			var tint:=str(b.roof)
			if not roofs.has(tint):roofs[tint]=world._mat(pixel.noise_tex(Color(tint),"roof",500+roofs.size()),.8,.85)
			world._box(at(x,z,h/2),Vector3(w,h,depth),white,true)
			var landmarks=preload("res://scripts/lebellia_landmarks.gd")
			if landmarks.landmark(b):landmarks.roof(world,b,roofs[tint],wall,gold)
			else:
				var roof:=PrismMesh.new()
				var rise:float=2.8 if str(b.district) in ["crown","archive","guild"] else 2.0
				roof.size=Vector3(depth+.8,rise,w+.6)
				var ridge:MeshInstance3D=world._mesh(roof,at(x,z,h+rise/2),roofs[tint])
				ridge.rotation.y=PI/2
			Dressing.facades(world,b,roofs[tint],wall,gold)
			preload("res://scripts/lebellia_environment.gd").prop(world,"wardcrest_"+str(b.district),at(x,z+depth/2+.30,h*.87),.92,0.0,"royal_detail")
			world._box(at(x,z+depth/2+.025,1.0),Vector3(1.2,2,.08),world.mats.wood)
		)
	steps.append(func():
		# The Heartroot replaces the giant bell; civic bells remain around the plaza.
		Dressing.heart(world,wall,gold)
		Cloud._landmark_label(world,at(0,6.8,2.6),"Heartroot Plaza")
	)
	steps.append(func():
		Dressing.streets(world,wall)
		preload("res://scripts/lebellia_charter_props.gd").build(world)
		preload("res://scripts/lebellia_post_props.gd").build(world)
		preload("res://scripts/lebellia_archive_props.gd").build(world)
		preload("res://scripts/lebellia_northwatch_props.gd").build(world)
	)
	steps.append(func():
		preload("res://scripts/lebellia_district_identity.gd").build(world,preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		preload("res://scripts/lebellia_landmarks.gd").greenery(world,data,preload("res://scripts/lite.gd").on())
		preload("res://scripts/regional_civic_dressing.gd").decorate(world as Node3D,"lebellia",preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		for x in [-71.8,71.8]:
			world._box(at(x,0,1.0),Vector3(.4,2,SIZE.y),wall,true)
		world._box(at(0,-65.8,1.0),Vector3(SIZE.x,2,.4),wall,true)
		# The south wall sits between the camera and the hero: same collider, lower stonework.
		world._collider(at(0,65.8,1.0),Vector3(SIZE.x,2,.4))
		world._box(at(0,65.8,.55),Vector3(SIZE.x,1.1,.4),wall)
		# The ring road links new outer precincts without enclosing the old city.
		for x in [-57.0,57.0]:world._box(at(x,0,.024),Vector3(4,.048,126),stone)
		for z in [-52.0,52.0]:world._box(at(0,z,.024),Vector3(140,.048,4),stone)
		# Bastion perimeter towers sit over the existing wall, never in a street.
		for x in [-71.1,71.1]:
			for z in [-64.8,64.8]:
				world._cyl(at(x,z,2.5),.8,1.2,5.0,wall,8)
				world._cyl(at(x,z,5.9),.08,1.45,1.8,teal,8)
		for x in [-56.0,56.0]:
			for z in [-48.0,-32.0,-16.0,0.0,16.0,32.0,48.0]:
				world._cyl(at(x,z,1.15),.17,.26,2.3,world.mats.wood,6)
				world._cyl(at(x,z,2.6),.85,1.3,1.9,world.mats.leaf,8)
		for x in [-8.0,8.0]:
			for z in [-14.0,14.0,30.0]:
				world._cyl(at(x,z,1.2),.12,.22,2.4,world.mats.wood,8)
				world._cyl(at(x,z,2.5),.38,.38,.5,world.mats.window,8)
	)
	steps.append(func():
		# Crown towers, merchant awnings and the seasonal garden distinguish wards.
		for x in [-15.0,15.0]:
			world._cyl(at(x,-44,8.4),2.5,2.5,3.8,wall,10)
			world._cyl(at(x,-44,11.7),0.12,3.0,3.8,world.mats.roof_blue,10)
			world._cyl(at(x,-44,13.8),.12,.16,.7,gold,8)
		for x in [-48.0,-28.0]:
			for z in [-3.0,3.0]:
				preload("res://scripts/lebellia_environment.gd").prop(world,"market_stall",at(x,z),1.0,0.0 if z<0 else PI)

		for z in [-6.0,6.0]:
			world._cyl(at(44,z,.25),1.2,1.4,.5,wall,10)
			world._cyl(at(44,z,.85),.7,1.1,.7,world.mats.brick,10)
	)
	steps.append(func():
		_festival_models(world)
		Festival.build(world)
	)
	steps.append(func():
		# Four planted pockets frame the central square; small details keep streets legible.
		for x in [-13.0,13.0]:
			for z in [-13.0,13.0]:
				world._box(at(x,z,.155),Vector3(3.1,.07,2.2),moss)
				for dx in [-.9,0.0,.9]:
					world._cyl(at(x+dx,z,.38),.28,.36,.42,world.mats.leaf,7)
					world._cyl(at(x+dx,z,.66),.12,.23,.16,gold,7)
		# Replace four low plaza ornaments with sculpted civic fountains.
		for x in [-11.0,11.0]:
			for z in [-11.0,11.0]:
				preload("res://scripts/lebellia_environment.gd").prop(world,"plaza_fountain",at(x,z,.15),.90)

		for x in [-13.0,13.0]:
			world._box(at(x,58,.18),Vector3(8,.36,5),stone)
			for off in [-3.0,3.0]:
				world._cyl(at(x+off,58,1.6),.15,.2,3.2,world.mats.wood,6)
			world._box(at(x,58,3.3),Vector3(8.2,.16,5.2),teal)
		for x in [-63.0,63.0]:
			for z in [-9.0,9.0]:
				world._cyl(at(x,z,1.55),.08,.15,3.1,world.mats.wood,6)
				world._box(at(x,z,2.65),Vector3(.08,1.1,1.5),teal if x<0 else gold)
	)
	steps.append(func():
		load("res://scripts/settlement_ecosystem.gd").build(world,"lebellia")
	)
	steps.append(func():
		load("res://scripts/lebellia_civic_life.gd").build(world,data)
	)
	steps.append(func():
		load("res://scripts/lebellia_population.gd").build(world,data)
	)
	steps.append(func():
		var viewer:Node3D=null
		var options:Node=null
		if is_instance_valid(world.game):
			viewer=world.game.player
			options=world.game.hud
		load("res://scripts/lebellia_ward_life.gd").attach(world as Node3D,preload("res://scripts/lite.gd").on(),viewer,options)
	)
	steps.append(func():
		# Small ambient pedestrian circuits: existing frog sprites only, no service/reward authority.
		for r in [["merchant","Trader",Vector3(-53,0,7),Vector3(-53,0,12)],["farmer","Gardener",Vector3(-25,0,30),Vector3(-25,0,35)],["gatherer","Scout",Vector3(9,0,-55),Vector3(14,0,-55)],["brewer","Traveler",Vector3(7,0,54),Vector3(12,0,54)]]:
			var stops:Array[Vector3]=[CENTER+r[2],CENTER+r[3]]
			Willow._resident(world,str(r[0]),stops[0],str(r[1]),"lebellia_ambient_"+str(r[0]),stops)
		for n in data.get("npcs",[]):
			Willow._resident(world,str(n.sheet),at(float(n.x),float(n.z)),str(n.name)+" — "+str(n.role),"lebellia_"+str(n.id))
			var steward:=world.get_node_or_null("lebellia_"+str(n.id)) as Sprite3D
			if steward!=null:preload("res://scripts/capital_species_3d.gd").attach(steward,"service_"+str(n.id))
	)
	steps.append(func():
		load("res://scripts/lebellia_sightline.gd").attach(world)
		load("res://scripts/lebellia_building_directory.gd").build(world,data)
		load("res://scripts/interiors.gd").build_capital_doors(world)
		load("res://scripts/lebellia_outskirts.gd").capital_marker(world)
		load("res://scripts/lebellia_ring.gd").city_markers(world)
		load("res://scripts/lebellia_crownland_dressing.gd").build(world,preload("res://scripts/lite.gd").on())
		Cloud._landmark_label(world,ARRIVAL+Vector3(0,2.4,0),"Lebellia • Wayfarer Gate")
	)
	return steps
static func build(world:Node)->void:
	for step in build_steps(world):step.call()
static func build_entry(world:Node)->void:
	Cloud._landmark_label(world,GATE+Vector3(0,2.3,0),"Lebellia wayfarer gate")
