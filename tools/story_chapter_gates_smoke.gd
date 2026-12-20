extends SceneTree
## Story smoke suite (backlog #47): chapter-gate regression across
## Chapters I-V. Locks the systems/tests ratchet dimension: every
## merged story beat keeps a distinct flags.chests string key, later
## beats stay gated on their prerequisite beat (calling the modules'
## own available()/done() where exposed), and no story module writes
## a new top-level flags key or an unguarded one-time key. Read-only:
## no gameplay code, no save writes, no mystery answered.
## Run: godot --headless --path . --script res://tools/story_chapter_gates_smoke.gd
const Pebble = preload("res://scripts/pebble_return.gd")
const Arrival = preload("res://scripts/willowmere_arrival.gd")
const Aftermath = preload("res://scripts/cloudgrove_aftermath.gd")
const Petition = preload("res://scripts/lebellia_petition.gd")
const Hearing = preload("res://scripts/lebellia_hearing.gd")
const Ledger = preload("res://scripts/lebellia_ledger.gd")
const Northwatch = preload("res://scripts/lebellia_northwatch.gd")
const Rook = preload("res://scripts/lebellia_rook.gd")
const LiftDown = preload("res://scripts/lebellia_underroot_lift.gd")
const Hushbell = preload("res://scripts/underroot_hushbell.gd")
const Survey = preload("res://scripts/underroot_survey_note.gd")
const Vault = preload("res://scripts/underroot_lantern_vault.gd")
const Unaa = preload("res://scripts/underroot_unaa_wakes.gd")
const LiftUp = preload("res://scripts/underroot_lift_up.gd")
const Waystation = preload("res://scripts/plains_waystation_lantern.gd")
const Court = preload("res://scripts/plains_court_proof.gd")
const Bridge = preload("res://scripts/plains_bridge_defence.gd")
const Rowan = preload("res://scripts/plains_rowan_companion.gd")
const Letter = preload("res://scripts/chimecross_wren_letter.gd")
const Epilogue = preload("res://scripts/underroot/campaign_epilogue.gd")
const SaveStore = preload("res://scripts/save_store.gd")

## Story modules whose state must live only in flags.chests.
const MODULES := [
	"pebble_return", "willowmere_arrival", "cloudgrove_aftermath",
	"lebellia_petition", "lebellia_hearing", "lebellia_ledger",
	"lebellia_northwatch", "lebellia_rook", "lebellia_underroot_lift",
	"underroot_hushbell", "underroot_survey_note",
	"underroot_lantern_vault", "underroot_unaa_wakes",
	"underroot_lift_up", "plains_waystation_lantern",
	"plains_court_proof", "plains_bridge_defence",
	"plains_rowan_companion", "chimecross_wren_letter",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORY_GATES_FAIL " + label)
		print("FAIL ", label)

func flags_with(keys: Array) -> Dictionary:
	return {"chests": keys.duplicate()}

func _initialize() -> void:
	# --- Distinct beat keys, Chapters I-V (own keys only). ---
	var own_keys: Array = [
		Pebble.FOUND, Pebble.RETURNED, # Ch I
		Arrival.KETTLE, Arrival.TIDE, Aftermath.TIE, Aftermath.FREE, # Ch II
		Petition.HEARD, Hearing.SPOKE_ONE, Hearing.SPOKE_MANY, # Ch III
		Ledger.LEAF_READ, Ledger.LETTER_READ, Northwatch.DONE, Rook.DONE,
		LiftDown.DONE, # Ch III -> IV
		Hushbell.DONE, Survey.DONE, Vault.DONE, Unaa.DONE, LiftUp.DONE, # Ch IV
		Waystation.DONE, Court.DONE, Bridge.DONE, Rowan.DONE, Letter.DONE, # Ch V
	]
	var seen_keys := {}
	for key in own_keys:
		check(key is String and not key.is_empty(), "beat key non-empty string")
		check(not seen_keys.has(key), "beat key distinct: " + str(key))
		seen_keys[key] = true

	# --- No duplicate one-time beat key anywhere in scripts/. ---
	# Scan DONE/HEARD/FOUND/RETURNED/COMPLETE string constants; two
	# modules owning the same key would double-fire / cross-complete.
	var owners := {}
	var dupes: Array = []
	_scan_scripts("res://scripts", owners, dupes)
	check(owners.size() >= 25, "scanned story beat keys (%d)" % owners.size())
	check(dupes.is_empty(), "no duplicate beat keys in scripts/: " + str(dupes))

	# --- Gate constants name the predecessor's own key. ---
	check(Hearing.PETITION == Petition.HEARD, "hearing gate = petition key")
	check(Ledger.HEARING_ONE == Hearing.SPOKE_ONE, "ledger gate one = hearing key")
	check(Ledger.HEARING_MANY == Hearing.SPOKE_MANY, "ledger gate many = hearing key")
	check(Northwatch.HEARING_ONE == Hearing.SPOKE_ONE, "northwatch gate = hearing key")
	check(Rook.LEAF_READ == Ledger.LEAF_READ, "rook gate = ledger leaf key")
	check(LiftDown.NORTHWATCH == Northwatch.DONE, "lift gate = northwatch key")
	check(Hushbell.LIFT == LiftDown.DONE, "hushbell gate = lift key")
	check(Vault.SURVEY == Survey.DONE, "vault gate = survey key")
	check(LiftUp.GATE == Unaa.DONE, "lift-up gate = unaa key")
	check(Waystation.SURVEY == Survey.DONE, "waystation gate = survey key")
	check(Court.GATE == Waystation.DONE, "court gate = waystation key")
	check(Bridge.GATE == Court.DONE, "bridge gate = court key")
	check(Rowan.GATE == Court.DONE, "rowan gate = court key")
	check(Letter.GATE == Rowan.DONE, "letter gate = rowan key")
	check(Epilogue.BRIDGE_HELD == Bridge.DONE, "epilogue remembers bridge key")
	check(Epilogue.SECOND_LANTERN == Letter.DONE, "epilogue remembers lantern key")

	# --- Gate ordering via the modules' own available()/done(). ---
	var empty := flags_with([])
	for mod in [Hearing, Ledger, Northwatch, Rook, LiftDown, Hushbell,
			Vault, LiftUp, Waystation, Court, Bridge, Rowan, Letter]:
		check(not mod.available(empty), "closed on empty save: " + str(mod))
	# Hearing/Ledger expose no done(); the rest must read not-done empty.
	for mod in [Northwatch, Rook, LiftDown, Hushbell, Vault, LiftUp,
			Waystation, Court, Bridge, Rowan, Letter]:
		check(not mod.done(empty), "not done on empty save: " + str(mod))
	check(Hearing.available(flags_with([Petition.HEARD])), "petition opens hearing")
	check(Ledger.available(flags_with([Hearing.SPOKE_ONE])), "spoke-one opens ledger")
	check(Ledger.available(flags_with([Hearing.SPOKE_MANY])), "spoke-many opens ledger")
	check(Northwatch.available(flags_with([Hearing.SPOKE_MANY])), "hearing opens northwatch")
	check(Rook.available(flags_with([Ledger.LEAF_READ])), "ledger leaf opens rook")
	check(LiftDown.available(flags_with([Northwatch.DONE])), "northwatch opens lift")
	check(Hushbell.available(flags_with([LiftDown.DONE])), "lift opens hushbell")
	check(Vault.available(flags_with([Survey.DONE])), "survey opens vault")
	check(LiftUp.available(flags_with([Unaa.DONE])), "unaa opens lift-up")
	# Waystation also needs windgrass records; survey alone is not enough.
	check(not Waystation.available(flags_with([Survey.DONE])), "waystation needs records too")
	var way_flags := flags_with([Survey.DONE])
	way_flags["underroot_windgrass"] = {"records": ["a", "b"]}
	check(Waystation.available(way_flags), "survey + records open waystation")
	check(Court.available(flags_with([Waystation.DONE])), "waystation opens court")
	check(Bridge.available(flags_with([Court.DONE])), "court opens bridge")
	check(Rowan.available(flags_with([Court.DONE])), "court opens rowan")
	check(Letter.available(flags_with([Rowan.DONE])), "rowan opens letter")
	# A later key alone never opens an earlier gate (no backfill).
	check(not Court.available(flags_with([Bridge.DONE])), "bridge key does not open court")
	check(not Bridge.available(flags_with([Letter.DONE])), "letter key does not open bridge")
	# done() reads exactly its own key.
	check(Bridge.done(flags_with([Bridge.DONE])), "bridge done on own key")
	check(not Bridge.done(flags_with([Court.DONE])), "bridge not done on gate key")
	# Malformed chests never crash a gate.
	for mod in [Hearing, Northwatch, Court, Bridge, Letter]:
		check(not mod.available({"chests": "nope"}), "malformed chests safe: " + str(mod))

	# --- Save-safety: flags.chests pattern only. ---
	check("chests" in SaveStore.FLAG_ARRAYS, "save_store allows flags.chests array")
	var top_write := RegEx.new()
	top_write.compile("flags\\.(?!chests\\b)[a-z_]+\\s*=[^=]")
	var bracket_write := RegEx.new()
	bracket_write.compile("flags\\[\"[a-z_]+\"\\]\\s*=[^=]")
	for name in MODULES:
		var src := FileAccess.get_file_as_string("res://scripts/" + name + ".gd")
		check(not src.is_empty(), "module readable: " + name)
		check(top_write.search(src) == null, "no new top-level flags write: " + name)
		check(bracket_write.search(src) == null, "no bracket flags write: " + name)
		check(src.contains("flags.chests.append"), "beat key appended to chests: " + name)
		# One-time guard + save-failure rollback (set-once pattern).
		check(src.contains("not done(") or src.contains("not seen(")
			or src.contains("not heard(") or src.contains("side == \"\"")
			or src.contains("in game.flags.chests"),
			"one-time key guarded: " + name)
		check(src.contains("flags.chests.erase"), "rollback erases key: " + name)

	print("STORY_CHAPTER_GATES checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _scan_scripts(dir_path: String, owners: Dictionary, dupes: Array) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		check(false, "scripts dir readable: " + dir_path)
		return
	var re := RegEx.new()
	re.compile("(?m)^const (DONE|HEARD|FOUND|RETURNED|COMPLETE)\\s*:?=\\s*\"([a-z0-9_]+)\"")
	for entry in dir.get_files():
		if not entry.ends_with(".gd"):
			continue
		var path := dir_path.path_join(entry)
		var src := FileAccess.get_file_as_string(path)
		for m in re.search_all(src):
			var key: String = m.get_string(2)
			if owners.has(key) and owners[key] != path:
				dupes.append(key + " in " + owners[key] + " + " + path)
			owners[key] = path
	for sub in dir.get_directories():
		_scan_scripts(dir_path.path_join(sub), owners, dupes)
