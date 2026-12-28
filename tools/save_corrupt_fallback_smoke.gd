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
## QA 2026-12-21 numeric extension: whole-but-huge magnitudes (1e20)
## are Store-valid yet int() wraps them to INT64_MIN -- negative
## counters that can never re-save; pos 1e30 strands the player in
## the void. Magnitudes clamp at load, pos wakes at HOME.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/save_corrupt_fallback_smoke.gd
const Main = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Items = preload("res://scripts/items.gd")
const Skills = preload("res://scripts/skills.gd")
const Paths = preload("res://scripts/paths.gd")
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

	# Shape-valid numeric skill IDs can hide an unknown origin, a second
	# separator, or an out-of-catalog index. Continue must never hand those
	# IDs to the HUD/casting code. Keep real learned slots, rest of the
	# saved build and unrelated progress; heal just the bad slots.
	c = base.duplicate(true)
	c["level"] = 20
	c.flags["bag"] = {"potion_red": 3}
	c.flags["chests"] = ["qa_wave8_kept"]
	c["builds"] = {"bellstaff": {"loadout": ["ghost:0", "bellstaff:1:2", "2", "999", "bellstaff:51", "bow:0"],
		"attrs": {"spirit": 24}, "talents": {}, "ranks": {"2": 2},
		"learned": ["bow:0"], "mods": {"2": "wide"}, "future_build_key": {"x": 2}}}
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "malformed numeric skill IDs: store-valid input")
	_write_raw(g.save_path, JSON.stringify(c))
	g.hud.continue_button.pressed.emit()
	check(g.flags.coins == 555 and g.player.level == 20 and int(g.flags.bag.potion_red) == 3
		and g.flags.chests == ["qa_wave8_kept"], "actual Continue retains unrelated progress")
	var recovered: Dictionary = g.player.build()
	check(recovered.loadout == ["0", "1", "2", "3", "", "bow:0"], "only malformed hotbar IDs replaced")
	check(recovered.learned == ["bow:0"] and int(recovered.ranks["2"]) == 2
		and recovered.mods["2"] == "wide" and int(recovered.future_build_key.x) == 2, "valid build fields and future key preserved")
	for i in [0, 1, 2, 3, 5]:
		check(not g.player.ability(i).is_empty(), "repair leaves ability slot %d usable" % i)
	check(g.player.ability(4).is_empty(), "invalid optional slot stays empty")
	check(g.save_game(), "repaired hotbar re-saves")
	var sanitized: Dictionary = Store.read(g.save_path)
	check(sanitized.builds.bellstaff.loadout == ["0", "1", "2", "3", "", "bow:0"], "durable repaired loadout")
	check(g.load_game() and g.player.build().loadout == sanitized.builds.bellstaff.loadout, "repaired checkpoint reloads")

	# Explicit null is distinct from absence. Old saves without a grant
	# array rely on earned path IDs; a null grant must behave identically,
	# allowing the next legitimate advancement to append its grants.
	c = base.duplicate(true)
	c["level"] = 40
	c["builds"] = {"bellstaff": {"loadout": ["0", "1", "2", "3", "bellstaff:6", ""],
		"attrs": {"spirit": 45}, "talents": {}, "ranks": {}, "learned": [], "mods": {},
		"path": "choirsage", "granted": null, "future_build_key": {"x": 3}}}
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "null grant record: store-valid input")
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "legacy grant Continue loads")
	check(not g.player.build().has("granted") and Skills.knows(g.player.build(), "bellstaff:6")
		and not g.player.ability(4).is_empty(), "null grant normalized, earned first path usable")
	check(Paths.meets("bellstaff", g.player.build(), g.player.level, "seraph_cantor"), "second path is legitimately eligible")
	check(g.change_build(func(): return Paths.take("bellstaff", g.player.build(), g.player.level, "seraph_cantor")), "real build-change transaction chooses earned advancement")
	check(g.player.build().get("granted") is Array and "bellstaff:9" in g.player.build().granted,
		"new grants append to a usable array")
	check(g.save_game(), "repaired advancement saves")
	check(g.load_game() and g.player.build().get("path2") == "seraph_cantor"
		and Skills.knows(g.player.build(), "bellstaff:9") and int(g.player.build().future_build_key.x) == 3,
		"earned advancement and future metadata survive reload")

	# Numeric magnitudes (QA 2026-12-21): 1e20 is whole, so Store-valid,
	# but int(1e20) == INT64_MIN. Every counter/count/xp must clamp to
	# its cap (never negative), roster level to LEVEL_CAP, build attrs
	# to 10000, and a 1e30 pos must wake at HOME -- then re-save clean.
	c = base.duplicate(true)
	c["xp"] = 1e20
	c["pos"] = [1e30, -1e30]
	c["flags"] = {"coins": 1e20, "bounty": 1e20, "kills": 1e20,
		"bag": {"potion_red": 1e20, "potion_blue": 3},
		"bank": {"potion_red": 1e20}, "bank_chimes": 1e20,
		"mastery": {"bellstaff": 1e20}, "dungeons": {"siltvault": 1e20},
		"quests": {"cg_watch": {"n": 1e20, "done": false}},
		"murmurs": [0, 0, 99, 1e20], "sluices": ["north", "north", "bogus"], "regional_resonance": {"chimecross": 1e20},
		"roster": [{"class": "bow", "level": 1e20, "xp": 1e20,
			"build": {}, "mastery": {"bow": 1e20},
			"weapon": "w_bow0", "armour": "a_light0"}]}
	c["builds"] = {"bellstaff": {"loadout": ["0", "1", "2", "3", "", ""],
		"attrs": {"vigor": 1e20}, "talents": {}, "ranks": {"0": 1e20},
		"learned": [], "mods": {}, "path2": 123, "granted": 5}}
	c["options"] = {"ui": 1e6}
	_clear(g.save_path); g.new_game("bellstaff"); g.started = true
	check(Store.valid(c), "huge magnitudes: payload is store-valid (the gap)")
	_write_raw(g.save_path, JSON.stringify(c))
	check(g.load_game(), "huge magnitudes load")
	check(g.flags.coins == 1_000_000_000 and g.flags.bounty == 1_000_000_000
		and g.flags.kills == 1_000_000_000,
		"counters clamp to cap, never INT64_MIN")
	check(g.player.xp == 1_000_000, "xp clamps to XP cap")
	check(int(g.flags.bag.potion_red) == 1_000_000_000
		and int(g.flags.bag.potion_blue) == 3,
		"bag count clamps, known small count preserved")
	check(int(g.flags.bank.potion_red) == 1_000_000_000
		and g.flags.bank_chimes == 1_000_000_000,
		"bank count + bank_chimes clamp (were never int-converted)")
	check(int(g.flags.mastery.bellstaff) == 1_000_000_000
		and int(g.flags.dungeons.siltvault) == 1_000_000_000
		and int(g.flags.quests.cg_watch.n) == 1_000_000_000
		and int(g.flags.regional_resonance.chimecross) == 1_000_000_000,
		"mastery/dungeon/quest/murmur/resonance clamp")
	check(int(g.flags.roster[0].level) == 100
		and int(g.flags.roster[0].xp) == 1_000_000
		and int(g.flags.roster[0].mastery.bow) == 1_000_000_000,
		"roster level/xp/mastery clamp")
	check(int(g.player.build().attrs.vigor) == 10000
		and int(g.player.build().ranks["0"]) == 10000,
		"build attrs/ranks clamp, never negative")
	check(g.player.global_position.distance_to(Vector3(0.6, 0, 1.8)) < 2.0,
		"out-of-world pos wakes at HOME, not the void")
	check(g.flags.murmurs == [0] and g.flags.sluices == ["north"],
		"murmur/sluice duplicates + unknowns pruned (no fake rewards/tower)")
	check(float(g.options.ui) <= 4.0, "options.ui clamped, UI recoverable")
	check(not g.player.build().has("path2") and not g.player.build().has("granted")
		and not g.player.ability(0).is_empty(),
		"wrong-typed path2/granted dropped, hotbar live")
	check(g.save_game(), "clamped journey re-saves (was impossible pre-fix)")
	g.flags.coins = 1
	check(g.load_game() and g.flags.coins == 1_000_000_000,
		"clamped checkpoint reloads with caps intact")

	_clear(g.save_path)
	print("save corrupt fallback smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
