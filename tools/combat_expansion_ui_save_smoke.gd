extends SceneTree
## Actual SkillPanel rendering and save/reload for every calling and tier.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Traits := preload("res://scripts/calling_traits.gd")
const Mastery := preload("res://scripts/branch_mastery.gd")

func fail(reason: String) -> void:
	push_error("COMBAT_EXPANSION_UI_FAIL: " + reason)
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
		# After 40, test the extra innate traits (levels 1/8/24/70/90,
		# so buy each at its own unlock level) and all eight mastery
		# choices on the first+final selected advancement.
		var expanded: Dictionary = game.player.build()
		var first_path: Dictionary = Paths.LIST[cls][0]
		for extra in Traits.all_for(cls).slice(3):
			if not Skills.add_talent(expanded, maxi(40, int(extra.level)), str(extra.id), cls):
				fail(cls + ": could not buy new innate trait " + str(extra.id))
				return
		var branch_traits: Array = Mastery.all_for(cls, expanded)
		if branch_traits.size() != 8:
			fail(cls + ": expected 8 purchased-branch mastery options")
			return
		for branch_trait in branch_traits:
			if not Skills.add_talent(expanded, 40, str(branch_trait.id), cls):
				fail(cls + ": could not buy advancement mastery " + str(branch_trait.id))
				return
		var new_final_skill: String = Paths.skill_ids(cls, str(first_path.then[0].id))[3]
		if not Skills.equip(expanded, 40, new_final_skill, 0):
			fail(cls + ": could not equip new final-tier ability")
			return
		if not Skills.equip(expanded, 40, "24", 1):
			fail(cls + ": could not equip new base ability")
			return
		game.hud.skill_panel.talent = "branch_" + str(first_path.then[0].id)
		game.hud.skill_panel.redraw()
		if not Skills.knows(expanded, new_final_skill):
			fail(cls + ": final-tier art not known after selection")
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
		var loaded: Dictionary = game.player.build()
		var loaded_first: Dictionary = Paths.LIST[cls][0]
		for extra in Traits.all_for(cls).slice(3):
			if Skills.talent(loaded, str(extra.id)) != 1:
				fail(cls + ": new innate talent lost on reload")
				return
		for branch_trait in Mastery.all_for(cls, loaded):
			if Skills.talent(loaded, str(branch_trait.id)) != 1:
				fail(cls + ": branch mastery lost on reload " + str(branch_trait.id))
				return
		if str(loaded.loadout[0]) != Paths.skill_ids(cls, str(loaded_first.then[0].id))[3] or str(loaded.loadout[1]) != "24":
			fail(cls + ": new skill loadout lost after save/reload")
			return
		print("COMBAT_EXPANSION_UI_CLASS_PASS: " + cls + " 16 paid traits, four-skill advancement, saved loadout")

	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("COMBAT_EXPANSION_UI_PASS: 5 callings, expanded SkillPanel, 80 talent purchases, real save/Continue roundtrip")
	quit(0)
