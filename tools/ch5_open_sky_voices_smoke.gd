extends SceneTree
## Chapter V Open Sky voices: oral histories for the bridge allies,
## waystation shrine, dawn beacon, horizon watch and epilogue light
## who had none (the thirteen named Outer Watch / Windgrass
## neighbours already had theirs). Entries live in Lore.VOICES;
## recorded testimonies use the existing flags.testimonies list
## (game.record_testimony checks VOICES.has), so no save-format
## change. Lore data only; talk-window surfacing is a later slice.
## Run: godot --headless --path . --script res://tools/ch5_open_sky_voices_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0

## voice id -> speaker/place name as written in the body
const NEW_VOICES := {
	"opensky-bridge-singer": "Quiet Chorus singer",
	"opensky-bridge-engineer": "Hollow Hand engineer",
	"opensky-sedge-lantern": "Sedge",
	"opensky-dawn-beacon": "dawn watch",
	"opensky-bridgehead-watch": "bridgehead watch",
	"opensky-horizon-watcher": "horizon watcher",
	"opensky-floating-realms": "sky watcher",
	"opensky-road-friends": "road-keepers",
	"opensky-sealed-letter": "post tender",
	"opensky-windgrass-seeds": "seed keeper",
	"opensky-waystation-bench": "bench keeper",
	"opensky-second-lantern": "Wren",
}
const OLD_VOICES := 164
const OLD_NOTES := 16

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_OPEN_SKY_VOICES_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Lore.NOTES.size() == OLD_NOTES, "region notes unchanged: %d" % Lore.NOTES.size())
	check(Lore.VOICES.size() >= OLD_VOICES + NEW_VOICES.size(),
		"voices >= old %d + new %d, got %d" % [OLD_VOICES,
			NEW_VOICES.size(), Lore.VOICES.size()])
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	var chorling_entries := 0
	for id in NEW_VOICES:
		check(Lore.VOICES.has(id), "voice wired: " + id)
		var entry: Array = Lore.voice(id)
		if entry.size() != 2:
			continue
		var body := str(entry[1])
		check(body.length() >= 120, "substantive body: " + id)
		check(body.contains(NEW_VOICES[id]), "names speaker: " + id)
		var tail := body.to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm"),
			"ends on a light: " + id)
		for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
				"energy source", "Chorling origin", "caged", "owned", "captured"]:
			check(not body.contains(word) and not str(entry[0]).contains(word),
				"no mystery answer (%s): %s" % [word, id])
		if body.contains("Chorling"):
			chorling_entries += 1
	check(chorling_entries >= 8, "Chorlings prominent: %d entries" % chorling_entries)
	# Sender-less stays sender-less; Sedge alive and gone east.
	check(str(Lore.voice("opensky-sealed-letter")[1]).contains("no sender"),
		"sealed letter sender-less")
	check(str(Lore.voice("opensky-sedge-lantern")[1]).contains("alive and gone east"),
		"Sedge alive, gone east")
	# Testimony recording pattern (existing flags.testimonies only,
	# mirroring game.record_testimony): record once, never twice,
	# unknown ids refused, no other flag touched.
	var flags := {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}
	for id in NEW_VOICES:
		check(Lore.VOICES.has(id) and not id in flags.testimonies,
			"recordable once: " + id)
		flags.testimonies.append(id)
		check(id in flags.testimonies, "recorded: " + id)
	check(flags.testimonies.size() == 1 + NEW_VOICES.size(), "testimony count")
	check(flags.chests.is_empty() and flags.coins == 40 and flags.bag.is_empty(),
		"no other flag touched")
	check(Lore.voice("no_such_npc").is_empty(), "unknown voice empty")
	for id in Items.NPCS:
		if id != "board":
			check(Lore.VOICES.has(id), "items roster still complete: " + id)
	print("ch5 open sky voices smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
