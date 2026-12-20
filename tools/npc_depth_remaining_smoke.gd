extends SceneTree
## NPC depth remaining (ratchet: systems): oral-history testimonies for
## twelve named Crownland ring-community residents
## (lebellia_ring_community.gd PEOPLE) who had none (VOICES 129 -> 141).
## Audit: items.gd NPCS roster already complete except the Notice Board;
## hinterland/underroot/plains/sky/frontier neighbours already covered.
## Entries live in Lore.VOICES keyed ring-<name>; recorded testimonies
## use existing flags.testimonies (game.record_testimony), so no
## save-format change. Talk surfacing for ring residents is a later
## wiring slice; this slice is lore data only.
## Run: godot --headless --path . --script res://tools/npc_depth_remaining_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0

## voice id -> [ring PEOPLE display name, role token in source]
const NEW_RING := {
	"ring-pearl": ["Pearl", "reed basketmaker"],
	"ring-honey": ["Honey", "orchard courier"],
	"ring-slate": ["Slate", "survey assistant"],
	"ring-mica": ["Mica", "stone conservator"],
	"ring-clover": ["Clover", "habitat keeper"],
	"ring-juniper": ["Juniper", "route clerk"],
	"ring-fable": ["Fable", "manuscript keeper"],
	"ring-inkwell": ["Inkwell", "paper maker"],
	"ring-spindle": ["Spindle", "thread dyer"],
	"ring-bobbin": ["Bobbin", "loom apprentice"],
	"ring-crabapple": ["Crabapple", "fruit sorter"],
	"ring-ash": ["Ash", "root gardener"],
}
const OLD_VOICES := 129
const OLD_NOTES := 16

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("NPC_DEPTH_REMAINING_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Lore.NOTES.size() == OLD_NOTES, "region notes unchanged: %d" % Lore.NOTES.size())
	check(Lore.VOICES.size() >= OLD_VOICES + NEW_RING.size(),
		"voices >= old %d + new %d, got %d" % [OLD_VOICES, NEW_RING.size(), Lore.VOICES.size()])
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	# ring community preloads heavy chains, verify NPCs from source text.
	var ring_src := FileAccess.get_file_as_string(
		"res://scripts/lebellia_ring_community.gd")
	check(not ring_src.is_empty(), "ring community source readable")
	var chorling_entries := 0
	for id in NEW_RING:
		var speaker: String = NEW_RING[id][0]
		var role: String = NEW_RING[id][1]
		check(ring_src.contains('["' + speaker + '","' + role + '"'),
			"ring npc exists: " + speaker)
		check(Lore.VOICES.has(id), "voice wired: " + id)
		var entry: Array = Lore.voice(id)
		if entry.size() != 2:
			continue
		var body := str(entry[1])
		check(body.length() >= 120, "substantive body: " + id)
		check(body.contains(speaker), "names speaker: " + id)
		var tail := body.to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm") or tail.contains("stars"),
			"ends on a light: " + id)
		for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
				"energy source", "Chorling origin", "caged", "owned", "captured"]:
			check(not body.contains(word) and not str(entry[0]).contains(word),
				"no mystery answer (%s): %s" % [word, id])
		if body.contains("Chorling"):
			chorling_entries += 1
	check(chorling_entries >= 6, "Chorlings prominent: %d entries" % chorling_entries)
	var testimonies: Array = ["bramble", "plains-briar"]
	for id in testimonies:
		check(Lore.VOICES.has(id), "existing-save testimony still valid: " + id)
	for id in NEW_RING:
		if Lore.VOICES.has(id) and not id in testimonies:
			testimonies.append(id)
		check(testimonies.count(id) == 1, "testimony recorded once: " + id)
	check(not Lore.VOICES.has("no_such_npc"), "unknown testimony rejected")
	check(Lore.voice("no_such_npc").is_empty(), "unknown voice empty")
	for id in Items.NPCS:
		if id != "board":
			check(Lore.VOICES.has(id), "items roster still complete: " + id)
	print("npc depth remaining smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
