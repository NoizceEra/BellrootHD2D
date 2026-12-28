extends SceneTree
## Frontier lore depth (ratchet: systems/NPC depth): oral-history
## testimonies for the nine hinterland residents and the three Great
## Plains frontier neighbours who had none (items.gd roster was already
## complete at 99 VOICES). Entries live in Lore.VOICES keyed by prefixed
## NPC id; recorded testimonies use the existing flags.testimonies list,
## so no save-format change. Talk-window surfacing for these module NPCs
## is a later wiring slice; this slice is lore data only.
## Run: godot --headless --path . --script res://tools/frontier_lore_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Residents = preload("res://scripts/hinterland_residents.gd")
var checks := 0
var failures := 0

## voice id -> [source dict key, speaker name as written in the body]
const NEW_HINTERLAND := {
	"hinterland-alder": ["bramble_cabin", "Alder"],
	"hinterland-pippa": ["clover_pavilion", "Pippa"],
	"hinterland-sedge": ["oldroot_shrine", "Burdock"],
	"hinterland-cirrus": ["aether_windhouse", "Cirrus"],
	"hinterland-vesper": ["starweft_lens", "Vesper"],
	"hinterland-lark": ["nimbus_camp", "Lark"],
	"hinterland-nerin": ["moonreed_hut", "Nerin"],
	"hinterland-tallow": ["shellsong_vault", "Tallow"],
	"hinterland-mallow": ["tideglass_lodge", "Mallow"],
}
const NEW_PLAINS := {
	"plains-briar": ["briar", "Briar"],
	"plains-mapkeeper": ["mapkeeper", "Mapkeeper"],
	"plains-envoy": ["envoy", "Quartermaster"],
}
const OLD_VOICES := 99
const OLD_NOTES := 16

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRONTIER_LORE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Lore.NOTES.size() == OLD_NOTES, "region notes unchanged: %d" % Lore.NOTES.size())
	check(Lore.VOICES.size() >= OLD_VOICES + NEW_HINTERLAND.size() + NEW_PLAINS.size(),
		"voices >= old %d + new %d, got %d" % [OLD_VOICES,
			NEW_HINTERLAND.size() + NEW_PLAINS.size(), Lore.VOICES.size()])
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	var new_ids: Array = []
	new_ids.append_array(NEW_HINTERLAND.keys())
	new_ids.append_array(NEW_PLAINS.keys())
	for id in NEW_HINTERLAND:
		var key: String = NEW_HINTERLAND[id][0]
		check(Residents.RESIDENTS.has(key), "hinterland npc exists: " + key)
		if Residents.RESIDENTS.has(key):
			check(str(Residents.RESIDENTS[key].name) == NEW_HINTERLAND[id][1],
				"speaker matches resident: " + id)
	# plains_settlement.gd preloads the whole Underroot chain, so verify
	# its PEOPLE keys from source text instead of compiling that chain.
	var plains_src := FileAccess.get_file_as_string(
		"res://scripts/underroot/plains_settlement.gd")
	check(not plains_src.is_empty(), "plains settlement source readable")
	for id in NEW_PLAINS:
		var key: String = NEW_PLAINS[id][0]
		check(plains_src.contains('"' + key + '":{"name":"'),
			"plains npc exists: " + key)
	var chorling_entries := 0
	for id in new_ids:
		check(Lore.VOICES.has(id), "voice wired: " + id)
		var entry: Array = Lore.voice(id)
		if entry.size() != 2:
			continue
		var body := str(entry[1])
		check(body.length() >= 120, "substantive body: " + id)
		var speaker: String = NEW_HINTERLAND[id][1] if NEW_HINTERLAND.has(id) else NEW_PLAINS[id][1]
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
	for id in Items.NPCS:
		if id != "board":
			check(Lore.VOICES.has(id), "items roster still complete: " + id)
	# The old IDs remain valid on existing saves, but display names follow C01.15.
	check(Items.NPCS["sedge"].name == "Tassel", "stable netmender NPC id")
	check(str(Lore.voice("sedge")[1]).contains("Tassel")
		and not str(Lore.voice("sedge")[1]).contains("Sedge"), "netmender testimony uses Tassel")
	check(not str(Lore.voice("hinterland-sedge")[1]).contains("Sedge"),
		"oldroot testimony does not name Wren's partner")
	var resident_source := FileAccess.get_file_as_string("res://scripts/hinterland_residents.gd")
	check(not RegEx.create_from_string("\\bSedge\\b").search(resident_source),
		"oldroot resident display dialogue no longer uses Sedge")
	check(Lore.voice("no_such_npc").is_empty(), "unknown voice empty")
	print("frontier lore depth smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
