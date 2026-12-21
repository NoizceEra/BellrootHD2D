extends SceneTree
## Runs a real equipped Squall on a stationary target and checks scope and cleanup.
## Optional: --write-movie <path>.avi --fixed-fps 30 for a short rendered take.

const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Lite := preload("res://scripts/lite.gd")

func _initialize() -> void:
	call_deferred("_run")

func _frames(count: int) -> void:
	for i in count:
		await process_frame

var failures := 0

func _check(ok: bool, reason: String) -> bool:
	if not ok:
		failures += 1
		push_error("SQUALL_FAIL: " + reason)
	return ok

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var winter := "--stillwinter" in OS.get_cmdline_user_args()
	var skill_name := "Stillwinter" if winter else "Squall"
	if not _check(DirAccess.dir_exists_absolute(dir), "Set BELLROOT_QA_SAVE_ROOT to scratch"):
		quit(1)
		return
	seed(838)
	root.size = Vector2i(1280, 720)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await _frames(4)
	var game: Node = world.game
	game.save_path = dir.path_join("field_qa_" + skill_name + ".json")
	game.new_game("windhook")
	var player: Node3D = game.player
	var hud: Node = game.hud
	game.options.shake = false
	game.options.music = false
	game.apply_options()
	hud.close_overlays()
	hud.banner_time = 0.0
	player.level = 40 if winter else 3
	player.refresh_stats()
	var build: Dictionary = player.build()
	if winter:
		build.path = "galebinder"
		build.path2 = "frostweaver"
		build.granted = Paths.earned_skills("windhook", build)
	if not _check(Skills.equip(build, player.level, Paths.skill_id("windhook", "frostweaver") if winter else "4", 0), "Equipped " + skill_name):
		quit(1)
		return
	hud.rebuild_hotbar()
	var pool: Array = game.enemies.filter(func(e): return e.kind == "snarl")
	for e in game.enemies:
		e.set_physics_process(false)
	var target: Node3D = pool[0]
	var outside: Node3D = pool[1]
	var witness: Node3D = pool[2]
	var at: Vector3 = target.global_position
	player.global_position = at + Vector3(-1.95, 0, 0.62)
	world.camera.position += player.global_position - game.HOME
	outside.global_position = at + Vector3(6.1 if winter else 4.3, 0, 0.2)
	witness.global_position = at + Vector3(1.4, 0, 1.1)
	var fixture_hp := 2000.0
	for foe in [target, witness, outside]:
		foe.max_hp = fixture_hp
		foe.hp = fixture_hp
	game.target = target
	await _frames(12)
	hud.banner_time = 0.0
	var weather_before: String = world.weather_now
	var spec: Dictionary = player.ability(0)
	if not _check(spec.name == skill_name and spec.ticks == (5 if winter else 4) and game.cast_slot(0), "Real hotbar cast succeeds"):
		quit(1)
		return
	var fx: Node3D = get_first_node_in_group("bellroot_squalls")
	if not _check(fx != null and fx.deep_winter == winter and fx.global_position.is_equal_approx(at) and is_equal_approx(fx.radius, spec.radius), "Target and damage radius match the field") or not _check(fx.cuttings.size() == (43 if Lite.on() else 94), "Bounded fleck count for profile"):
		quit(1)
		return
	if not _check(is_equal_approx(target.hp, fixture_hp) and is_equal_approx(witness.hp, fixture_hp), "No damage during initial tell"):
		quit(1)
		return
	var tick_hp: Array[float] = []
	for i in (79 if winter else 63):
		await process_frame
		if tick_hp.size() < fx.wave_count:
			tick_hp.append(target.hp)
		if i == 28 and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir.path_join("Bellroot_" + skill_name + ".png"))
	var prior := fixture_hp
	var correct_ticks: bool = tick_hp.size() == spec.ticks
	for hp in tick_hp:
		correct_ticks = correct_ticks and hp < prior
		prior = hp
	if not _check(correct_ticks, "Expected damage ticks: %s" % str(tick_hp)) or not _check(witness.hp < fixture_hp and witness.has_status("freeze" if winter else "slow") and is_equal_approx(outside.hp, fixture_hp), "Inside foe has the right status; outside foe untouched"):
		quit(1)
		return
	await _frames(25)
	if not _check(not is_instance_valid(fx) and world.weather_now == weather_before, "Visual cleans itself up and regional weather is unchanged"):
		quit(1)
		return
	print("WINTER_FIELD_PASS ", skill_name, " lite=", Lite.on(), " tick_hp=", tick_hp, " weather=", weather_before)
	quit(0)
