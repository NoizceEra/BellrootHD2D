extends SceneTree
## Native visual review of the Willowmere expansion waves (Lilygate Row, Lantern Quay,
## Dewfall Garden). Uses a fresh QA save file; never opens an existing character save.
## Run without --headless:  godot --path . --resolution 1280x720 --script res://tools/willowmere_waves_preview.gd
const Main := preload("res://main.tscn")
const Willow := preload("res://scripts/willowmere.gd")
const Fen := preload("res://scripts/willowmere_fen.gd")
const Row := preload("res://scripts/willowmere_row.gd")
const Quay := preload("res://scripts/willowmere_quay.gd")
const Garden := preload("res://scripts/willowmere_garden.gd")
const Sedge := preload("res://scripts/willowmere_sedge.gd")
const Grade := preload("res://scripts/visual_grade.gd")
const Marsh := preload("res://scripts/willowmere_marsh.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Lite := preload("res://scripts/lite.gd")
const OUT := "res://build/qa/willowmere_waves"
var world: Node
var saved := 0
var failed := 0
func _initialize() -> void:
	call_deferred("_run")
func _cam(pos: Vector3, target: Vector3, fov: float) -> void:
	world.camera.position = pos
	world.camera.look_at(target)
	world.camera.fov = fov
func _shot(name: String) -> void:
	for i in 3:
		await process_frame
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var rc := img.save_png(ProjectSettings.globalize_path(OUT) + "/" + name + ".png")
	if rc == OK:
		saved += 1
	else:
		failed += 1
	print("SHOT ", name, " rc=", rc, " ", img.get_width(), "x", img.get_height())
func _run() -> void:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached = 0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	world = Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path = qa.path_join("waves_preview.json")
	game.new_game("bellstaff")
	game.started = true
	game.hud.title_screen.visible = false
	game.hud.select_panel.visible = false
	game.hud.pause_menu.visible = false
	game.hud.close_menu_pages()
	game.hud.hide()
	paused = false
	game.player.level = 12
	game.player.refresh_stats()
	# ---- Reedgate region: overview, Lilygate Row, Dewfall Garden ----
	game.dungeon._move(Willow.landing())
	await process_frame
	world.set_process(false)
	game.set_process(false)
	game.player.set_physics_process(false)
	world.camera.attributes = null
	# Snap the Willowmere swamp fog palette and grade (normally blended over 1.5 s).
	world.set_atmosphere("fog", true)
	Grade.apply(world.env, "Willowmere", false, 20.0)
	_cam(Willow.CENTRE + Vector3(0, 56, 32), Willow.CENTRE + Vector3(0, 0.8, -1), 42.0)
	await _shot("01-reedgate-overview")
	game.dungeon._move(Row.BASE + Vector3(7.0, 0, 0.4))
	_cam(Row.BASE + Vector3(0, 14.5, 19.0), Row.BASE + Vector3(0, 1.0, -3.0), 42.0)
	await _shot("02-lilygate-row")
	_cam(Row.BASE + Vector3(-9.4, 5.2, 8.6), Row.BASE + Vector3(-3.6, 1.5, -6.0), 46.0)
	await _shot("03-lilygate-row-cottages")
	game.dungeon._move(Rooms.entry_spot(Row.REED) + Vector3(0, 0, -1.2))
	_cam(Rooms.centre(Row.REED) + Vector3(0, 5.0, 7.8), Rooms.centre(Row.REED) + Vector3(0, 0.9, -1.8), 48.0)
	await _shot("04-reedsmith-cottage-interior")
	game.dungeon._move(Garden.BASE + Vector3(-4.0, 0, 1.0))
	_cam(Garden.BASE + Vector3(0, 15.5, 18.0), Garden.BASE + Vector3(0, 1.0, -2.6), 42.0)
	await _shot("05-dewfall-garden")
	_cam(Garden.BASE + Vector3(-6.4, 4.8, 5.4), Garden.BASE + Vector3(0.2, 1.2, -7.6), 46.0)
	await _shot("06-dewfall-garden-shrine")
	# ---- Fen region: overview, Lantern Quay, Quay hut ----
	game.dungeon._move(Fen.landing())
	_cam(Fen.CENTRE + Vector3(0, 50, 48), Fen.CENTRE + Vector3(0, 0.8, 3.0), 42.0)
	await _shot("07-lilyglass-fen-and-quay")
	game.dungeon._move(Quay.QUAY + Vector3(-1.0, 0, 2.6))
	_cam(Quay.QUAY + Vector3(0, 15.5, 22.5), Quay.QUAY + Vector3(0, 0.6, 2.2), 44.0)
	await _shot("08-lantern-quay")
	_cam(Quay.QUAY + Vector3(2.6, 5.0, 7.0), Quay.QUAY + Vector3(-4.2, 1.4, 0.8), 46.0)
	await _shot("09-lantern-quay-hut")
	game.dungeon._move(Rooms.entry_spot(Quay.HUT) + Vector3(0, 0, -1.2))
	_cam(Rooms.centre(Quay.HUT) + Vector3(0, 5.0, 7.8), Rooms.centre(Quay.HUT) + Vector3(0, 0.9, -1.8), 48.0)
	await _shot("10-quay-hut-interior")
	# ---- Sedgewater Gardens seed kiosk (wave 4) ----
	game.dungeon._move(Sedge.BASE + Vector3(3.0, 0, 1.4))
	_cam(Sedge.BASE + Vector3(0, 13.5, 19.5), Sedge.BASE + Vector3(0.4, 0.9, -3.4), 42.0)
	await _shot("11-sedgewater-kiosk")
	_cam(Sedge.BASE + Vector3(4.6, 4.6, 7.6), Sedge.BASE + Vector3(0.2, 1.5, -5.4), 46.0)
	await _shot("12-sedgewater-kiosk-close")
	game.dungeon._move(Rooms.entry_spot(Sedge.KIOSK) + Vector3(0, 0, -1.2))
	_cam(Rooms.centre(Sedge.KIOSK) + Vector3(0, 5.0, 7.8), Rooms.centre(Sedge.KIOSK) + Vector3(0, 0.9, -1.8), 48.0)
	await _shot("13-sedgewater-kiosk-interior")
	# ---- Swamp ambience (wave 5): waterline views of marsh flora, mist and fireflies ----
	game.dungeon._move(Willow.CENTRE + Vector3(6, 0, 6))
	_cam(Willow.CENTRE + Vector3(24, 5.2, 21), Willow.CENTRE + Vector3(-2, 0.9, -5), 50.0)
	await _shot("14-reedgate-waterline")
	game.dungeon._move(Fen.CENTRE + Vector3(0, 0, 6))
	_cam(Fen.CENTRE + Vector3(2.5, 6.2, 22.5), Fen.CENTRE + Vector3(-1, 0.6, -14), 52.0)
	await _shot("15-fen-waterline")
	_cam(Vector3(-43, 22.0, -113), Vector3(-46, 0.6, -141), 44.0)
	await _shot("16-fen-annex-swamp")
	# ---- Wave 6: Moonreed Pools, Shellsong Marsh and Tideglass Grove ----
	game.dungeon._move(Fen.CENTRE + Vector3(35, 0, -5))
	_cam(Marsh.MOON + Vector3(7.6, 9.2, 10.4), Marsh.MOON + Vector3(0, 0.9, -0.4), 46.0)
	await _shot("17-moonreed-pools")
	_cam(Marsh.SHELL + Vector3(-8.4, 8.6, 10.4), Marsh.SHELL + Vector3(0, 1.0, -0.3), 46.0)
	await _shot("18-shellsong-marsh")
	_cam(Marsh.TIDE + Vector3(8.4, 8.4, 10.0), Marsh.TIDE + Vector3(0, 0.8, -0.4), 46.0)
	await _shot("19-tideglass-grove")
	_cam(Marsh.MOON + Vector3(-1.2, 2.4, 5.6), Marsh.MOON + Vector3(0, 1.2, 0), 48.0)
	await _shot("20-moonreed-basin-close")
	_cam(Vector3(-47, 30.0, -113), Vector3(-46, 0.5, -141), 44.0)
	await _shot("21-marsh-annex-overview")
	# ---- Wave 8 polish: Reedgate lane garlands, island dressing, interior clutter ----
	game.dungeon._move(Willow.CENTRE + Vector3(0, 0, 4))
	_cam(Willow.CENTRE + Vector3(0, 2.2, 8.5), Willow.CENTRE + Vector3(0, 2.0, -5), 56.0)
	await _shot("22-reedgate-garlands")
	print("WILLOWMERE_WAVES_PREVIEW saved=", saved, " failed=", failed)
	world.queue_free()
	await process_frame
	quit(0 if failed == 0 else 1)
