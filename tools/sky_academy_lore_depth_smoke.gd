extends SceneTree
## Chapter II lore depth (ratchet: systems): oral-history testimonies for
## the last fifteen named sky neighbours (aerie/exchange commons, academy
## scholars, royal chronicler, four Skyguard) who had none, completing the
## items.gd roster. Entries surface through the
## existing talk window ("Ask about the ages", windows.gd) and the journal's
## Oral Histories list via Lore.VOICES keyed by NPC id; recorded testimonies
## use the existing flags.testimonies list, so no save-format change.
## Run: godot --headless --path . --script res://tools/sky_academy_lore_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0

const NEW_IDS := [
	"sky-aerie-vey", "sky-exchange-orrin", "sky-exchange-nella", "sky-othriel",
	"sky-lyssara", "sky-eris", "sky-tavian", "sky-rune",
	"sky-seraphine", "sky-caelum", "sky-novara", "guard_n1",
	"guard_n2", "guard_s1", "guard_s2",]
const OLD_IDS := [
	"lebellia_charter", "lebellia_council", "lebellia_records", "bramble",
	"tansy", "barley", "morel", "wick",
	"frost", "cog", "pip", "aurel",
	"orra", "hesh", "ilex", "bram",
	"neri", "venn", "cinder", "ashen",
	"lyra", "fen", "nima", "kell",
	"gale", "hale", "osier", "zephyra",
	"cirro", "tamsin", "sedge", "luma",
	"bellin", "finch", "aster", "mira",
	"puddle", "hopper", "marigold", "sorrel",
	"flint", "nettle", "miller", "lantern-keeper",
	"street-gardener", "market-runner", "reed-tamer", "ledger",
	"silverwind-herbalist", "silverwind-gardener", "silverwind-pilot", "sunleaf-apprentice",
	"quay-scribe", "reedwatch-runner", "seedbank-apprentice", "brisa",
	"sky-royal-aldren", "sky-royal-ceris", "sky-harbor-soren", "sky-harbor-elara",
	"sunleaf_tailor_keeper", "moonweave_reading_keeper", "reedwatch_house_keeper", "amber_seedbank_keeper",
	"sky-silkwind-mira", "sky-silkwind-lyra", "sky-root-theron", "sky-festival-luma",
	"sky-festival-rill", "sky-garden-iona", "sky-garden-tess", "sky-aerie-maris",]
const OLD_NOTES := 16

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SKY_ACADEMY_LORE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Lore.NOTES.size() == OLD_NOTES, "region notes unchanged: %d" % Lore.NOTES.size())
	check(Lore.VOICES.size() >= OLD_IDS.size() + NEW_IDS.size(),
		"voices >= old %d + new %d, got %d" % [OLD_IDS.size(), NEW_IDS.size(), Lore.VOICES.size()])
	for id in OLD_IDS:
		check(Lore.VOICES.has(id), "old voice kept: " + id)
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	for id in NEW_IDS:
		check(Items.NPCS.has(id), "npc exists: " + id)
		check(Lore.VOICES.has(id), "voice wired: " + id)
		var entry: Array = Lore.voice(id)
		if entry.size() != 2:
			continue
		var body := str(entry[1])
		check(body.length() >= 120, "substantive body: " + id)
		check(body.contains(str(Items.NPCS[id].name)), "names speaker: " + id)
		var tail := body.to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm") or tail.contains("stars")
			or tail.contains("brighten") or tail.contains("sing"),
			"ends on a light: " + id)
		for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
				"energy source", "Chorling origin", "caged", "owned", "captured"]:
			check(not body.contains(word) and not str(entry[0]).contains(word),
				"no mystery answer (%s): %s" % [word, id])
	var chorling_entries := 0
	for id in NEW_IDS:
		if str(Lore.voice(id)[1]).contains("Chorling"):
			chorling_entries += 1
	check(chorling_entries >= 4, "Chorlings prominent: %d entries" % chorling_entries)
	for id in Items.NPCS:
		if id != "board":
			check(Lore.VOICES.has(id), "roster complete: " + id)
	check(Lore.voice("no_such_npc").is_empty(), "unknown voice empty")
	print("sky academy lore depth smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
