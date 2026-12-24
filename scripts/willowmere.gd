extends RefCounted
## Independent solo kingdom slice, streamed only when visited.
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Module := preload("res://scripts/region_module.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")
const Hero := preload("res://scripts/hero.gd")
const Lite := preload("res://scripts/lite.gd")
const NAME := "Willowmere"
const CENTRE := Vector3(-100,0,-75)
const FERRY := Vector3(-8,0,1.2)
## Story only (owner, 22 Dec 2026): finishing Chapter I opens the ferry. The
## old level 12 route stays open so no earlier save loses the trip.
const OLD_LEVEL := 12
const M24 := preload("res://scripts/m24_finale.gd")

static func open(flags: Dictionary, level: int) -> bool:
	if level >= OLD_LEVEL or M24.complete(flags):
		return true
	var seen: Variant = flags.get("discovered_regions", [])
	if seen is Array and NAME in seen:
		return true
	var chests: Variant = flags.get("chests", [])
	return chests is Array and chests.any(func(key): return str(key).begins_with("willow_"))
const FESTIVAL:=CENTRE+Vector3(4.6,0,11.0)
const FESTIVAL_COST:Dictionary={"wickthread":2,"lantern_amber":1}
const FESTIVAL_REWARD:=60
const Items:=preload("res://scripts/items.gd")
const Row:=preload("res://scripts/willowmere_row.gd")
const Garden:=preload("res://scripts/willowmere_garden.gd")
const StaticBatch:=preload("res://scripts/static_batch.gd")
static func festival_ready(flags:Dictionary)->bool:
	return Fen.phase(flags)==3 and not flags.get("willow_festival",false) and FESTIVAL_COST.keys().all(func(id):return Items.count(flags,id)>=FESTIVAL_COST[id])
static func offer_festival(flags:Dictionary)->bool:
	if not festival_ready(flags):
		return false
	for id in FESTIVAL_COST:
		Items.add(flags,id,-FESTIVAL_COST[id])
	flags.willow_festival=true
	flags.coins+=FESTIVAL_REWARD
	Items.add(flags,"lantern_broth",1)
	return true
static func merchant_near(game:Node)->bool:
	if not reedgate_holds(game.player.global_position) or not game.world.region_stream.live.has("willowmere"):
		return false
	var group:Node3D=game.world.region_stream.live.willowmere.root
	var vendor:=group.get_node_or_null("reedtraveller") as Node3D
	return is_instance_valid(vendor) and vendor.global_position.distance_to(game.player.global_position)<1.8
const TALK:={
	"moss_kettle":["Moss - Kettle-keeper","Sit, sit. The kettle is not ready, and neither are you. Nobody here minds the waiting. It is half the tea.","The kettle is singing. Drink slowly; the fen will still be here when the cup is empty."],
	"pebble_hatchling":["Pebble - Hatchling","The owls bring us letters every tide. Who do the frogs get letters from?","I asked Moss how old the fen is. She said it is older than her and she is very old."],
	"turtle_bracken":["Bracken - Market Memory","We tell the owls everything. Do they tell you anything?","I remember every trade in this market. I have never been asked about the trades I did not make."],
	"turtle_talla":["Cowrie - Shellwright","A shell is patient. It builds one ring at a time and never apologises for how long that takes.","Mind the small shells on the bench; the hatchling collects them."]
}
static func talker_near(game:Node)->String:
	if not reedgate_holds(game.player.global_position) or not game.world.region_stream.live.has("willowmere"):
		return ""
	var group:Node3D=game.world.region_stream.live.willowmere.root
	for id in TALK:
		var n:=group.get_node_or_null(id) as Node3D
		if is_instance_valid(n) and n.global_position.distance_to(game.player.global_position)<1.8:
			return id
	return ""
static func talk(game:Node,id:String)->void:
	var key:="willow_talk_"+id
	var second:bool=key in game.flags.chests
	if not second:
		game.flags.chests.append(key)
	game.hud.show_dialog(TALK[id][0],TALK[id][2] if second else TALK[id][1])
static func refresh_festival(game:Node)->void:
	if not game.world.region_stream.live.has("willowmere"):
		return
	var group:Node3D=game.world.region_stream.live.willowmere.root
	var marker:=group.get_node_or_null("LanternVigil")
	if is_instance_valid(marker):
		marker.visible=game.flags.get("willow_festival",false)

const SITES := {
	"willowmere_market":{"at":Vector3(-12,0,3.8),"name":"Market Memory","note":"The old ferrymen say the shells remember every flood, but none agree which flood came first."},
	"willowmere_glass":{"at":Vector3(12,0,3.8),"name":"Conservatory Record","note":"A lantern seed is recorded under three different calendars. The gardeners keep all three."},
	"willowmere_shell":{"at":Vector3(0,0,-12),"name":"Shellwright Testimony","note":"The shellwrights speak of a branch beneath the waters, not lost, but sleeping."},
	"willowmere_dewfall":{"at":Vector3(35,0,-9.2),"name":"Dewfall Stone","note":"The gardeners read the weather in dew on these stones. They say the rain was never taken; it only forgot the way home for a while."}
}
static func row_holds(p:Vector3)->bool:
	return absf(p.x-Row.BASE.x)<=12.0 and absf(p.z-Row.BASE.z)<=11.0
static func row_bridge_holds(p:Vector3)->bool:
	return p.x>=-128.6 and p.x<=-120.0 and absf(p.z-Row.BASE.z)<=2.0
static func garden_holds(p:Vector3)->bool:
	return absf(p.x-Garden.BASE.x)<=11.0 and absf(p.z-Garden.BASE.z)<=10.0
static func garden_bridge_holds(p:Vector3)->bool:
	return p.x>=-80.0 and p.x<=-75.9 and absf(p.z-Garden.BASE.z)<=2.0
static func holds(p: Vector3) -> bool:
	return reedgate_holds(p) or row_holds(p) or row_bridge_holds(p) or garden_holds(p) or garden_bridge_holds(p) or Fen.holds(p)
static func reedgate_holds(p:Vector3)->bool:
	return absf(p.x-CENTRE.x)<=20.8 and absf(p.z-CENTRE.z)<=18.8
static func landing() -> Vector3:
	return CENTRE+Vector3(0,0,15)
static func return_spot() -> Vector3:
	return FERRY+Vector3(0,0,1.1)
static func complete(flags: Dictionary) -> bool:
	return SITES.keys().all(func(id):return id in flags.get("inspected_sites",[]))
static func _nearest_site(p:Vector3)->Array:
	var best:=""
	var dist:=1.8
	for id in SITES:
		var d:float=p.distance_to(CENTRE+SITES[id].at)
		if d<dist:
			dist=d
			best=id
	return [best,dist]
# Talkers stand on the market/shell testimony stones (Bracken/Cowrie
# routes pass within Talk radius of the site), so fixed Talk-over-Read
# priority made those testimonies unreadable standing at the stone.
# Nearest target wins; ties keep Talk/merchant.
static func _read_first(game:Node)->bool:
	var p:Vector3=game.player.global_position
	var site:=_nearest_site(p)
	if site[0]=="":
		return false
	var group:Node3D=game.world.region_stream.live.willowmere.root if game.world.region_stream.live.has("willowmere") else null
	if group==null:
		return true
	for id in TALK:
		var n:=group.get_node_or_null(id) as Node3D
		if is_instance_valid(n) and n.global_position.distance_to(p)<=site[1]:
			return false
	var vendor:=group.get_node_or_null("reedtraveller") as Node3D
	if is_instance_valid(vendor) and vendor.global_position.distance_to(p)<=site[1]:
		return false
	return true
static func prompt(game: Node) -> String:
	var p: Vector3=game.player.global_position
	var fen_prompt:=Fen.prompt(game)
	if fen_prompt!="":
		return fen_prompt
	if reedgate_holds(p) or garden_holds(p):
		if p.distance_to(landing())<2.0:
			return "[E]  Return to Chimecross"
		if p.distance_to(FESTIVAL)<1.6:
			return "[E]  Lantern Vigil"
		if _read_first(game):
			return "[E]  Read "+SITES[_nearest_site(p)[0]].name
		if merchant_near(game):
			return "[E]  Browse travelling merchant"
		if talker_near(game)!="":
			return "[E]  Talk"
		for id in SITES:
			if p.distance_to(CENTRE+SITES[id].at)<1.8:
				return "[E]  Read "+SITES[id].name
	elif p.distance_to(FERRY)<1.55:
		return "[E]  Willowmere ferry" if open(game.flags,game.player.level) else "Willowmere ferry (after the lantern crossing)"
	return ""
static func interact(game: Node) -> bool:
	if prompt(game)=="" or game.dungeon.inside():
		return false
	if Fen.interact(game,complete(game.flags)):
		return true
	if game.in_combat() or not game.player.alive:
		game._deny("Cannot travel or read while in combat")
		return true
	var p: Vector3=game.player.global_position
	if not holds(p):
		if not open(game.flags,game.player.level):
			game._deny("The ferry waits until the lantern crossing holds.")
			return true
		game.dungeon._move(landing())
		game.discover_region(NAME)
		game.hud.banner(NAME,"Reedgate - the quiet kingdom")
		game.save_game()
		return true
	if p.distance_to(landing())<2.0:
		game.dungeon._move(return_spot())
		game.save_game()
		return true
	if p.distance_to(FESTIVAL)<1.6:
		if game.flags.get("willow_festival",false):
			var choice:String=Fen.state(game.flags).get("choice","")
			game.hud.show_dialog("Lantern Vigil","The record is kept in every lantern." if choice=="preserve" else "The song travels with every lantern.")
		elif Fen.phase(game.flags)!=3:
			game.hud.show_dialog("Lantern Vigil","Restore the Listening Waters before lighting the festival lanterns.")
		elif not festival_ready(game.flags):
			game.hud.show_dialog("Lantern Vigil","Offer two Rainwick Thread and one Lantern Amber to light the festival.")
		elif Fen.transaction(game,func():return offer_festival(game.flags)):
			refresh_festival(game)
			game.hud.banner("Lantern Keeper","Vigil completed - 60 Chimes and Lantern Broth")
		return true
	if _read_first(game):
		return _read_site(game,_nearest_site(p)[0])
	if merchant_near(game):
		game.hud.windows.open("willow_shop")
		return true
	var talker:=talker_near(game)
	if talker!="":
		talk(game,talker)
		return true
	for id in SITES:
		if p.distance_to(CENTRE+SITES[id].at)<1.8:
			return _read_site(game,id)
	return false
static func _read_site(game:Node,id:String)->bool:
	if not id in game.flags.inspected_sites:
		game.flags.inspected_sites.append(str(id))
		if not game.save_game():
			game.flags.inspected_sites.erase(id)
			game._deny("Could not save discovery")
			return true
	game.hud.show_dialog(SITES[id].name,SITES[id].note)
	return true
static func _resident(world: Node, id: String, pos: Vector3, name: String, node_id: String="", stops: Array[Vector3]=[]) -> void:
	var models:=preload("res://scripts/capital_species_3d.gd")
	var rat:=models.rat_model(id)
	if rat.is_empty():
		if not ResourceLoader.exists("res://art/heroes/"+id+".png","Texture2D"):return
	elif models.frame(rat,0,0)==null:return
	var sprite:=preload("res://scripts/willow_resident.gd").new()
	sprite.name=id if node_id=="" else node_id
	sprite.sheet_id=id
	sprite.route=stops
	sprite.schedule_name="merchant" if node_id=="reedtraveller" else "resident"
	sprite.anchor=pos
	sprite.player=world.game.player if is_instance_valid(world.game) else null
	sprite.texture = Hero.sheet_frame(id,0,0)
	sprite.pixel_size = Hero.PIXEL
	sprite.offset = Vector2(0,Hero.CELL/2.0-Hero.FEET)
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	# Wave 44: alpha-discard like every setup_sprite actor, so the
	# shadow pass casts the silhouette, not the full quad; cast starts
	# OFF and willow_resident's 24 m shadow profile enables it near
	# the player (far residents must not cast at stream-in either).
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.position = pos
	world.add_child(sprite)
	var label:=Label3D.new()
	label.text=name
	label.font=preload("res://art/fonts/Briarhand-Bold.ttf")
	label.font_size=32
	label.pixel_size=.0055
	label.outline_size=8
	label.visibility_range_end=9.0
	label.visibility_range_end_margin=3.0
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position=Vector3(0,2.1,0)
	sprite.add_child(label)
	sprite.sign=label
	if node_id.begins_with("lebellia_") and not stops.is_empty():
		preload("res://scripts/capital_species_3d.gd").attach(sprite,"roam_"+id)

static func _vigil(world:Node,mats:Dictionary)->void:
	Cloud._landmark_label(world,FESTIVAL+Vector3(0,1.8,0),"Lantern Vigil")
	var first:=world.get_child_count()
	for off in [Vector3(-.75,0,0),Vector3(.75,0,0),Vector3(0,0,-.75),Vector3(0,0,.75)]:
		world._cyl(FESTIVAL+off+Vector3(0,.55,0),.13,.18,1.1,mats.wood)
		world._cyl(FESTIVAL+off+Vector3(0,1.22,0),.19,.22,.24,mats.seed_glow)
	var nodes:=world.get_children().slice(first)
	var marker:=Node3D.new()
	marker.name="LanternVigil"
	world.add_child(marker)
	for child in nodes:
		child.reparent(marker,true)
	# Perf (placement 2026-12-21): the vigil's 8 prims (4 wood posts +
	# 4 glow caps) sat range-0/shadow-on under the JOIN_EXCLUDE holder,
	# so the streamed join never touched them. Join in place under the
	# named holder (8 -> 2 by material, 58+6 cull), shadow
	# off like the Lebellia festival join (#627); refresh_festival's
	# visibility toggle on the holder is unchanged.
	StaticBatch.join_toggle_holder(marker)
	marker.visible=is_instance_valid(world.game) and world.game.flags.get("willow_festival",false)


## Drooping willow silhouettes use the same four meshes plus trunk collider as
## the older regional tree, with no dynamic lights or extra shadow casters.
static func _willow_tree(world: Node, pos: Vector3, tint: Color) -> void:
	world._cyl(pos+Vector3(0,1.2,0),.11,.22,2.4,world.mats.wood,6)
	var leaf:=StandardMaterial3D.new()
	leaf.albedo_color=tint.darkened(.22)
	leaf.roughness=1.0
	for part in [[Vector3(0,2.35,0),.92,2.05],[Vector3(-.68,1.78,.10),.61,2.15],[Vector3(.65,1.82,-.08),.63,2.0]]:
		var ball:=SphereMesh.new()
		ball.radius=part[1]
		ball.height=part[2]
		ball.radial_segments=8
		ball.rings=4
		world._mesh(ball,pos+part[0],leaf)
	world._collider(pos+Vector3(0,.5,0),Vector3(.5,1,.5))

## Decorative reed/flower instance batches: no new colliders or per-frame logic.
## Lite reduces instances, never paths, residents, or interactive geometry.
static func _garden_instances(world: Node) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=55031
	var reeds:=MultiMesh.new()
	reeds.transform_format=MultiMesh.TRANSFORM_3D
	reeds.use_colors=true
	var blade:=BoxMesh.new()
	blade.size=Vector3(.065,.27,.055)
	reeds.mesh=blade
	var clusters:=24 if Lite.on() else 52
	reeds.instance_count=clusters*3
	var flowers:=MultiMesh.new()
	flowers.transform_format=MultiMesh.TRANSFORM_3D
	flowers.use_colors=true
	var blossom:=SphereMesh.new()
	blossom.radius=.09
	blossom.height=.11
	blossom.radial_segments=6
	blossom.rings=3
	flowers.mesh=blossom
	flowers.instance_count=clusters
	for i in clusters:
		var side:float=-1.0 if i%2==0 else 1.0
		var x:float=side*(3.0+rng.randf_range(0,.9))
		var z:float=rng.randf_range(-13.0,14.0)
		if absf(z-2.0)<1.8 or absf(z+9.0)<1.8:
			z+=3.4
		var at:=Vector3(x,0,z)
		for j in 3:
			var lean:=Basis(Vector3.FORWARD,(j-1)*.25).rotated(Vector3.UP,rng.randf_range(0,TAU))
			reeds.set_instance_transform(i*3+j,Transform3D(lean,at+Vector3((j-1)*.10,.15,0)))
			reeds.set_instance_color(i*3+j,Color("78a760").darkened(rng.randf_range(0,.2)))
		flowers.set_instance_transform(i,Transform3D(Basis.IDENTITY,at+Vector3(0,.32,0)))
		flowers.set_instance_color(i,[Color("e6b4b7"),Color("f0d48a"),Color("b7b6e8")][i%3])
	for batch in [reeds,flowers]:
		var node:=MultiMeshInstance3D.new()
		node.name="WillowmereGardenReeds" if batch==reeds else "WillowmereGardenFlowers"
		node.multimesh=batch
		var material:=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.roughness=1.0
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Draw-call ratchet: instances are local to CENTRE and the node
		# sits there, so the batch range-culls (58 m + ~15 m batch
		# half-diagonal, like lebellia_outer_recipes) instead of drawing
		# from any distance -- and Lite's 52 m sweep no longer measures
		# from the world origin and hides the garden in-region.
		node.position=CENTRE
		node.visibility_range_end=73.0
		node.visibility_range_end_margin=6.0
		node.custom_aabb=AABB(Vector3(-4.5,-0.5,-14.5),Vector3(9,1.5,29))
		world.add_child(node)

static func build(world: Node) -> void:
	var mats: Dictionary={
		"cobble":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("758e70"),"cobble",41)),
		"grass":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("648f51"),"",44)),
		"path":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("b9b290"),"cobble",45)),
		"water":preload("res://scripts/willowmere_swamp.gd").water_mat(),
		"lily":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("4f8555"),"",47)),
		"wood":world.mats.wood,
		"white":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("e5dec2"),"brick",42)),
		"blue":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("437f7d"),"roof",43)),
		"gold":world._glow(Color("d9ae68"),.25),
		"seed_glow":world._glow(Color("c5edac"),.5)
	}
	var at:=func(x:float,y:float,z:float)->Vector3:return CENTRE+Vector3(x,y,z)
	var layout:=Module.read("res://content/regions/willowmere_reedgate.json")
	if not Module.build(world,layout,at,mats,_willow_tree,Cloud._landmark_label):
		world._box(CENTRE+Vector3(0,-.5,0),Vector3(40,1,36),mats.cobble)
		Cloud._landmark_label(world,landing()+Vector3(0,2,0),"Return ferry")
		push_warning("Willowmere layout unavailable; safe return remains")
	# Water surrounds the bounded island, but has no physics or travel surface.
	world._box(CENTRE+Vector3(0,-1.05,0),Vector3(76,.08,62),mats.water)
	_row(world,mats)
	_garden(world,mats)
	_garden_instances(world)
	preload("res://scripts/willowmere_swamp.gd").decorate(world as Node3D,"reedgate",Lite.on())
	preload("res://scripts/regional_civic_dressing.gd").decorate(world as Node3D,"willowmere",Lite.on())
	preload("res://scripts/willowmere_storybook.gd").decorate(world,Lite.on())
	preload("res://scripts/willowmere_props.gd").decorate(world,Lite.on())
	_resident(world,"turtle_bracken",CENTRE+Vector3(-13.2,0,3.2),"Bracken - Market Memory","",[CENTRE+Vector3(-13.2,0,3.2),CENTRE+Vector3(-11.7,0,3.2)])
	_resident(world,"turtle_talla",CENTRE+Vector3(.9,0,-12.9),"Cowrie - Shellwright","",[CENTRE+Vector3(.9,0,-12.9),CENTRE+Vector3(2.4,0,-12.9)])
	_resident(world,"turtle_bracken",CENTRE+Vector3(-3.2,0,12.6),"Moss - Kettle-keeper","moss_kettle",[CENTRE+Vector3(-3.2,0,12.6),CENTRE+Vector3(-3.2,0,13.4)])
	_resident(world,"turtle_talla",CENTRE+Vector3(-9.6,0,6.4),"Pebble - Hatchling","pebble_hatchling",[CENTRE+Vector3(-9.6,0,6.4),CENTRE+Vector3(-7.0,0,6.4),CENTRE+Vector3(-7.0,0,8.6),CENTRE+Vector3(-9.6,0,8.6)])
	_resident(world,"owl_archivist",CENTRE+Vector3(13.2,0,3.2),"Archivist - Conservatory Record","",[CENTRE+Vector3(13.2,0,3.2),CENTRE+Vector3(11.7,0,3.2)])
	_resident(world,"turtle_bracken",CENTRE+Vector3(-5,0,9.5),"Reedtraveller - provisions","reedtraveller",[CENTRE+Vector3(-5,0,9.5),CENTRE+Vector3(-2,0,9.5),CENTRE+Vector3(-2,0,12.0),CENTRE+Vector3(-5,0,12.0)])
	_vigil(world,mats)
	preload("res://scripts/willowmere_main.gd").build(world,mats)
	Cloud._landmark_label(world,Fen.GATE+Vector3(0,2.3,0),"Lilyglass Fen skiff")
	world._box(Fen.GATE+Vector3(0,.05,0),Vector3(2.6,.10,1.4),mats.wood)
	for id in ["willow_reedmarket","willow_archive"]:
		var room:Dictionary=preload("res://scripts/interiors.gd").LIST[id]
		world._box(room.door+Vector3(0,.04,0),Vector3(1.6,.08,.8),mats.gold)

	for x in [-20.0,20.0]:
		# Both gates open onto bridges at local z -2..2 (Lilygate Row west, Dewfall Garden east).
		for z in [-10.0,10.0]:
			world._box(CENTRE+Vector3(x,.4,z),Vector3(.45,.8,16),mats.wood,true)
	for z in [-18.0,18.0]:
		world._box(CENTRE+Vector3(0,.4,z),Vector3(40,.8,.45),mats.wood,true)

## Dewfall Garden: a flowering sanctuary east of Reedgate, joined by a short plank bridge.
## Its dew-basin shrine holds the fourth Reedgate testimony.
static func _garden(world: Node, mats: Dictionary) -> void:
	var base:Vector3=Garden.BASE
	world._box(base+Vector3(0,-.5,0),Vector3(22,1,20),mats.grass)
	world._box(base+Vector3(0,.04,0),Vector3(20,.08,4),mats.path)
	world._box(Vector3(-78,-.14,-76),Vector3(4.4,.28,4),mats.wood)
	for z in [-78.1,-73.9]:
		world._box(Vector3(-78,.4,z),Vector3(4.4,.8,.45),mats.wood,true)
	# Dew pool at the heart of the garden, edged with pale stone.
	world._box(base+Vector3(0,.05,-5.2),Vector3(4.6,.06,3.0),mats.water)
	for z in [-6.75,-3.65]:
		world._box(base+Vector3(0,.11,z),Vector3(4.9,.10,.18),mats.white)
	for x in [-2.45,2.45]:
		world._box(base+Vector3(x,.11,-5.2),Vector3(.18,.10,3.1),mats.white)
	world._box(base+Vector3(0,.4,-10),Vector3(22,.8,.45),mats.wood,true)
	world._box(base+Vector3(0,.4,10),Vector3(22,.8,.45),mats.wood,true)
	world._box(base+Vector3(11,.4,0),Vector3(.45,.8,20),mats.wood,true)
	for z in [-6.0,6.0]:
		world._box(base+Vector3(-11,.4,z),Vector3(.45,.8,8),mats.wood,true)
	for p in [Vector2(-9.4,-8.6),Vector2(9.4,-8.6),Vector2(-9.4,8.4),Vector2(9.4,8.4)]:
		_willow_tree(world,base+Vector3(p.x,0,p.y),Color("c1a8d8") if p.x<0.0 else Color("d8a8c8"))
	preload("res://scripts/willowmere_dew_art.gd").decorate(world as Node3D,Lite.on())
	Cloud._landmark_label(world,Garden.shrine()+Vector3(0,3.0,0),"Dewfall Garden")
	_resident(world,"owl_archivist_rain",base+Vector3(-2.6,0,-2.9),"Nim - Dew-keeper","garden_nim",[base+Vector3(-2.6,0,-2.9),base+Vector3(2.4,0,-2.9)])

## Lilygate Row: a woven-reed hamlet west of Reedgate's gate, joined by a plank bridge.
## The bridge spans the gap left in Reedgate's west rail; the island is 24 by 22 units.
static func _row(world: Node, mats: Dictionary) -> void:
	var base:Vector3=Row.BASE
	world._box(base+Vector3(0,-.5,0),Vector3(24,1,22),mats.grass)
	world._box(Vector3(base.x-8,-1.05,base.z),Vector3(20,.08,30),mats.water)
	world._box(base+Vector3(2,.04,0),Vector3(20,.08,4),mats.path)
	for side in [-5.0,5.0]:
		world._box(base+Vector3(side,.045,-2.4),Vector3(2.0,.08,3.6),mats.path)
	# Plank bridge with solid side rails and ornamental posts.
	world._box(Vector3(-124,-.14,-75),Vector3(8.4,.28,4),mats.wood)
	for z in [-77.1,-72.9]:
		world._box(Vector3(-124,.4,z),Vector3(8.4,.8,.45),mats.wood,true)
		for x in [-127.2,-125.6,-124.0,-122.4,-120.8]:
			world._cyl(Vector3(x,.56,z),.07,.09,.56,mats.wood,6)
	# Island edge rails with the bridge opening on the east side.
	world._box(base+Vector3(0,.4,-11),Vector3(24,.8,.45),mats.wood,true)
	world._box(base+Vector3(0,.4,11),Vector3(24,.8,.45),mats.wood,true)
	world._box(base+Vector3(-12,.4,0),Vector3(.45,.8,22),mats.wood,true)
	for z in [-6.5,6.5]:
		world._box(base+Vector3(12,.4,z),Vector3(.45,.8,9),mats.wood,true)
	for p in [Vector2(-10.6,-9.4),Vector2(10.6,-9.4),Vector2(-10.6,9.2),Vector2(10.6,9.2)]:
		_willow_tree(world,base+Vector3(p.x,0,p.y),Color("8fb27a"))
	preload("res://scripts/willowmere_row_art.gd").decorate(world as Node3D,Lite.on())
	var rooms:=preload("res://scripts/interiors.gd")
	for id in [Row.REED,Row.HERON]:
		var door:Vector3=rooms.LIST[id].door
		world._box(door+Vector3(0,.05,0),Vector3(1.6,.08,.8),mats.gold)
	Cloud._landmark_label(world,base+Vector3(0,2.9,3.2),"Lilygate Row")
	_resident(world,"turtle_orra_rain",base+Vector3(-3.2,0,-2.6),"Orra - Reedsmith","row_orra",[base+Vector3(-3.2,0,-2.6),base+Vector3(-7.4,0,-2.6)])
	_resident(world,"turtle_hesh_work",base+Vector3(7.0,0,-2.6),"Hesh - Heron House","row_hesh",[base+Vector3(7.0,0,-2.6),base+Vector3(3.6,0,-2.6)])
