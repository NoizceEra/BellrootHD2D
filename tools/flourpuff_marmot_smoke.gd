extends SceneTree
const Enemy := preload("res://scripts/enemy.gd")
const Items := preload("res://scripts/items.gd")
var passes := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(valid: bool, what: String) -> void:
	if valid:
		passes += 1
		print("MARMOT PASS ", what)
	else:
		failures += 1
		push_error("MARMOT FAIL " + what)

func finish() -> void:
	print("MARMOT RESULT ", passes, " PASS / ", failures, " FAIL")
	quit(int(failures != 0))

# Exercise the real CharacterBody3D collision shape instead of teleporting through the wall.
func walk_segment(player: CharacterBody3D, goal: Vector3) -> bool:
	for _i in range(320):
		var offset := goal - player.global_position
		offset.y = 0.0
		if offset.length() <= 0.045:
			return true
		if player.move_and_collide(offset.limit_length(0.15)) != null:
			print("MARMOT WALK blocked at ", player.global_position, " on leg to ", goal)
			return false
	return false

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		push_error("Requires an existing scratch directory and no world endpoint")
		quit(1)
		return
	seed(343)
	root.size = Vector2i(1280, 720)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	if world.get_script() == null:
		quit(1)
		return
	var game: Node = world.game
	# Match standard isolated fixture convention. No existing user profile touched.
	game.save_path = dir.path_join("flourpuff_smoke.json")
	game.new_game("bellstaff")
	await physics_frame
	await physics_frame
	var player: Node3D = game.player
	player.set_physics_process(false)
	for foe in game.enemies:
		foe.set_physics_process(false)
	var foes: Array = game.enemies.filter(func(f): return f.kind == "flourpuffmarmot")
	var enabled := "--regional-exclusive-preview" in OS.get_cmdline_user_args()
	check(game._flourpuff_preview_allowed() == enabled, "native scratch profile respects exact opt-in")
	if not enabled:
		check(foes.is_empty(), "normal game has no Marmot")
		finish()
		return
	check(foes.size() == 1, "exactly one region-exclusive Marmot")
	if foes.size() != 1:
		finish()
		return
	game._place_flourpuff_preview()
	check(game.enemies.filter(func(f): return f.kind == "flourpuffmarmot").size() == 1, "placement is idempotent")
	var save_path: String = game.save_path
	game.save_path = "user://should-never-write-here.json"
	check(not game._flourpuff_preview_allowed(), "normal save rejects preview")
	game.save_path = save_path
	OS.set_environment("BELLROOT_WORLD_URL", "wss://example.invalid")
	check(not game._flourpuff_preview_allowed(), "shared endpoint rejects preview")
	OS.unset_environment("BELLROOT_WORLD_URL")
	var enemy: Node3D = foes[0]
	var at: Vector3 = enemy.home
	check(game.zone_at(at) == "Chimecross" and at.z < -19.5 and enemy.level == 1 and player.level == 1, "spawns behind the north wall at starter level")
	var sheet: Texture2D = Enemy.sheet_of("flourpuffmarmot")
	check(sheet != null and sheet.get_width() * 8 == sheet.get_height() * 15, "approved 15x8 atlas loads")
	var sphere := SphereShape3D.new()
	sphere.radius = 0.28
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = sphere
	probe.collision_mask = 1
	probe.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.55)
	var space: PhysicsDirectSpaceState3D = enemy.get_world_3d().direct_space_state
	check(space.intersect_shape(probe, 1).is_empty(), "encounter anchor is clear of scenery")
	check(not enemy._inside_local_pocket(Vector3(0, 0, -16.4)) and not enemy._inside_local_pocket(Vector3(-8.1, 0, -16.4)), "town and gate never count as the encounter pocket")
	var full_hp: float = enemy.hp
	check(enemy.take_damage(20, "none", player) == 0.0 and enemy.hp == full_hp, "damage from outside the pocket cannot pull or snipe it")
	# Approach the outside pocket through Chimecross's existing north gate.
	player.global_position = Vector3(-8.1, 0, -14.0)
	check(walk_segment(player, Vector3(-8.1, 0, -18.8)), "native player can walk through the north gate")
	var aim := at + Vector3(1.6, 0, 0)
	var safe := at + Vector3(1.6, 0, -1.4)
	player.global_position = aim
	player.hp = player.max_hp
	player.shield = 0.0
	player.statuses.clear()
	enemy.target = player
	enemy.rule_cd = 0.0
	enemy._physics_process(0.016)
	var origin: Vector3 = enemy.wild_at
	var bearing: Vector2 = enemy.wild_dir
	check(enemy.wild_timer > 1.0 and is_instance_valid(enemy.wild_warning) and enemy.wild_warning.mesh.get_surface_count() > 0, "sneeze opens with a visible warning")
	check(enemy._wild_contains(aim) and not enemy._wild_contains(safe) and not enemy._wild_contains(at - Vector3(1, 0, 0)), "damage fan stops outside its exact front arc")
	check(player.hp == player.max_hp, "no unseen hit before warning expires")
	player.global_position = safe
	enemy._physics_process(0.25)
	check(enemy.wild_at == origin and enemy.wild_dir == bearing, "sidestep does not retarget the warning")
	enemy._physics_process(2.0)
	check(player.hp == player.max_hp and enemy.wild_warning == null, "sidestep avoids real damage on resolution")
	check(enemy.wild_settle > 1.0 and enemy.velocity == Vector3.ZERO, "nose-rub recovery leaves it open")
	player.global_position = aim
	enemy._wild_begin(aim)
	enemy._physics_process(2.0)
	check(player.hp < player.max_hp, "standing in the resolved cone takes damage")
	enemy._wild_begin(aim)
	player.global_position = Vector3(0, 0, -16.4)
	var hp: float = player.hp
	enemy._physics_process(0.016)
	check(enemy.wild_warning == null and not is_instance_valid(enemy.target) and hp == player.hp, "leaving the pocket cancels the pending sneeze")
	player.global_position = aim
	game.flags.talked = true
	var starter_kills: int = game.flags.kills
	enemy.take_damage(5000, "none", player)
	check(not enemy.alive and Items.count(game.flags, "sifted_down") == 1, "real death awards Sifted Down")
	check(game.flags.kills == starter_kills, "optional kill never advances the starter combat objective")
	var recipes: Array = Items.RECIPES.filter(func(row): return row[1] == "millfelt_wrap")
	game.flags.coins = 10
	check(recipes.size() == 1 and game.town.craft(recipes[0]) and Items.count(game.flags, "millfelt_wrap") == 1 and Items.count(game.flags, "sifted_down") == 0 and game.flags.coins == 7, "native forge consumes Sifted Down and three Chimes")
	finish()
