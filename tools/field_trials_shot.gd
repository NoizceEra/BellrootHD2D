extends SceneTree
## Pictures of the field-activity markers, with the touch controls on.
## Not headless: BELLROOT_QA_SAVE_ROOT=<scratch> godot --path . --resolution 1280x720 --script res://tools/field_trials_shot.gd -- --out=<folder>
const Main := preload("res://main.tscn")
const L := preload("res://scripts/chapter_legwork.gd")

var g
var out := ""

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("SHOT ", name)

func _run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("shot.json")
	g.new_game("bellstaff")
	g.started = true
	g.hud.close_menus()
	g.options.touch = "on"
	g.apply_options()
	g.flags.talked = true
	g.flags.done = true
	# In story order: the trail, the turning ropes, then the watch.
	for id in L.CHAPTER_ONE:
		var activity: Dictionary = L.ACTIVITIES[id]
		var at: Vector3 = activity.clue.at if activity.has("clue") else activity.spots[0].at
		g.dungeon._move(at + Vector3(0.9, 0, 1.0))
		L.refresh(g)
		await _frames(150)
		g.hud.dialog_panel.hide()
		await _frames(5)
		await _save(id)
		if L.kind(id) == "weave":
			g.dungeon._move(activity.spots[0].at + Vector3(0.9, 0, 1.0))
			await _frames(30)
			L.interact(g)
			await _frames(60)
			await _save(id + "_turned")
		for i in activity.spots.size():
			g.flags.chests.append(L.key(id, i))
		g.flags.chests.append(activity.done)
	var show := Node3D.new()
	g.world.add_child(show)
	var kinds := ["note", "puzzle", "weave", "weave", "trail", "hold", ""]
	for i in kinds.size():
		L.Markers.build(show, g.HOME + Vector3(-7.5 + i * 2.5, 0, 3), kinds[i], i != 3)
	g.dungeon._move(g.HOME + Vector3(0, 0, 5.5))
	await _frames(150)
	await _save("all_markers")
	quit()
