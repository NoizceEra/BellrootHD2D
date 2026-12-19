extends SceneTree
## QA shot: Vega the Starwright waiting east of the Cloudgrove
## archive roost after her ask-to-walk (backlog #51), walk-with prompt showing.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> xvfb-run godot --path . \
##   --script res://tools/companion_vega_shot.gd -- <out.png>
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
	g.save_path = folder.path_join("companion_vega_shot.json")
	g.new_game("bellstaff")
	g.started = true
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	g.flags.chests.append("cloudgrove_owl_wayfinder_ask")
	g.hud.close_menus()
	var vega: Node = null
	for a in g.allies:
		if a.class_id == "vega":
			vega = a
	g.dungeon._move(vega.home + Vector3(1.1, 0, 0.9))
	for i in 150:
		await process_frame
	print("shot prompt=[", g.nearby_prompt(), "] vega_visible=", vega.visible)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	quit(0 if not img.is_empty() and img.save_png(args[0]) == OK else 1)
