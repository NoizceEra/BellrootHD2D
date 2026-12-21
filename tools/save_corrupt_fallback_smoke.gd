extends SceneTree
## Save corrupt-fallback depth (Ember-cover QA 2026-12-19): shape-valid
## but semantically hostile saves. save_recovery/m25/depth prove truncated,
## tampered, wrong-type-root and total-loss handling, but Store.valid()
## only proves builds values are dictionaries and gear values are strings.
## A partial/corrupt build ({} or wrong inner types), unknown gear ids, or
## an out-of-range volume therefore loaded "successfully" while stat and
## hotbar reads errored, ability slots came back empty, max_hp lost its
## bonuses -- and re-saving persisted the corruption forever. This smoke
## proves those payloads now load sanitized (defaults backfilled, unknown
## gear dropped to the starting piece, volume clamped), progress fields
## survive, the re-save is clean and reloadable, and a well-formed custom
## build plus unknown future build keys pass through untouched.
## QA 2026-12-21 extension: wrong-kind/swapped/extra-slot gear and
## unknown bag/bank/quest/bell/waystone ids load sanitized too.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/save_corrupt_fallback_smoke.gd
const Main = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SAVE_CORRUPT_FALLBACK_FAIL " + label)
		print("FAIL ", label)

func _write_raw(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(contents)
	file.close()

func _clear(path: String) -> void:
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("save_corrupt_fallback.json")
	var base := {"class": "bellstaff", "level": 5, "xp": 10, "pos": [0.6, 1.8],
		"flags": {"coins": 555}}

	# Baseline: clean minimal save loads; remember its derived stats.
	_clear(g.save_path)
	g.new_game("bellstaff")
	g.started = true
	_write_raw(g.save_path, JSON.stringify(base))
	check(g.load_game(), "clean baseline loads")
	var clean_max_hp: float = g.player.max_hp
	check(not g.player.ability(0).is_empty(), "clean baseline ability slot 0 live")

	# Each hostile payload is Store-valid (that is the gap) and must load
	# sanitized: progress applied, stats/hotbar whole, re-save clean.
	var hostile := {}
	var c: Dictionary
	c = base.duplicate(true); c["builds"] = {"bellstaff": {}}
	hostile["empty build dict"] = c
	c = base.duplicate(true)
	c["builds"] = {"bellstaff": {"loadout": [1, 2, 3, 4, 5, 6], "attrs": "x",
		"talents": [], "ranks": "y", "learned": "z", "mods": 7}}
	hostile["build inner wrong types"] = c
	c = base.duplicate(true)
	c["builds"] = {"bellstaff": {"loadout": ["bogus_skill", "0", "1", "2", "", ""],
		"attrs": {}, "talents": {}, "ranks": {}, "learned": [], "mods": {}}}
	hostile["loadout unknown skill id"] = c
	c = base.duplicate(true)
	c["flags"]["gear"] = {"weapon": "bogus_item_xyz", "armour": "bogus_item_xyz",
		"charm": "bogus_item_xyz"}
	hostile["unknown gear ids"] = c
	for name in hostile:
		_clear(g.save_path)
		g.new_game("bellstaff")
		g.started = true
		g.flags.coins = 4242
		var payload: Dictionary = hostile[name]
		check(Store.valid(payload), name + ": payload is store-valid (the gap)")
		_write_raw(g.save_path, JSON.stringify(payload))
		check(g.load_game(), name + ": Continue loads")
		check(int(g.flags.coins) == 555 and g.player.level == 5,
			name + ": progress fields applied, not refused")
		check(g.player.max_hp == clean_max_hp, name + ": max_hp matches clean load")
		var live_slot := false
		for slot in 6:
			if not g.player.ability(slot).is_empty():
				live_slot = true
		check(live_slot, name + ": hotbar has a live ability")
		for slot in g.flags.gear:
			check(Items.ITEMS.has(g.flags.gear[slot]),
				name + ": gear slot " + str(slot) + " holds a known item")
		check(g.save_game(), name + ": sanitized journey re-saves")
		var stored: Dictionary = Store.read(g.save_path)
		var stored_build: Dictionary = stored.get("builds", {}).get("bellstaff", {})
		check(stored_build.get("talents") is Dictionary
			and stored_build.get("ranks") is Dictionary
			and stored_build.get("attrs") is Dictionary
			and stored_build.get("mods") is Dictionary
			and stored_build.get("learned") is Array,
			name + ": re-saved build fields are well-formed")
		check((stored_build.get("loadout", []) as Array).all(
			func(id): return id is String),
			name + ": re-saved loadout is all strings")
		g.flags.coins = 1
		check(g.load_game() and int(g.flags.coins) == 555,
			name + ": re-saved checkpoint reloads")

	# Unknown / wrong-kind ids (QA 2026-12-21): existence-only gear checks
	# let a potion in the weapon slot, swapped weapon/armour, and invented
	# duplicate slots through to unguarded .stats/.type reads and invisible
	# bonus stacking; unknown bag/bank/quest/bell/waystone ids persisted or
	# crashed the journal. All payloads are Store-valid and must load
	# sanitized with known progress preserved exactly.
	c = base.duplicate(true)
	c["flags"]["gear"] = {"weapon": "potion_red", "armour": "bark",
		"charm": "potion_blue"}
	c["flags"]["bag"] = {"potion_red": 3, "bogus_item_xyz": 7}
	c["flags"]["bank"] = {"potion_blue": 2, "bogus_item_xyz": 4}
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "wrong-kind gear: payload is store-valid (the gap)")
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "wrong-kind gear loads")
	check(g.player.max_hp == clean_max_hp, "wrong-kind gear: max_hp matches clean load")
	check(Items.ITEMS[g.flags.gear.weapon].slot == "weapon"
		and Items.ITEMS[g.flags.gear.armour].slot == "armour",
		"wrong-kind gear replaced by slot-correct pieces")
	check(not g.flags.gear.has("charm"), "wrong-kind charm slot dropped")
	check(int(g.flags.bag.get("potion_red", 0)) == 3
		and not g.flags.bag.has("bogus_item_xyz"),
		"unknown bag id pruned, known count preserved")
	check(int(g.flags.bank.get("potion_blue", 0)) == 2
		and not g.flags.bank.has("bogus_item_xyz"),
		"unknown bank id pruned, known count preserved")
	check(not Items.equip(g.flags, "bogus_item_xyz"),
		"equip refuses unknown id even with a bag entry")
	check(not g.town.use("bogus_item_xyz"), "use refuses unknown id")
	check(Items.compare(g.flags, "bogus_item_xyz").is_empty(),
		"compare refuses unknown id")

	c = base.duplicate(true)
	c["flags"]["gear"] = {"weapon": "a_light0", "armour": "w_staff0",
		"bogus1": "charm_2", "bogus2": "charm_2", "charm": "charm_2"}
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "swapped/extra gear: payload is store-valid (the gap)")
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "swapped/extra gear loads")
	check(Items.ITEMS[g.flags.gear.weapon].slot == "weapon"
		and Items.ITEMS[g.flags.gear.armour].slot == "armour",
		"swapped weapon/armour replaced by slot-correct pieces")
	check(not g.flags.gear.has("bogus1") and not g.flags.gear.has("bogus2")
		and g.flags.gear.get("charm", "") == "charm_2",
		"invented duplicate slots dropped, real charm kept")
	check(g.player.weapon() == "staff" and g.player.armour() == "light",
		"weapon/armour types read clean after sanitize")

	c = base.duplicate(true)
	c["flags"]["quests"] = {"cg_watch": {"n": 1, "done": false},
		"bogus_quest_xyz": {"n": 2, "done": false},
		"bounty": {"n": 0, "done": false}}
	c["flags"]["bells_restored"] = ["fogwarden", "bogus_bell_xyz", "fogwarden"]
	c["waystones"] = ["Bogus Stone", "Rimeshelf", "Rimeshelf"]
	c["party"] = ["bogus_species_xyz", "bogus_species_xyz"]
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "unknown quest/bell/waystone: payload is store-valid (the gap)")
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "unknown quest/bell/waystone loads")
	check(g.flags.quests.has("cg_watch") and g.flags.quests.has("bounty")
		and not g.flags.quests.has("bogus_quest_xyz"),
		"unknown quest pruned, known + bounty kept")
	check(g.town.active_quests().all(func(q): return q == "bounty" or Items.QUESTS.has(q)),
		"active quests all dereferenceable (journal-safe)")
	check(g.flags.bells_restored == ["fogwarden"],
		"unknown/duplicate bells pruned, known bell kept")
	check(g.waystones == ["Chimecross", "Rimeshelf"],
		"waystones normalized: known only, deduped, Chimecross attuned")
	check(g.ferry_fee("Bogus Stone") == 10, "ferry_fee guards unknown stone")
	check(g.save_game(), "sanitized unknown-id journey re-saves")
	var stored2: Dictionary = Store.read(g.save_path)
	check(not stored2.flags.bag.has("bogus_item_xyz")
		and not stored2.flags.quests.has("bogus_quest_xyz")
		and stored2.waystones == ["Chimecross", "Rimeshelf"],
		"re-save carries no unknown ids")

	# Out-of-range volume: valid per store (>= 0), must clamp, not amplify.
	_clear(g.save_path)
	g.new_game("bellstaff")
	g.started = true
	c = base.duplicate(true)
	c["options"] = {"volume": 999.0}
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "volume 999 loads")
	check(g.sfx.volume <= 1.0, "volume clamped to <= 1")

	# Well-formed custom build + unknown future build key: untouched.
	_clear(g.save_path)
	g.new_game("bellstaff")
	g.started = true
	c = base.duplicate(true)
	c["builds"] = {"bellstaff": {"loadout": ["1", "0", "2", "3", "", ""],
		"attrs": {"vigor": 2}, "talents": {"vigor": 1}, "ranks": {"0": 2},
		"learned": [], "mods": {}, "future_build_key": {"x": 1}}}
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "custom build loads")
	check(g.player.build().loadout[0] == "1", "custom loadout preserved")
	check(int(g.player.build().attrs.get("vigor", 0)) == 2, "custom attrs preserved")
	check(int(g.player.build().talents.get("vigor", 0)) == 1, "custom talents preserved")
	check(int(g.player.build().ranks.get("0", 0)) == 2, "custom ranks preserved")
	check(g.save_game(), "custom build re-saves")
	var kept: Dictionary = Store.read(g.save_path).builds.bellstaff
	check(int(kept.future_build_key.x) == 1, "unknown future build key preserved")
	check(int(kept.ranks.get("0", 0)) == 2 and kept.loadout[0] == "1",
		"custom build survives re-save")

	_clear(g.save_path)
	print("save corrupt fallback smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
