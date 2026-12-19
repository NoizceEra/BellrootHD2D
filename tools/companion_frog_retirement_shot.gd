extends SceneTree
## QA shot: backlog #52 -- the Chimecross square with no frog
## recruits left standing in it; hero walks with Orra (species
## companion) and the Chorling, party of two plus the small voice.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> xvfb-run godot --path . \
##   --script res://tools/companion_frog_retirement_shot.gd -- <out.png>
const Main = preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var args := OS.get_cmdline_user_args()
	if folder.is_empty() or args.is_empty():
		quit(2)
		return
	root.size = Vector2i(1280, 720)
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("frog_retirement_shot.json")
	g.new_game("bellstaff")
	g.started = true
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	g.flags.chests.append("orra_ask_promised")
	g.hud.close_menus()
	var orra: Node = null
	for a in g.allies:
		if a.class_id == "orra":
			orra = a
	g.dungeon._move(orra.home)
	await process_frame
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Vector3(0, 0, 2))
	orra.global_position = Vector3(-1.4, 0, 2.6)
	for i in 150:
		await process_frame
		orra.global_position = Vector3(-1.4, 0, 2.6)
	print("shot party=", g.party_count(), " companion=", g.current_companion().class_id if g.current_companion() else "none", " allies=", g.allies.size())
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	quit(0 if not img.is_empty() and img.save_png(args[0]) == OK else 1)
