extends SceneTree
const Items := preload("res://scripts/items.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")
const CASES := [
	["lanternsnail", "Reedmarsh", "lantern_amber", "lantern_broth"],
	["rimehare", "Glasswater Shore", "rime_quill", "rimeglass_loop"],
	["cloudray", "Cloudgrove", "kite_membrane", "gale_thread"],
]
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(valid: bool, what: String) -> void:
	if valid:
		print("ROOTWILD PASS ", what)
	else:
		failures += 1
		push_error("ROOTWILD FAIL " + what)

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):
		push_error("Set BELLROOT_QA_SAVE_ROOT to an existing scratch directory")
		quit(1)
		return
	seed(343)
	root.size = Vector2i(1280, 720)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	if world.get_script() == null:
		push_error("Could not load Bellroot. Import project assets first.")
		quit(1)
		return
	var game: Node = world.game
	game.save_path = dir.path_join("rootwild_qa.json")
	game.new_game("bellstaff")
	game.options.shake = false
	game.options.music = false
	game.apply_options()
	var player: Node3D = game.player
	player.level = 25
	player.refresh_stats()
	player.set_physics_process(false)
	for foe in game.enemies:
		foe.set_physics_process(false)
	for test in CASES:
		var id: String = test[0]
		var zone: String = test[1]
		var drops: String = test[2]
		var crafted: String = test[3]
		var foes: Array = game.enemies.filter(func(f): return f.kind == id)
		check(foes.size() == 3, id + " spawns three times")
		if foes.is_empty():
			continue
		for f in foes:
			check(game.zone_at(f.home) == zone and (zone != "Cloudgrove" or Cloud.walkable(f.home.x, f.home.z)), id + " has a valid regional home")
		var enemy: Node3D = foes[0]
		var at: Vector3 = enemy.home
		var sheet: Texture2D = Enemy.sheet_of(id)
		check(sheet.get_width() * 8 == sheet.get_height() * 15, id + " has a 15x8 sprite sheet")
		check(ResourceLoader.exists("res://art/icons/%s.png" % drops) and ResourceLoader.exists("res://art/icons/%s.png" % crafted), id + " has both item icons")
		enemy.target = player
		player.global_position = at + Vector3(1.5, 0, 0)
		player.hp = player.max_hp
		player.shield = 0.0
		player.statuses.clear()
		enemy.rule_cd = 0.0
		enemy._physics_process(0.016)
		check(enemy.wild_timer > 0.0 and is_instance_valid(enemy.wild_warning), id + " AI opens with a visible attack tell")
		check(enemy._wild_contains(player.global_position), id + " contains the threatened target")
		if id == "lanternsnail":
			check(enemy.shield > 0.0, "snail guards while withdrawing")
		player.global_position += Vector3(0, 0, 5)
		enemy._wild_resolve()
		check(is_equal_approx(player.hp, player.max_hp) and enemy.wild_warning == null, id + " can be dodged and clears the tell")
		player.global_position = at + Vector3(1.5, 0, 0)
		enemy._wild_begin(player.global_position)
		enemy._wild_resolve()
		check(player.hp < player.max_hp and (id == "lanternsnail" or player.has_status("freeze" if id == "rimehare" else "slow")), id + " actually hits with its advertised effect")
		player.statuses.clear()
		enemy._wild_begin(player.global_position)
		enemy.apply_status("stun", 1.0)
		var hp_before: float = player.hp
		enemy._physics_process(0.016)
		check(enemy.wild_warning == null and player.hp == hp_before, id + " cancels its tell when interrupted")
		for foe in foes:
			foe.take_damage(100000, "none", player)
		check(Items.count(game.flags, drops) == 3, id + " awards its drop on actual kills")
		var recipes: Array = Items.RECIPES.filter(func(row): return row[1] == crafted)
		check(recipes.size() == 1, crafted + " has one recipe")
		if recipes.is_empty():
			continue
		var recipe: Array = recipes[0]
		game.flags.coins = 9999
		for material in recipe[3]:
			if material != drops:
				Items.add(game.flags, material, recipe[3][material])
		check(game.town.craft(recipe) and Items.count(game.flags, crafted) == 1 and Items.count(game.flags, drops) == 3 - recipe[3][drops], crafted + " goes through the live crafting path")
	if Items.count(game.flags, "lantern_broth") > 0:
		player.statuses.clear()
		player.apply_status("slow", 1.5)
		player.shield = 0.0
		check(game.town.use("lantern_broth") and not player.has_status("slow") and is_equal_approx(player.shield, player.max_hp * 0.22), "broth clears slow and gives a shield")
	for pair in [["rimeglass_loop", "rime_quill"], ["gale_thread", "kite_membrane"]]:
		check(Items.dismantle(game.flags, pair[0]) == {pair[1]: 1}, pair[0] + " salvages one regional material")
	if DisplayServer.get_name() != "headless" and failures == 0:
		await _photo(world, game, dir)
	print("ROOTWILD FAILURES ", failures)
	quit(failures)

func _photo(world: Node, game: Node, dir: String) -> void:
	var player: Node3D = game.player
	player.statuses.clear()
	player.global_position = Vector3(0, 0, -18)
	world.camera.position += player.global_position - game.HOME
	game.options.numbers = false
	game.apply_options()
	for f in game.enemies:
		f.visible = false
	for i in CASES.size():
		var id: String = CASES[i][0]
		var f: Node3D = game.enemies.filter(func(candidate): return candidate.kind == id)[0]
		f.reset()
		f.global_position = Vector3(-2.6 + i * 2.6, 0, -19.4)
		f.sprite.texture = Enemy.frame_of(id, 1 if i != 1 else 0, 0)
		f.sprite.position.y = f.fly
		f.visible = true
		f.plate.text = f.title
		f.plate.modulate = Color("fff3c7")
	game.hud.close_overlays()
	for frame in 10:
		game.hud.banner_time = 0.0
		await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dir.path_join("Bellroot_Rootwild_In_Game.png")) == OK, "saved a renderer capture")
