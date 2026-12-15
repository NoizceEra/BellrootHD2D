extends SceneTree
const Main := preload("res://main.tscn")
const Enemy := preload("res://scripts/enemy.gd")
const Profiles := preload("res://scripts/chorling_profiles.gd")
const Lite := preload("res://scripts/lite.gd")

var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func verify(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)
	return ok

func walk(point: Vector3) -> bool:
	var deadline := Time.get_ticks_msec() + 6500
	while Time.get_ticks_msec() < deadline:
		var d: Vector3 = point - game.player.global_position
		if Vector2(d.x,d.z).length() < 0.20:
			break
		game.player.forced_input = Vector2(d.x,d.z).normalized()
		await physics_frame
	game.player.forced_input = Vector2.ZERO
	print("WALK ", point, " reached ", game.player.global_position)
	return game.player.global_position.distance_to(point) < 0.45

func journey() -> void:
	var spot: Vector3 = game.chorlings.gloambob.global_position
	if not verify(game.chorling_available("gloambob") and not game.select_chorling("gloambob"), "visible wild and unavailable to summon before befriending"):
		return
	for point in [Vector3(-3.0,0,7.5), Vector3(-7.0,0,11.3), Vector3(-11.4,0,12.1)]:
		if not verify(await walk(point),"walk from the starting square toward Gloambob"):
			return
	if not verify(game.wild_chorling()=="gloambob" and game.nearby_prompt().contains("Gloambob") and game.flags.dew==0,"meet Gloambob southwest of the square without a Dewberry"):
		return
	game.interact()
	verify("gloambob" not in game.flags.chorlings,"without a berry, real interaction does not recruit")
	if not verify(await walk(Vector3(-15.1,0,12.0)) and game.nearby_item().get("id","")=="dew","walk to the existing ripe bush"):
		return
	game.interact()
	if not verify(game.flags.dew==1,"normal interaction gathers one Dewberry"):
		return
	if not verify(await walk(Vector3(-12.0,0,12.0)) and game.nearby_prompt().contains("Offer a Dewberry"),"return and see the normal befriend prompt"):
		return
	game.interact()
	if not verify(game.flags.chorlings.count("gloambob")==1 and game.flags.companion=="gloambob" and game.flags.dew==0,"one Dewberry consumed; Gloambob joins and follows"):
		return
	var pet: Node = game.chorlings.gloambob
	var previous: Vector3 = pet.global_position
	await walk(Vector3(-9.5,0,12.0))
	await create_timer(0.6).timeout
	verify(pet.following() and pet.global_position.distance_to(previous)>0.65 and pet.global_position.distance_to(game.player.global_position)<3.4,"sprite follower moves after the player")
	verify(is_equal_approx(Profiles.bonus(game.flags,"dew_reach"),0.65),"active companion contributes only its named reach bonus")
	if not verify(await walk(Vector3(-13.70,0,12.0)),"reach the outer edge of the existing Dewberry interaction"):
		return
	verify(game.player.global_position.distance_to(Vector3(-16,0,12))>1.9 and game.gloambob_dewglow(7.0) and game.nearby_item().get("id","")=="dew","active Gloambob extends the existing bush's reach, no free material granted")
	verify(game.select_chorling("") and not game.gloambob_dewglow(7.0) and game.nearby_item().is_empty(),"resting withdraws passive and lantern")
	verify(game.select_chorling("gloambob") and game.save_game() and game.load_game() and game.flags.chorlings.count("gloambob")==1 and game.flags.companion=="gloambob" and game.flags.dew==0,"normal reload preserves Gloambob, active selection, and berry count")
	game.hud.open_menu("companions")
	var guide:Node = game.hud.windows
	guide.tab=0
	guide.selected="gloambob"
	guide.redraw()
	var guide_copy:Array = guide.body.find_children("*","Label",true,false).map(func(l):return l.text)
	verify(guide.visible and guide_copy.any(func(t):return "Dewglow" in t) and guide.companion_command.disabled,"tamer shows the field effect, not an unavailable battle command")
	guide.close()
	var cell := 48 if Lite.on() else 96
	for d in range(8):
		var t := Enemy.frame_of("gloambob", d, 4)
		verify(t != null and t.region.position.y == d*cell and t.get_width()==cell,"direction %d resolves to its own walk row at %d px" % [d,cell])

func _run() -> void:
	var f := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if f.is_empty() or not DirAccess.dir_exists_absolute(f):
		quit(2)
		return
	var world := Main.instantiate()
	root.add_child(world)
	await process_frame
	game = world.game
	game.save_path = f.path_join("gloambob.json")
	game.new_game("bow")
	game.started = true
	game.hud.title_screen.visible = false
	game.hud.select_panel.visible = false
	game.hud.pause_menu.visible = false
	game.hud.close_menu_pages()
	if game.world.arrival.locked():
		game.world.arrival.finish()
	game.world.arrival.story_available = false
	paused = false
	await journey()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	game.sfx.music_on = false
	game.sfx.set_process(false)
	for child in world.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream = null
	print("GLOAMBOB_GAME %d checks, %d failures" % [checks,failures])
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
