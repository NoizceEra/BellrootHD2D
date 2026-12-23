extends SceneTree
## Approved Chorling moments (owner 2026-12-20, story closeout):
## one real beat per chapter II-V inside existing story lines —
## skyway cable (II), hearing-room hush (III), tended lamp (IV),
## dewberry relay (V). Text only, existing systems, no new assets,
## no new save fields, Chorlings hum and choose, never caged/owned,
## no mystery answered, optional beats never gate credits.
## Run: godot --headless --path . --script res://tools/chorling_moments_smoke.gd
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHORLING_MOMENTS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var beats := {
		"res://scripts/cloudgrove_post_road.gd": "walks the cable out and back",
		"res://scripts/lebellia_hearing.gd": "settles on the petition bench, and hums",
		"res://scripts/underroot_lantern_vault.gd": "tended by somebody who kept coming back",
		"res://scripts/plains_waystation_lantern.gd": "a relay, frog to frog by small bright courier",
	}
	var banned := ["cage", "caged", "owned by", "your pet", "master",
		"villain", "maker", "xii"]
	for path in beats:
		var src := FileAccess.get_file_as_string(path)
		check(src.length() > 0, "source readable: " + path)
		check(src.contains(beats[path]), "beat present: " + path)
		check(src.to_lower().contains("chorling"), "chorling named: " + path)
		var dialogue := _without_comments(src).to_lower()
		for word in banned:
			check(not dialogue.contains(word),
				"no banned wording %s in %s" % [word, path])
	# Existing beat keys unchanged (no save-format change).
	check(FileAccess.get_file_as_string(
		"res://scripts/cloudgrove_skyway.gd").contains(
		'"cloudgrove_stuck_skyway"'), "skyway key unchanged")
	check(FileAccess.get_file_as_string(
		"res://scripts/lebellia_hearing.gd").contains(
		'"lebellia_hearing_spoke_one"'), "hearing key unchanged")
	check(FileAccess.get_file_as_string(
		"res://scripts/underroot_lantern_vault.gd").contains(
		'"underroot_lantern_vault_seen"'), "vault key unchanged")
	check(FileAccess.get_file_as_string(
		"res://scripts/plains_waystation_lantern.gd").contains(
		'"plains_waystation_lantern_seen"'), "waystation key unchanged")
	print("CHORLING_MOMENTS checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)

## Canon guardrail notes in comments legitimately name the banned ideas
## ("no Chorling is caged or owned", "nobody is a villain"); the ban is
## on player-facing dialogue, so comment-only lines are excluded.
func _without_comments(src: String) -> String:
	var kept: Array[String] = []
	for line in src.split("\n"):
		if not line.strip_edges().begins_with("#"):
			kept.append(line)
	return "\n".join(kept)
