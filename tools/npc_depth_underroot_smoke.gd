extends SceneTree
## NPC depth (ratchet: systems): oral-history testimonies for the eight
## Underroot refuge residents and the three Windgrass Reach watch
## neighbours who had none (VOICES 111 -> 122). Entries live in
## Lore.VOICES keyed by prefixed NPC id; recorded testimonies use the
## existing flags.testimonies list (game.record_testimony), so no
## save-format change. Talk-window surfacing for these module NPCs is a
## later wiring slice; this slice is lore data only.
## Run: godot --headless --path . --script res://tools/npc_depth_underroot_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0

## voice id -> [source PEOPLE key, speaker name as written in the body]
const NEW_REFUGE := {
	"underroot-fen": ["rest_hall", "Fen"],
	"underroot-tiller": ["provisions", "Tiller"],
	"underroot-vale": ["archive", "Vale"],
	"underroot-pip": ["warden", "Pip"],
	"underroot-jun": ["gardener", "Jun"],
	"underroot-nell": ["weaver", "Nell"],
	"underroot-orrin": ["lamplighter", "Orrin"],
	"underroot-bram": ["stonemender", "Bram"],
}
## voice id -> [windgrass ORDER key, speaker token in the body]
const NEW_WINDGRASS := {
	"windgrass-courier": ["courier", "Aster"],
	"windgrass-owl-watch": ["owl_watch", "Owl Signal Keeper"],
	"windgrass-waystation": ["waystation", "Waystation Automaton"],
}
const OLD_VOICES := 111
const OLD_NOTES := 16

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("NPC_DEPTH_UNDERROOT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Lore.NOTES.size() == OLD_NOTES, "region notes unchanged: %d" % Lore.NOTES.size())
	check(Lore.VOICES.size() >= OLD_VOICES + NEW_REFUGE.size() + NEW_WINDGRASS.size(),
		"voices >= old %d + new %d, got %d" % [OLD_VOICES,
			NEW_REFUGE.size() + NEW_WINDGRASS.size(), Lore.VOICES.size()])
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	# refuge_life.gd / windgrass_story.gd preload heavy chains, so verify
	# their NPC keys and names from source text (frontier smoke pattern).
	var refuge_src := FileAccess.get_file_as_string(
		"res://scripts/underroot/refuge_life.gd")
	check(not refuge_src.is_empty(), "refuge life source readable")
	for id in NEW_REFUGE:
		var key: String = NEW_REFUGE[id][0]
		check(refuge_src.contains('"' + key + '":{"name":"'),
			"refuge npc exists: " + key)
	var windgrass_src := FileAccess.get_file_as_string(
		"res://scripts/underroot/windgrass_story.gd")
	var chapter_src := FileAccess.get_file_as_string(
		"res://scripts/underroot/plains_chapter.gd")
	check(not windgrass_src.is_empty(), "windgrass story source readable")
	check(not chapter_src.is_empty(), "plains chapter source readable")
	for id in NEW_WINDGRASS:
		var key: String = NEW_WINDGRASS[id][0]
		check(windgrass_src.contains('"' + key + '"'),
			"windgrass npc exists: " + key)
		check(chapter_src.contains('"' + key + '":"'),
			"windgrass npc named: " + key)
	var new_ids: Array = []
	new_ids.append_array(NEW_REFUGE.keys())
	new_ids.append_array(NEW_WINDGRASS.keys())
	var chorling_entries := 0
	for id in new_ids:
		check(Lore.VOICES.has(id), "voice wired: " + id)
		var entry: Array = Lore.voice(id)
		if entry.size() != 2:
			continue
		var body := str(entry[1])
		check(body.length() >= 120, "substantive body: " + id)
		var speaker: String = NEW_REFUGE[id][1] if NEW_REFUGE.has(id) else NEW_WINDGRASS[id][1]
		check(body.contains(speaker), "names speaker: " + id)
		var tail := body.to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm") or tail.contains("stars")
			or tail.contains("brighten") or tail.contains("sing"),
			"ends on a light: " + id)
		for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
				"energy source", "Chorling origin", "caged", "owned", "captured"]:
			check(not body.contains(word) and not str(entry[0]).contains(word),
				"no mystery answer (%s): %s" % [word, id])
		if body.contains("Chorling"):
			chorling_entries += 1
	check(chorling_entries >= 6, "Chorlings prominent: %d entries" % chorling_entries)
	# flags.testimonies pattern (game.record_testimony): append only known
	# ids, once; an existing save's testimonies stay valid untouched.
	var testimonies: Array = ["bramble", "plains-briar"]
	for id in testimonies:
		check(Lore.VOICES.has(id), "existing-save testimony still valid: " + id)
	for id in new_ids:
		if Lore.VOICES.has(id) and not id in testimonies:
			testimonies.append(id)
		check(testimonies.count(id) == 1, "testimony recorded once: " + id)
	check(not Lore.VOICES.has("no_such_npc"), "unknown testimony rejected")
	check(Lore.voice("no_such_npc").is_empty(), "unknown voice empty")
	for id in Items.NPCS:
		if id != "board":
			check(Lore.VOICES.has(id), "items roster still complete: " + id)
	print("npc depth underroot smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
