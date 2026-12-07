extends SceneTree
## In-engine proof of the actual new tier-talent UI (no external art).
const Paths := preload("res://scripts/paths.gd")
const Skills := preload("res://scripts/skills.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = ProjectSettings.globalize_path("user://bellroot_talent_preview_qa.json")
	game.new_game("bellstaff")
	var player: Node = game.player
	player.level = 40
	var build: Dictionary = player.build()
	var p1: Dictionary = Paths.LIST["bellstaff"][0]
	build["path"] = str(p1.id)
	build["path2"] = str(p1.then[0].id)
	for id in ["lumi_echo", "lumi_circle", "lumi_finale"]:
		build.talents[id] = 1
	game.hud.skill_panel.tab = 1
	game.hud.skill_panel.talent = "lumi_finale"
	game.hud.skill_panel.open()
	for i in 28:
		await process_frame
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty() or img.save_png("D:/tmp/bellroot_talent_tier_ui.png") != OK:
		push_error("SKILL_TALENT_CAPTURE_FAIL")
		quit(1)
		return
	var path: String = game.save_path
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	print("SKILL_TALENT_CAPTURE_PASS: real level-40 Talent page with three calling traits")
	quit(0)
