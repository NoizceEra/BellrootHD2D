extends SceneTree
## Chorling hear / show-map abilities (backlog #45 remainder):
## every Chorling in profiles/data has an ability, hear lines and
## map hints vary by chapter stage, cooldown blocks then allows,
## state is session-only (flags untouched, no save-format change),
## no mystery/ownership wording, game.gd hook present.
## Run: godot --headless --path . --script res://tools/chorling_abilities_smoke.gd
const Abilities = preload("res://scripts/chorling_abilities.gd")
const Profiles = preload("res://scripts/chorling_profiles.gd")
const Guide = preload("res://scripts/chorling_guide.gd")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHORLING_ABILITIES_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	# Coverage: every Chorling id in profiles AND data has an ability.
	for id in Profiles.PROFILES:
		check(Abilities.has_ability(id), "profile id has ability: " + id)
	for id in Data.CHORLINGS:
		check(Abilities.has_ability(id), "data id has ability: " + id)
	check(Abilities.ABILITIES.size() == Data.CHORLINGS.size(), "ability count matches Chorlings")
	check(not Abilities.has_ability("no_such_chorling"), "unknown id has no ability")
	check(not Abilities.has_ability(""), "empty id has no ability")

	# Hear lines + map hints: present, distinct per stage, unique overall.
	var all_hear := {}
	var all_map := {}
	for id in Data.CHORLINGS:
		var own_hear := {}
		var own_map := {}
		for stage in range(1, 6):
			var hear: String = Abilities.hear_line(id, stage)
			var hint: String = Abilities.map_hint(id, stage)
			check(hear.length() > 40, "%s stage %d hear present" % [id, stage])
			check(hint.length() > 40, "%s stage %d map hint present" % [id, stage])
			check(not own_hear.has(hear), "%s stage %d hear varies by stage" % [id, stage])
			check(not own_map.has(hint), "%s stage %d map varies by stage" % [id, stage])
			check(not all_hear.has(hear), "%s stage %d hear globally unique" % [id, stage])
			check(not all_map.has(hint), "%s stage %d map globally unique" % [id, stage])
			own_hear[hear] = true
			own_map[hint] = true
			all_hear[hear] = true
			all_map[hint] = true
		check(Abilities.cooldown_seconds(id) >= 20.0 and Abilities.cooldown_seconds(id) <= 90.0,
			id + " cooldown sane")
	# Stage clamping + fallbacks.
	check(Abilities.hear_line("drizzlet", 0) == Abilities.hear_line("drizzlet", 1), "hear stage clamps low")
	check(Abilities.map_hint("drizzlet", 99) == Abilities.map_hint("drizzlet", 5), "map stage clamps high")
	check(Abilities.hear_line("nope", 3) == Abilities.FALLBACK_HEAR, "unknown hear fallback")
	check(Abilities.map_hint("", 3) == Abilities.FALLBACK_MAP, "empty map fallback")

	# Cooldown: ready -> use blocks -> still blocks -> allows again.
	var flags := {"chests": ["willowmere_kettle_wait"], "companion": "drizzlet"}
	var flags_snapshot := JSON.stringify(flags)
	var state := {}
	check(Abilities.is_ready(state, "drizzlet", 100.0), "fresh state ready")
	var first := Abilities.use(state, "drizzlet", flags, 100.0)
	check(first.ok, "first use ok")
	check(first.hear == Abilities.hear_line("drizzlet", 2), "use hear matches stage 2 from flags")
	check(first.map == Abilities.map_hint("drizzlet", 2), "use map matches stage 2")
	check(first.heard == Guide.heard_hint(2), "heard_hint reuses guide stage logic")
	check(state.is_empty(), "use does not mutate input state")
	state = first.state
	check(not Abilities.is_ready(state, "drizzlet", 100.0), "cooldown blocks immediately")
	check(Abilities.remaining(state, "drizzlet", 100.0) == Abilities.cooldown_seconds("drizzlet"),
		"remaining equals full cooldown at use time")
	var blocked := Abilities.use(state, "drizzlet", flags, 110.0)
	check(not blocked.ok and blocked.remaining > 0.0, "use during cooldown blocked with remaining")
	check(blocked.state == state, "blocked use leaves state unchanged")
	var later := 100.0 + Abilities.cooldown_seconds("drizzlet")
	check(Abilities.is_ready(state, "drizzlet", later), "ready again after cooldown")
	var second := Abilities.use(state, "drizzlet", flags, later)
	check(second.ok, "use after cooldown ok")
	# Cooldowns are per-Chorling: another friend is unaffected.
	check(Abilities.is_ready(state, "mossbell", 100.0), "other Chorling unaffected by cooldown")
	# Junk state entries never crash and read as ready.
	check(Abilities.is_ready({"drizzlet": "soon"}, "drizzlet", 0.0), "junk state entry ready")
	check(Abilities.remaining({}, "drizzlet", 0.0) == 0.0, "missing state entry ready")
	# Unknown id use is a graceful no.
	var unknown := Abilities.use({}, "nope", flags, 0.0)
	check(not unknown.ok and unknown.hear == Abilities.FALLBACK_HEAR, "unknown use falls back")

	# Save safety: flags never mutated; session state holds only
	# numeric ready-at times keyed by Chorling id (nothing for a save).
	check(JSON.stringify(flags) == flags_snapshot, "flags untouched by use (no save-format change)")
	for key in second.state:
		check(key in Data.CHORLINGS and (second.state[key] is float or second.state[key] is int),
			"session state entry is id->time only: " + str(key))
	# Existing-save safety: empty/malformed flags read as stage 1.
	var fresh := Abilities.use({}, "hushcap", {}, 0.0)
	check(fresh.ok and fresh.hear == Abilities.hear_line("hushcap", 1), "empty flags -> stage 1 hear")
	var malformed := Abilities.use({}, "hushcap", {"chests": "plains_bridge_held"}, 0.0)
	check(malformed.ok and malformed.hear == Abilities.hear_line("hushcap", 1), "malformed flags -> stage 1")

	# No mystery answers, no ownership/caging language anywhere.
	var banned := ["maker", "crack", "listener", "xii", "wall builder",
		"energy source", "origin", "cage", "caged", "owned", "owner",
		"pet ", "master", "belongs", "your chorling", "villain", "captured"]
	var corpus: String = Abilities.FALLBACK_HEAR + " " + Abilities.FALLBACK_MAP
	for line in all_hear:
		corpus += " " + line
	for line in all_map:
		corpus += " " + line
	for id in Abilities.ABILITIES:
		var a: Dictionary = Abilities.ABILITIES[id]
		corpus += " " + a["ability"] + " " + a["sense"] + " " + a["hear_focus"]
	corpus = corpus.to_lower()
	for word in banned:
		check(not corpus.contains(word), "no banned wording: " + word)

	# Game hook present, session-only, existing swap/command kept.
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_src.contains('preload("res://scripts/chorling_abilities.gd")'), "game preloads abilities")
	check(game_src.contains("func use_chorling_ability()"), "ability hook present")
	check(game_src.contains("var chorling_ability_state := {}"), "session-only state var")
	check(game_src.contains("KEY_Y"), "ability key bound")
	check(game_src.contains("func swap_chorling()"), "swap kept")
	check(game_src.contains("func command_chorling("), "command kept")
	# The abilities module itself never touches flags/save keys.
	var src := FileAccess.get_file_as_string("res://scripts/chorling_abilities.gd")
	check(not src.contains("flags[") and not src.contains("flags."),
		"abilities module never writes flags")
	print("CHORLING_ABILITIES checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
