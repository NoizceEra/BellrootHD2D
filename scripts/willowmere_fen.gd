extends RefCounted
## Local kingdom chapter; encounter progress is scoped to distinct spawned foes.
const Module:=preload("res://scripts/region_module.gd")
const Items:=preload("res://scripts/items.gd")
const Hero:=preload("res://scripts/hero.gd")
const Cloud:=preload("res://scripts/cloudgrove.gd")
const PixelArt:=preload("res://scripts/pixel.gd")
const Lite:=preload("res://scripts/lite.gd")
const CENTRE:=Vector3(-100,0,-140)
const QUAY_CENTRE:=Vector3(-100,0,-110)
const Quay:=preload("res://scripts/willowmere_quay.gd")
const Sedge:=preload("res://scripts/willowmere_sedge.gd")
const Marsh:=preload("res://scripts/willowmere_marsh.gd")
const Story:=preload("res://scripts/willowmere_story.gd")
const StaticBatch:=preload("res://scripts/static_batch.gd")
const GATE:=Vector3(-100,0,-91.5)
const STATION:=Vector3(-100,0,-126)
const SHARED_DOCK:=Vector3(-96,0,-122)
const FOES:Dictionary={
	"wick_west":{"kind":"rainwick","at":Vector3(-9,0,-3),"level":12},
	"wick_east":{"kind":"rainwick","at":Vector3(9,0,-3),"level":12},
	"wick_north":{"kind":"rainwick","at":Vector3(0,0,-11),"level":13},
	"burl":{"kind":"echoburl","at":Vector3(-17,0,-12),"level":14},
	"shell":{"kind":"lanternsnail","at":Vector3(17,0,-12),"level":15,"elite":true}
}
const SLUICES:Dictionary={"west":Vector3(-11,0,-6.6),"east":Vector3(11,0,-6.6)}
const CHOICES:Dictionary={"preserve":Vector3(-11,0,-16),"share":Vector3(11,0,-16)}
const CHAPTER_REQUIRED:=["wick_west","wick_east","wick_north","shell"]
const REWARD:=150
const PATROL_REWARD:=90
const SHOP:Dictionary={"potion_red":18,"potion_blue":20,"lantern_broth":52}
const GATHERS:Dictionary={"moonreed_cache":{"at":Vector3(32,0,-3),"item":"wickthread"},"shellsong_resin":{"at":Vector3(72,0,-14),"item":"lantern_amber"},"tideglass_cache":{"at":Vector3(72,0,7),"item":"wickthread"},"fen_reeds":{"at":Vector3(-8,0,14),"item":"wickthread"},"fen_resin":{"at":Vector3(8,0,14),"item":"lantern_amber"}}
static func buy(flags:Dictionary,id:String)->bool:
	if not SHOP.has(id) or int(flags.get("coins",0))<SHOP[id]:
		return false
	flags.coins-=SHOP[id]
	Items.add(flags,id,1)
	return true
static func gather(flags:Dictionary,id:String)->bool:
	if not GATHERS.has(id) or id in flags.get("chests",[]):
		return false
	flags.chests.append(id)
	Items.add(flags,GATHERS[id].item,1)
	return true
static func quay_holds(p:Vector3)->bool:
	return absf(p.x-QUAY_CENTRE.x)<=12.0 and p.z>=QUAY_CENTRE.z-8.0 and p.z<=QUAY_CENTRE.z+8.0
static func quay_bridge_holds(p:Vector3)->bool:
	return absf(p.x-QUAY_CENTRE.x)<=2.0 and p.z>-119.6 and p.z<-117.9
static func holds(p:Vector3)->bool:
	var local:=Vector2(p.x-CENTRE.x,p.z-CENTRE.z)
	return (absf(local.x)<=24.8 and absf(local.y)<=21.8) or Rect2(23.4,8.2,7.2,5.6).has_point(local) or Rect2(29.4,2.4,19.2,17.2).has_point(local) or preload("res://scripts/hinterland_data.gd").fen_holds(local) or quay_holds(p) or quay_bridge_holds(p)
static func landing()->Vector3:
	return CENTRE+Vector3(0,0,19)
static func state(flags:Dictionary)->Dictionary:
	return flags.get("willowmere_journey",{})
static func phase(flags:Dictionary)->int:
	return int(state(flags).get("phase",0))
static func _write(flags:Dictionary,s:Dictionary)->void:
	flags["willowmere_journey"]=s
static func defeated(flags:Dictionary)->Array:
	return state(flags).get("defeated",[])
static func sluices(flags:Dictionary)->Array:
	return state(flags).get("sluices",[])
static func patrol(flags:Dictionary)->bool:
	return state(flags).get("patrol",false)
static func patrols(flags:Dictionary)->int:
	return int(state(flags).get("patrols",0))
static func all_defeated(flags:Dictionary,ids:Array)->bool:
	return ids.all(func(id):return id in defeated(flags))
static func begin(flags:Dictionary,records:bool)->bool:
	if not records or phase(flags)!=0:
		return false
	_write(flags,{"phase":1,"defeated":[],"sluices":[],"choice":"","patrol":false,"patrols":0})
	return true
static func record(flags:Dictionary,id:String)->bool:
	var s:=state(flags)
	if not FOES.has(id) or (phase(flags)!=1 and not patrol(flags)) or id in defeated(flags):
		return false
	s.defeated.append(id)
	if phase(flags)==1 and all_defeated(flags,CHAPTER_REQUIRED):
		s.phase=2
	return true
static func mend(flags:Dictionary,id:String)->bool:
	var s:=state(flags)
	if phase(flags)!=2 or not SLUICES.has(id) or id in sluices(flags):
		return false
	s.sluices.append(id)
	return true
static func choose(flags:Dictionary,id:String)->bool:
	if phase(flags)!=2 or sluices(flags).size()!=2 or not CHOICES.has(id):
		return false
	var s:=state(flags)
	s.phase=3
	s.choice=id
	s.defeated=[]
	flags.coins+=REWARD
	Items.add(flags,"lantern_broth",1)
	if not "lilychime" in flags.chorlings and flags.dew==0:
		flags.dew=1
	return true
static func heritage_ready(flags:Dictionary)->bool:
	return phase(flags)==3 and flags.get("willow_festival",false)==true and int(flags.get("dungeons",{}).get("siltvault",0))>=1 and not flags.get("willow_heritage",false)
static func claim_heritage(flags:Dictionary,id:String)->bool:
	if not heritage_ready(flags) or id!=state(flags).get("choice",""):
		return false
	flags.willow_heritage=true
	flags.coins+=120
	Items.add(flags,"lantern_amber" if id=="preserve" else "wickthread",3)
	return true
static func begin_patrol(flags:Dictionary)->bool:
	if phase(flags)!=3 or patrol(flags) or patrols(flags)>=9999:
		return false
	state(flags).patrol=true
	state(flags).defeated=[]
	return true
static func claim_patrol(flags:Dictionary)->bool:
	if not patrol(flags) or not all_defeated(flags,FOES.keys()):
		return false
	var s:=state(flags)
	s.patrol=false
	s.defeated=[]
	s.patrols=patrols(flags)+1
	flags.coins+=PATROL_REWARD
	return true
static func objective(flags:Dictionary)->String:
	match phase(flags):
		0:return "Read the three Reedgate records, then speak to Tidewatch."
		1:
			var n:=CHAPTER_REQUIRED.filter(func(id):return id in defeated(flags)).size()
			return "Quiet the three Rainwicks and Elder Lantern Snail (%d/4)." % n
		2:return "Mend both sluices (%d/2), then choose a testimony at the northern shrines." % sluices(flags).size()
		3:
			if patrol(flags):
				return "Fen patrol: quiet each marked foe (%d/5); return to Tidewatch." % defeated(flags).size()
			return "The Listening Waters restored. Testimony: %s. Patrols: %d." % [state(flags).get("choice",""),patrols(flags)]
	return ""
static func goal(flags:Dictionary)->Vector3:
	if phase(flags)==0:
		return STATION
	if phase(flags)==1:
		for id in CHAPTER_REQUIRED:
			if not id in defeated(flags):
				return CENTRE+FOES[id].at
	if phase(flags)==2:
		for id in SLUICES:
			if not id in sluices(flags):
				return CENTRE+SLUICES[id]
		return CENTRE+CHOICES.share
	if patrol(flags):
		for id in FOES:
			if not id in defeated(flags):
				return CENTRE+FOES[id].at
	return STATION

static func shared_active(game:Node)->bool:
	return is_instance_valid(game.shared_presence) and game.shared_presence.fen_active()
static func set_shared(game:Node,on:bool)->void:
	if not is_instance_valid(game.world) or not game.world.region_stream.live.has("willowmere_fen"):
		return
	var root:Node3D=game.world.region_stream.live.willowmere_fen.root
	for e in root.get_children():
		if not e.has_meta("fen_spawn"):
			continue
		if on and not e.has_meta("fen_suspended"):
			e.set_meta("fen_suspended",{"alive":e.alive,"visible":e.visible,"process":e.process_mode,"layer":e.collision_layer,"mask":e.collision_mask})
			e._wild_clear()
			e.target=null
			e.alive=false
			e.visible=false
			e.process_mode=Node.PROCESS_MODE_DISABLED
			e.collision_layer=0
			e.collision_mask=0
			game.enemies.erase(e)
			if game.target==e:
				game.target=null
		elif not on and e.has_meta("fen_suspended"):
			var prior:Dictionary=e.get_meta("fen_suspended")
			e.remove_meta("fen_suspended")
			e.alive=prior.alive
			e.visible=prior.visible
			e.process_mode=prior.process
			e.collision_layer=prior.layer
			e.collision_mask=prior.mask
			if not e in game.enemies:
				game.enemies.append(e)

static func prompt(game:Node)->String:
	var p:Vector3=game.player.global_position
	if p.distance_to(GATE)<1.65:
		return "[E]  Skiff to Lilyglass Fen"
	if not holds(p):
		return ""
	if p.distance_to(landing())<1.8:
		return "[E]  Return to Reedgate"
	if p.distance_to(SHARED_DOCK)<1.6 and phase(game.flags)==3 and not patrol(game.flags):
		return "[E]  "+("Return to solo expedition" if game.shared_presence.fen_requested else "Join shared Fen expedition")
	if shared_active(game):
		return ""
	if p.distance_to(STATION)<1.8:
		return "[E]  Speak to Tidewatch"
	for id in GATHERS:
		if not id in game.flags.chests and p.distance_to(CENTRE+GATHERS[id].at)<1.5:
			return "[E]  Gather "+Items.ITEMS[GATHERS[id].item].name
	for id in SLUICES:
		if p.distance_to(CENTRE+SLUICES[id])<1.5:
			return "[E]  Inspect sluice"
	for id in CHOICES:
		if p.distance_to(CENTRE+CHOICES[id])<1.5:
			return "[E]  Claim heritage testimony" if heritage_ready(game.flags) and id==state(game.flags).get("choice","") else "[E]  "+("Preserve the record" if id=="preserve" else "Carry the song")
	for s in Marsh.SPOTS:
		if p.distance_to(s.at)<Marsh.TOUCH:
			return "[E]  Look into the "+String(s.title)
	var story_prompt:=Story.prompt(p)
	if story_prompt!="":
		return story_prompt
	return ""
static func transaction(game:Node,action:Callable)->bool:
	var old:Dictionary=game.flags.duplicate(true)
	if not action.call():
		return false
	if not game.save_game():
		game.flags=old
		game._deny("Could not save Willowmere progress")
		return false
	return true
static func interact(game:Node,records:bool)->bool:
	if prompt(game)=="":
		return false
	if game.shared_presence.fen_vault_active() or game.in_combat() or not game.player.alive:
		game._deny("Cannot travel or tend the sluices in combat")
		return true
	var p:Vector3=game.player.global_position
	if p.distance_to(GATE)<1.65:
		game.dungeon._move(landing())
		game.hud.banner("Lilyglass Fen","The Listening Waters")
		return true
	if p.distance_to(landing())<1.8:
		if game.shared_presence.fen_requested:
			game.shared_presence.fen_requested=false
			game.shared_presence.socket.close(1000,"Leaving Fen")
			game.shared_presence._clear()
			game.shared_presence.regional_suspended=true
		game.dungeon._move(GATE+Vector3(0,0,1.1))
		return true
	if p.distance_to(SHARED_DOCK)<1.6 and phase(game.flags)==3 and not patrol(game.flags):
		game.shared_presence.toggle_fen()
		return true
	if p.distance_to(STATION)<1.8:
		if phase(game.flags)==0 and records:
			transaction(game,func():return begin(game.flags,records))
		elif phase(game.flags)==3:
			if patrol(game.flags):
				if all_defeated(game.flags,FOES.keys()) and transaction(game,func():return claim_patrol(game.flags)):
					game.hud.banner("Fen patrol completed","+%d Chimes" % PATROL_REWARD)
			else:
				transaction(game,func():return begin_patrol(game.flags))
		game.hud.show_dialog("Tidewatch",objective(game.flags))
		return true
	for id in GATHERS:
		if not id in game.flags.chests and p.distance_to(CENTRE+GATHERS[id].at)<1.5:
			if transaction(game,func():return gather(game.flags,id)):
				refresh_markers(game)
				game.hud.toast("Gathered "+Items.ITEMS[GATHERS[id].item].name)
			return true
	for id in SLUICES:
		if p.distance_to(CENTRE+SLUICES[id])<1.5:
			if transaction(game,func():return mend(game.flags,id)):
				refresh_markers(game)
				game.hud.banner("Sluice mended","The water sings again.")
			else:
				game.hud.show_dialog("Sluice",objective(game.flags))
			return true
	for id in CHOICES:
		if p.distance_to(CENTRE+CHOICES[id])<1.5:
			if heritage_ready(game.flags) and id==state(game.flags).get("choice",""):
				if transaction(game,func():return claim_heritage(game.flags,id)):
					game.hud.banner("Keeper of the Record" if id=="preserve" else "Bearer of the Song","Heritage testimony - 120 Chimes and three regional materials")
				return true
			if phase(game.flags)==3:
				game.hud.show_dialog("Heritage testimony","Your oath is remembered." if game.flags.get("willow_heritage",false) else "Complete Lantern Vigil and clear Siltbound Vault, then return to the shrine of your chosen testimony.")
				return true
			if transaction(game,func():return choose(game.flags,id)):
				game.hud.banner("The Listening Waters","+%d Chimes and Lantern Broth" % REWARD)
			else:
				game.hud.show_dialog("Testimony",objective(game.flags))
			return true
	var story_id:=Story.near(p)
	if story_id!="":
		var shown:=[""]
		if transaction(game,func():
			shown[0]=Story.visit(game.flags,story_id)
			return true):
			game.hud.show_dialog(String(Story.spot(story_id).title),shown[0])
		return true
	for s in Marsh.SPOTS:
		if p.distance_to(s.at)<Marsh.TOUCH:
			if Marsh.seen(game.flags,s.id):
				game.hud.show_dialog(s.title,Marsh.looks(game.flags,s.id))
				return true
			var was_complete:=Marsh.complete(game.flags)
			if transaction(game,func():return Marsh.reflect(game.flags,String(s.id))>0):
				if not was_complete and Marsh.complete(game.flags):
					game.hud.banner("Three Reflections","+%d Chimes and two Lantern Broth" % Marsh.REWARD)
				else:
					game.hud.banner(String(s.title),"Reflection recorded - %d of %d" % [Marsh.count(game.flags),Marsh.SPOTS.size()])
			return true
	return false
static func _tree(world:Node,p:Vector3,tint:Color)->void:
	world._cyl(p+Vector3(0,1.15,0),.13,.22,2.3,world.mats.wood,6)
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint.darkened(.2)
	for off in [Vector3(0,2.2,0),Vector3(-.62,1.8,0),Vector3(.62,1.8,0)]:
		var mesh:=SphereMesh.new()
		mesh.radius=.76
		mesh.height=2.0
		mesh.radial_segments=8
		mesh.rings=4
		world._mesh(mesh,p+off,mat)
	world._collider(p+Vector3(0,.5,0),Vector3(.5,1,.5))
static func refresh_markers(game:Node)->void:
	if not game.world.region_stream.live.has("willowmere_fen"):
		return
	var group:Node3D=game.world.region_stream.live.willowmere_fen.root
	for id in GATHERS:
		var marker:=group.get_node_or_null("FenGather_"+id)
		if marker!=null:
			marker.visible=not id in game.flags.chests
	for id in SLUICES:
		var marker:=group.get_node_or_null("FenRepair_"+id)
		if marker!=null:
			marker.visible=id in sluices(game.flags)

static func _batch(world:Node,mesh:Mesh,positions:Array,colors:Array,scales:Array)->void:
	if positions.is_empty():return
	# Draw-call ratchet: recentre the batch on its centroid (instance
	# world positions unchanged) so it range-culls at 58 m + batch
	# spread, like lebellia_landmarks VineLeaves cells, instead of
	# drawing from any distance with its origin at the world origin.
	var centre:=Vector3.ZERO
	for p in positions:centre+=p
	centre/=positions.size()
	var spread:=0.0
	var lo:=Vector3.INF
	var hi:=-Vector3.INF
	for p in positions:
		var local:Vector3=p-centre
		spread=maxf(spread,local.length())
		lo=lo.min(local)
		hi=hi.max(local)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=mesh
	mm.instance_count=positions.size()
	for i in positions.size():
		var basis:=Basis.IDENTITY.scaled(scales[i]).rotated(Vector3.UP,float(i)*2.39996)
		mm.set_instance_transform(i,Transform3D(basis,positions[i]-centre))
		mm.set_instance_color(i,colors[i])
	var node:=MultiMeshInstance3D.new()
	node.name="FenFloraBatch"
	node.position=centre
	node.multimesh=mm
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=1.0
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end=58.0+ceilf(spread)
	node.visibility_range_end_margin=6.0
	node.custom_aabb=AABB(lo-Vector3.ONE,(hi-lo)+Vector3.ONE*2.0)
	world.add_child(node)

static func _flora(world:Node)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=80517
	var stems:Array=[]
	var stem_colors:Array=[]
	var stem_scales:Array=[]
	var blooms:Array=[]
	var bloom_colors:Array=[]
	var bloom_scales:Array=[]
	var pads:Array=[]
	var pad_colors:Array=[]
	var pad_scales:Array=[]
	# Low grasses are limited to banks and off-road pockets, never the combat/door lanes.
	for side in [-1.0,1.0]:
		for i in (28 if Lite.on() else 55):
			var p:=Vector3(side*rng.randf_range(5.2,21.8),0,rng.randf_range(-18.4,18.2))
			if absf(p.z-10)<2.4 or absf(p.z+5)<2.4 or (absf(absf(p.x)-16)<5.7 and p.z>-2.2 and p.z<7.0):
				continue
			if absf(p.z+17)<2.0 or (absf(absf(p.x)-6)<2.3 and p.z>14.5):
				continue
			for j in 3:
				var h:=rng.randf_range(.17,.52)
				stems.append(CENTRE+p+Vector3((j-1)*.11,h*.5,rng.randf_range(-.12,.12)))
				stem_colors.append([Color("3f775b"),Color("76a75f"),Color("b0c77a")][j])
				stem_scales.append(Vector3(.7,h,1.0))
			if i%2==0:
				blooms.append(CENTRE+p+Vector3(0,.23,0))
				bloom_colors.append([Color("f2d8a6"),Color("eab4c4"),Color("bacbe1")][i%3])
				bloom_scales.append(Vector3.ONE*rng.randf_range(.7,1.3))
		for j in (8 if Lite.on() else 15):
			var at:=CENTRE+Vector3(side*16+rng.randf_range(-4.0,4.0),.145,2.4+rng.randf_range(-3.1,3.1))
			pads.append(at)
			pad_colors.append([Color("4f8d69"),Color("80b579"),Color("5e9e72")][j%3])
			pad_scales.append(Vector3.ONE*rng.randf_range(.7,1.3))
			if j%3==0:
				blooms.append(at+Vector3(0,.095,0))
				bloom_colors.append(Color("f2c9d0"))
				bloom_scales.append(Vector3.ONE*1.25)
	var blade:=BoxMesh.new()
	blade.size=Vector3(.075,1.0,.065)
	var blossom:=SphereMesh.new()
	blossom.radius=.14
	blossom.height=.12
	blossom.radial_segments=7
	blossom.rings=3
	var leaf:=CylinderMesh.new()
	leaf.top_radius=.38
	leaf.bottom_radius=.38
	leaf.height=.045
	leaf.radial_segments=9
	_batch(world,blade,stems,stem_colors,stem_scales)
	_batch(world,blossom,blooms,bloom_colors,bloom_scales)
	_batch(world,leaf,pads,pad_colors,pad_scales)

static func build(world:Node)->void:
	var mats:Dictionary={"wood":world.mats.wood}
	for key in {"grass":"5e925b","path":"bcb597","cobble":"829d8a","water":"327d8a","lily":"75a56e","white":"dfd5b6","blue":"367a7c","gold":"dbb670","seed_glow":"b4e0af"}:
		var color:Color=Color({"grass":"5e925b","path":"bcb597","cobble":"829d8a","water":"327d8a","lily":"75a56e","white":"dfd5b6","blue":"367a7c","gold":"dbb670","seed_glow":"b4e0af"}[key])
		mats[key]=world._glow(color,.35) if key in ["gold","seed_glow"] else world._mat(PixelArt.noise_tex(color,"cobble" if key in ["path","cobble"] else "",73))
	mats["water"]=preload("res://scripts/willowmere_swamp.gd").water_mat()
	var layout:=Module.read("res://content/regions/willowmere_lilyglass.json")
	if not Module.build(world,layout,func(x:float,y:float,z:float):return CENTRE+Vector3(x,y,z),mats,_tree,Cloud._landmark_label):
		world._box(CENTRE+Vector3(0,-.5,0),Vector3(48,1,42),mats.grass)
		push_warning("Fen layout unavailable; safe skiff remains")
	world._box(CENTRE+Vector3(26,-1.05,0),Vector3(124,.08,62),mats.water)
	# Vault threshold is a decorative arch, collision stays outside the walkable doorway.
	var door:=CENTRE+Vector3(0,0,-17)
	for x in [-2.1,2.1]:
		world._box(door+Vector3(x,1.2,-1),Vector3(.8,2.4,.8),mats.white,true)
		world._cyl(door+Vector3(x,2.65,-1),.25,.4,.5,mats.gold)
	world._box(door+Vector3(0,2.7,-1),Vector3(4.8,.55,.7),mats.blue)
	world._box(door+Vector3(0,.04,0),Vector3(2.8,.08,1.3),mats.seed_glow)
	Cloud._landmark_label(world,door+Vector3(0,3.5,0),"Siltbound Vault - Lv14")
	_flora(world)
	_quay(world,mats)
	_sedge(world,mats)
	_marsh(world,mats)
	preload("res://scripts/willowmere_swamp.gd").decorate(world as Node3D,"fen",Lite.on())
	preload("res://scripts/hinterland_scenery.gd").districts(world,"willowmere",CENTRE,Lite.on())
	var resident:=Sprite3D.new()
	resident.name="Tidewatch"
	resident.texture=Hero.sheet_frame("turtle_bracken",0,0)
	resident.pixel_size=Hero.PIXEL
	resident.offset=Vector2(0,Hero.CELL/2.0-Hero.FEET)
	resident.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	resident.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	resident.position=STATION+Vector3(1.4,0,0)
	world.add_child(resident)
	Cloud._landmark_label(world,STATION+Vector3(1.4,2.1,0),"Tidewatch")
	Cloud._landmark_label(world,SHARED_DOCK+Vector3(0,1.8,0),"Shared expedition - after chapter")
	Cloud._landmark_label(world,landing()+Vector3(-2.1,1.2,0),"Shared masterworks: /inventory")
	world._box(SHARED_DOCK+Vector3(0,.03,0),Vector3(1.3,.06,1.3),mats.seed_glow)
	for id in GATHERS:
		var p:Vector3=CENTRE+GATHERS[id].at
		var first:=world.get_child_count()
		world._cyl(p+Vector3(0,.3,0),.21,.28,.6,mats.wood)
		world._cyl(p+Vector3(0,.68,0),.15,.22,.22,mats.seed_glow)
		Cloud._landmark_label(world,p+Vector3(0,1.5,0),Items.ITEMS[GATHERS[id].item].name)
		var nodes:=world.get_children().slice(first)
		var marker:=Node3D.new()
		marker.name="FenGather_"+id
		world.add_child(marker)
		for child in nodes:
			child.reparent(marker,true)
		# Perf (placement 2026-12-21): gather markers (2 prims + label)
		# sat range-0/shadow-on under JOIN_EXCLUDE holders. Merge in
		# place stamps prims + label 58+6; shadow off
		# (small lantern props, #627 precedent). refresh_markers'
		# holder visibility toggle is unchanged.
		StaticBatch.join_toggle_holder(marker)
		marker.visible=not is_instance_valid(world.game) or not id in world.game.flags.chests
	for id in SLUICES:
		var repaired:MeshInstance3D=world._cyl(CENTRE+SLUICES[id]+Vector3(0,.17,0),.38,.38,.34,mats.seed_glow,8)
		repaired.name="FenRepair_"+id
		# Same stamp bundled: named toggle prim, range-0/shadow-on before.
		repaired.visibility_range_end=58.0
		repaired.visibility_range_end_margin=6.0
		repaired.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		repaired.visible=is_instance_valid(world.game) and id in sluices(world.game.flags)
	# Foes belong to this region group; RegionStream unregisters them before eviction.
	if is_instance_valid(world.game):
		for id in FOES:
			var d:Dictionary=FOES[id]
			var e:Node3D=world.game._spawn(d.kind,CENTRE+d.at,d.level,"fen_"+d.kind)
			e.set_meta("fen_spawn",id)
			e.base_tint=Color.WHITE
			if d.get("elite",false):
				e.make_elite()
			# Regional encounters keep canonical species names and drop rules.
		for i in preload("res://scripts/hinterland_data.gd").FEN_FOES.size():
			var row:Array=preload("res://scripts/hinterland_data.gd").FEN_FOES[i]
			var foe:Node3D=world.game._spawn(row[0],CENTRE+Vector3(row[1],0,row[2]),row[3],preload("res://scripts/enemy.gd").FEN_ART.get(row[0],""))
			foe.set_meta("fen_spawn","hinterland_"+str(i))
			var rect:Rect2=preload("res://scripts/hinterland_data.gd").FEN[row[4]][1]
			foe.local_pocket=Rect2(rect.position+Vector2(CENTRE.x,CENTRE.z),rect.size).grow(-.8)
			foe.local_zone="Willowmere"

## Lantern Quay: the fen's stilt harbor south of the landing. A boardwalk crosses
## the gap left in the layout's south rail (local x -2..2, local z 21).
static func _quay(world:Node, mats:Dictionary)->void:
	var base:Vector3=QUAY_CENTRE
	world._box(base+Vector3(0,-.5,0),Vector3(24,1,16),mats.grass)
	world._box(base+Vector3(0,.04,-3.5),Vector3(4,.08,9),mats.path)
	world._box(base+Vector3(0,.04,0),Vector3(22,.08,4),mats.path)
	world._box(Vector3(base.x,-.14,-118.6),Vector3(4,.28,1.6),mats.wood)
	for x in [-1.85,1.85]:
		for z in [-119.05,-118.15]:
			world._cyl(Vector3(base.x+x,.36,z),.09,.11,.72,mats.wood,6)
	# Edge rails: north side keeps the boardwalk opening at local x -2..2.
	for x in [-7.0,7.0]:
		world._box(base+Vector3(x,.4,-8),Vector3(10,.8,.45),mats.wood,true)
	world._box(base+Vector3(0,.4,8),Vector3(24,.8,.45),mats.wood,true)
	for x in [-12.0,12.0]:
		world._box(base+Vector3(x,.4,0),Vector3(.45,.8,16),mats.wood,true)
	for p in [Vector2(-10.4,-6.3),Vector2(10.4,-6.3),Vector2(10.4,6.4)]:
		_tree(world,base+Vector3(p.x,0,p.y),Color("7fa58c"))
	preload("res://scripts/willowmere_quay_art.gd").decorate(world as Node3D,Lite.on())
	var rooms:=preload("res://scripts/interiors.gd")
	var door:Vector3=rooms.LIST[Quay.HUT].door
	world._box(door+Vector3(0,.05,0),Vector3(1.6,.08,.8),mats.gold)
	Cloud._landmark_label(world,base+Vector3(0,2.9,-4.6),"Lantern Quay")
	var willow=load("res://scripts/willowmere.gd")
	var keeper_stops:Array[Vector3]=[base+Vector3(-2.8,0,2.9),base+Vector3(2.2,0,2.9)]
	var ferry_stops:Array[Vector3]=[base+Vector3(9.4,0,-3.4),base+Vector3(6.4,0,-3.4)]
	willow._resident(world,"turtle_talla",base+Vector3(-2.8,0,2.9),"Maren - Quay Keeper","quay_keeper",keeper_stops)
	willow._resident(world,"owl_wayfinder_rain",base+Vector3(9.4,0,-3.4),"Pell - Ferryman","quay_ferryman",ferry_stops)

## Sedgewater Gardens seed kiosk: dressing, door path and two growers in the walled garden.
## The kiosk stands on the north side of the garden lane (world z -129).
static func _sedge(world:Node, mats:Dictionary)->void:
	preload("res://scripts/willowmere_sedge_art.gd").decorate(world as Node3D,Lite.on())
	world._box(Vector3(-60.5,.045,-130.85),Vector3(2.2,.08,1.7),mats.path)
	var rooms:=preload("res://scripts/interiors.gd")
	var door:Vector3=rooms.LIST[Sedge.KIOSK].door
	world._box(door+Vector3(0,.05,0),Vector3(1.6,.08,.8),mats.gold)
	Cloud._landmark_label(world,Sedge.BASE+Vector3(0.5,4.35,-5.0),"Sedgewater Seed Kiosk")
	var willow=load("res://scripts/willowmere.gd")
	var tilly_stops:Array[Vector3]=[Vector3(-59.0,0,-131.3),Vector3(-62.2,0,-131.3)]
	var bram_stops:Array[Vector3]=[Vector3(-66.0,0,-131.6),Vector3(-64.2,0,-131.6)]
	willow._resident(world,"mouse_tuck",Vector3(-59.0,0,-131.3),"Tilly - Seedkeeper","sedge_tilly",tilly_stops)
	willow._resident(world,"beetle_brindle",Vector3(-66.0,0,-131.6),"Bram - Grower","sedge_bram",bram_stops)

## Moonreed Pools, Shellsong Marsh and Tideglass Grove: the three marsh districts of the
## fen annex east of the landing. Centrepieces, marsh paths, lamps and labels.
## Path pads link the moonreed bridge head (-73,-150) to all three gather spots.
static func _marsh(world:Node, mats:Dictionary)->void:
	preload("res://scripts/willowmere_marsh_art.gd").decorate(world as Node3D,Lite.on())
	var paths:Array=[
		[Vector3(-61,.045,-147),Vector3(6.0,.06,5.4)],
		[Vector3(-67.4,.045,-149.2),Vector3(8.6,.06,2.0)],
		[Vector3(-66.9,.045,-143.5),Vector3(5.4,.06,1.7)],
		[Vector3(-63.9,.045,-145.4),Vector3(1.8,.06,3.6)],
		[Vector3(-49.5,.045,-147),Vector3(18.0,.06,1.9)],
		[Vector3(-38,.045,-147),Vector3(6.0,.06,5.4)],
		[Vector3(-31.0,.045,-154),Vector3(9.4,.06,1.7)],
		[Vector3(-35.4,.045,-151.6),Vector3(1.7,.06,5.2)],
		[Vector3(-38,.045,-138.2),Vector3(1.9,.06,12.6)],
		[Vector3(-38,.045,-129),Vector3(6.2,.06,5.8)],
		[Vector3(-31.0,.045,-133),Vector3(9.2,.06,1.7)],
		[Vector3(-35.3,.045,-132.6),Vector3(1.8,.06,3.0)],
	]
	for p in paths:
		world._box(p[0],p[1],mats.path)
