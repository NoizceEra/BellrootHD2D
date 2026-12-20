extends SceneTree
## QA shot: Rook the Tunneller waiting by the Reading Hall after the
## leaf is put back (backlog #48), walk-with prompt showing.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> xvfb-run godot --path . \
##   --script res://tools/companion_rook_shot.gd -- <out.png>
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
	g.save_path = folder.path_join("companion_rook_shot.json")
	g.new_game("bellstaff")
	g.started = true
	g.flags["lebellia_intro_seen"] = true
	g.flags.chests.append("lebellia_rook_met")
	g.hud.close_menus()
	var rook: Node = null
	for a in g.allies:
		if a.class_id == "rook":
			rook = a
	g.dungeon._move(rook.home + Vector3(1.1, 0, 0.9))
	for i in 150:
		await process_frame
	print("shot prompt=[", g.nearby_prompt(), "] rook_visible=", rook.visible)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	quit(0 if not img.is_empty() and img.save_png(args[0]) == OK else 1)
