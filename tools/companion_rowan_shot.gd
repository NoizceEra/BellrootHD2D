extends SceneTree
## QA shot: Rowan the Road Scout waiting on the east road after
## goodbye and hello (#43), walk-with prompt showing.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> xvfb-run godot --path . \
##   --script res://tools/companion_rowan_shot.gd -- <out.png> --qa-underroot-charter --qa-underroot-routes --qa-great-plains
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
	g.save_path = folder.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	# Reaching Rowan means every arrival film already played.
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	g.flags.chests.append("plains_rowan_companion_seen")
	g.hud.close_menus()
	var rowan: Node = null
	for a in g.allies:
		if a.class_id == "rowan":
			rowan = a
	g.world.region_stream.registry.enable_underroot_preview()
	g.dungeon._move(rowan.home + Vector3(1.1, 0, 0.9))
	for i in 300:
		await process_frame
	print("shot prompt=[", g.nearby_prompt(), "] rowan_visible=", rowan.visible)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	quit(0 if not img.is_empty() and img.save_png(args[0]) == OK else 1)
