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
const LEVEL := 12
const SITES := {
	"willowmere_market":{"at":Vector3(-12,0,3.8),"name":"Market Memory","note":"The old ferrymen say the shells remember every flood, but none agree which flood came first."},
	"willowmere_glass":{"at":Vector3(12,0,3.8),"name":"Conservatory Record","note":"A lantern seed is recorded under three different calendars. The gardeners keep all three."},
	"willowmere_shell":{"at":Vector3(0,0,-12),"name":"Shellwright Testimony","note":"The shellwrights speak of a branch beneath the waters, not lost, but sleeping."}
}
static func holds(p: Vector3) -> bool:
	return reedgate_holds(p) or Fen.holds(p)
static func reedgate_holds(p:Vector3)->bool:
	return absf(p.x-CENTRE.x)<=20.8 and absf(p.z-CENTRE.z)<=18.8
static func landing() -> Vector3:
	return CENTRE+Vector3(0,0,15)
static func return_spot() -> Vector3:
	return FERRY+Vector3(0,0,1.1)
static func complete(flags: Dictionary) -> bool:
	return SITES.keys().all(func(id):return id in flags.get("inspected_sites",[]))
static func prompt(game: Node) -> String:
	var p: Vector3=game.player.global_position
	var fen_prompt:=Fen.prompt(game)
	if fen_prompt!="":
		return fen_prompt
	if reedgate_holds(p):
		if p.distance_to(landing())<2.0:
			return "[E]  Return to Chimecross"
		for id in SITES:
			if p.distance_to(CENTRE+SITES[id].at)<1.8:
				return "[E]  Read "+SITES[id].name
	elif p.distance_to(FERRY)<1.55:
		return "[E]  Willowmere ferry" if game.player.level>=LEVEL else "Willowmere ferry (level 12)"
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
		if game.player.level<LEVEL:
			game._deny("Willowmere requires level 12")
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
	for id in SITES:
		if p.distance_to(CENTRE+SITES[id].at)<1.8:
			if not id in game.flags.inspected_sites:
				game.flags.inspected_sites.append(str(id))
				if not game.save_game():
					game.flags.inspected_sites.erase(id)
					game._deny("Could not save discovery")
					return true
			game.hud.show_dialog(SITES[id].name,SITES[id].note)
			return true
	return false
static func _resident(world: Node, id: String, pos: Vector3, name: String) -> void:
	if not ResourceLoader.exists("res://art/heroes/"+id+".png","Texture2D"):
		return
	var sprite:=preload("res://scripts/willow_resident.gd").new()
	sprite.name=id
	sprite.sheet_id=id
	sprite.anchor=pos
	sprite.player=world.game.player if is_instance_valid(world.game) else null
	sprite.texture = Hero.sheet_frame(id,0,0)
	sprite.pixel_size = Hero.PIXEL
	sprite.offset = Vector2(0,Hero.CELL/2.0-Hero.FEET)
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.position = pos
	world.add_child(sprite)
	Cloud._landmark_label(world,pos+Vector3(0,2.1,0),name)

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
		var at:=CENTRE+Vector3(x,0,z)
		for j in 3:
			var lean:=Basis(Vector3.FORWARD,(j-1)*.25).rotated(Vector3.UP,rng.randf_range(0,TAU))
			reeds.set_instance_transform(i*3+j,Transform3D(lean,at+Vector3((j-1)*.10,.15,0)))
			reeds.set_instance_color(i*3+j,Color("78a760").darkened(rng.randf_range(0,.2)))
		flowers.set_instance_transform(i,Transform3D(Basis.IDENTITY,at+Vector3(0,.32,0)))
		flowers.set_instance_color(i,[Color("e6b4b7"),Color("f0d48a"),Color("b7b6e8")][i%3])
	for batch in [reeds,flowers]:
		var node:=MultiMeshInstance3D.new()
		node.multimesh=batch
		var material:=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.roughness=1.0
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(node)

static func build(world: Node) -> void:
	var mats: Dictionary={
		"cobble":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("758e70"),"cobble",41)),
		"grass":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("648f51"),"",44)),
		"path":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("b9b290"),"cobble",45)),
		"water":world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("287d88"),"",46),.28),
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
	_garden_instances(world)
	_resident(world,"turtle_bracken",CENTRE+Vector3(-13.2,0,3.2),"Bracken - Market Memory")
	_resident(world,"turtle_talla",CENTRE+Vector3(0.9,0,-12.9),"Talla - Shellwright")
	_resident(world,"owl_archivist",CENTRE+Vector3(13.2,0,3.2),"Archivist - Conservatory Record")
	Cloud._landmark_label(world,Fen.GATE+Vector3(0,2.3,0),"Lilyglass Fen skiff")
	world._box(Fen.GATE+Vector3(0,.05,0),Vector3(2.6,.10,1.4),mats.wood)
	for id in ["willow_reedmarket","willow_archive"]:
		var room:Dictionary=preload("res://scripts/interiors.gd").LIST[id]
		world._box(room.door+Vector3(0,.04,0),Vector3(1.6,.08,.8),mats.gold)

	for x in [-20.0,20.0]:
		world._box(CENTRE+Vector3(x,.4,0),Vector3(.45,.8,36),mats.wood,true)
	for z in [-18.0,18.0]:
		world._box(CENTRE+Vector3(0,.4,z),Vector3(40,.8,.45),mats.wood,true)
