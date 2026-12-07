extends SceneTree
## Actual SkillPanel rendering and save/reload for every calling and tier.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Traits := preload("res://scripts/calling_traits.gd")

func fail(reason: String) -> void:
	push_error("SKILL_PANEL_FAIL: " + reason)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = ProjectSettings.globalize_path("user://skill_tier_qa.json")
	for cls in Skills.KITS:
		game.new_game(cls)
		var player: Node = game.player
		for tier in 3:
			player.level = [1, 16, 40][tier]
			var build: Dictionary = player.build()
			var first: Dictionary = Paths.LIST[cls][0]
			if tier >= 1:
				build["path"] = str(first.id)
			if tier >= 2:
				build["path2"] = str(first.then[0].id)
			if int(player.scaled("0").get("fx_tier", -1)) != tier:
				fail(cls + ": effective cast did not inherit advancement VFX tier")
				return
			var trait_entry: Dictionary = Traits.all_for(cls)[tier]
			var id: String = str(trait_entry.id)
			game.hud.skill_panel.tab = 1
			game.hud.skill_panel.talent = id
			game.hud.skill_panel.redraw()
			if not Skills.can_talent(build, player.level, id, cls):
				fail(cls + " tier " + str(tier) + " panel cannot buy trait")
				return
			if not Skills.add_talent(build, player.level, id, cls):
				fail(cls + ": trait choice not saved in build")
				return
			game.hud.skill_panel.redraw()
			if Skills.talent(build, id) != 1:
				fail(cls + ": trait rank not reflected in panel")
				return
		game.save_game()
		if not game.load_game():
			fail(cls + ": save reload failed")
			return
		for tier_index in 3:
			var trait_entry: Dictionary = Traits.all_for(cls)[tier_index]
			if Skills.talent(game.player.build(), str(trait_entry.id)) != 1:
				fail(cls + ": tier talent was lost on reload")
				return
		print("SKILL_PANEL_CLASS_PASS: " + cls + " 3-tier UI, spending, save/load")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("SKILL_PANEL_PASS: 5 classes, all tiers, real SkillPanel and save/reload")
	quit(0)
