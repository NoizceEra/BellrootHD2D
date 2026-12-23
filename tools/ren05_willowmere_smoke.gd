extends SceneTree
const Main := preload("res://main.tscn")
const Willow := preload("res://scripts/willowmere.gd")
const Module := preload("res://scripts/region_module.gd")
const Lite := preload("res://scripts/lite.gd")
const Save := preload("res://scripts/save_store.gd")
const Wardrobe := preload("res://scripts/field_wardrobe.gd")
func _initialize() -> void:
	call_deferred("_run")
func check(v: bool, why: String) -> bool:
	if not v:
		push_error(why)
		quit(1)
	return v
func _run() -> void:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	var d := Module.read("res://content/regions/willowmere_reedgate.json")
	if not check(not d.is_empty() and d.objects.size()==137,"Authored layout missing"):
		return
	Lite.cached=1
	var world := Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path = qa.path_join("ren05.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.title_screen.visible=false
	game.hud.select_panel.visible=false
	game.hud.pause_menu.visible=false
	game.hud.close_menu_pages()
	paused=false
	game.player.global_position=Willow.FERRY
	if not check(Willow.interact(game) and not Willow.holds(game.player.global_position),"Level gate failed"):
		return
	game.player.level=12
	if not check(Willow.interact(game) and Willow.holds(game.player.global_position),"Ferry entry failed"):
		return
	if not check(world.region_stream.current=="willowmere" and world.region_stream.live.has("willowmere"),"Stream entry failed"):
		return
	var group: Node3D=world.region_stream.live.willowmere.root
	var child_count := group.get_child_count()
	if not check(child_count>=137 and child_count<=520,"Region node budget"):
		return
	if not check(group.get_node_or_null("turtle_bracken")!=null and group.get_node_or_null("turtle_talla")!=null and group.get_node_or_null("owl_archivist")!=null,"Resident art missing"):
		return
	if not check(game.zone_at(game.player.global_position)=="Willowmere" and game.shared_presence._map_id()=="willowmere","Shared town classification"):
		return
	if not check("Willowmere" in game.flags.discovered_regions,"Region discovery"):
		return
	await physics_frame
	await physics_frame
	var probe:=PhysicsPointQueryParameters3D.new()
	probe.position=Willow.CENTRE+Vector3(-20,.4,10)
	if not check(not world.get_world_3d().direct_space_state.intersect_point(probe).is_empty(),"Boundary collision missing"):
		return
	probe.position=Willow.CENTRE+Vector3(-24,.4,0)
	if not check(world.get_world_3d().direct_space_state.intersect_point(probe).is_empty(),"Lilygate bridge opening blocked"):
		return
	probe.position=Willow.Row.BASE+Vector3(0,.4,11)
	if not check(not world.get_world_3d().direct_space_state.intersect_point(probe).is_empty(),"Lilygate Row rail missing"):
		return
	for id in Willow.SITES:
		game.player.global_position=Willow.CENTRE+Willow.SITES[id].at
		if not check(Willow.interact(game) and id in game.flags.inspected_sites,"Record failed: "+id):
			return
		game.hud.dialog_panel.visible=false
	if not check(Willow.complete(game.flags),"All testimonies"):
		return
	var saved:=Save.read(game.save_path)
	if not check(not saved.is_empty() and Vector3(saved.pos[0],0,saved.pos[1]).distance_to(Willow.return_spot())<.01,"Backward-compatible dock save"):
		return
	game.player.global_position=Willow.landing()
	if not check(Willow.interact(game) and not Willow.holds(game.player.global_position) and not world.region_stream.live.has("willowmere"),"Return and eviction"):
		return
	if not check(game.load_game() and Willow.complete(game.flags),"Persistent records"):
		return
	var count:=0
	for slot in Wardrobe.SLOTS:
		count+=Wardrobe.OPTIONS[slot].size()
	if not check(count==87,"Wardrobe count"):
		return
	game.hud.windows.open("journal","",4)
	if not check(game.hud.windows.body.get_child_count()>8,"Chronicle UI"):
		return
	print("REN05_WILLOWMERE_PASS placements=",d.objects.size()," children=",child_count," styles=",count)
	world.queue_free()
	await process_frame
	quit(0)
