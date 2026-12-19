extends SceneTree
## QA shot: Marl the Springkeeper waiting east of the Rootside
## Refuge hearth after her ask-to-walk promise (backlog #50), walk-with prompt showing.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> xvfb-run godot --path . \
##   --script res://tools/companion_marl_shot.gd -- <out.png>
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
	g.save_path = folder.path_join("companion_marl_shot.json")
	g.new_game("bellstaff")
	g.started = true
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	g.flags.chests.append("rootside_marl_ask_promised")
	g.hud.close_menus()
	var marl: Node = null
	for a in g.allies:
		if a.class_id == "marl":
			marl = a
	g.dungeon._move(marl.home + Vector3(1.1, 0, 0.9))
	for i in 150:
		await process_frame
	print("shot prompt=[", g.nearby_prompt(), "] marl_visible=", marl.visible)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	quit(0 if not img.is_empty() and img.save_png(args[0]) == OK else 1)
