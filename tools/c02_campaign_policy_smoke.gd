extends SceneTree
## C02 flip (2026-12-18): Ch IV-V campaign ON for web, native QA gates
## unchanged. Asserts the policy truth table via injected is_web/args so
## the web branch is covered without a web export, plus save-store
## migration safety for pre-charter and campaign saves.

const Policy = preload("res://scripts/underroot/campaign_policy.gd")
const Routes = preload("res://scripts/underroot/routes.gd")
const Plains = preload("res://scripts/underroot/great_plains_story.gd")
const SaveStore = preload("res://scripts/save_store.gd")

var failures := 0
var checks := 0

func _init() -> void:
	# Web: everything on, no QA flags needed.
	_check(Policy.campaign_enabled(true, []), "web campaign on")
	_check(Policy.routes_enabled(true, []), "web routes on")
	_check(Policy.plains_enabled([], true), "web plains on")
	_check(Policy.art_enabled(true, []), "web art on")
	_check(Policy.deep_combat_enabled(true, []), "web deep combat on")
	_check(Policy.release_enabled(false, true), "standalone feature: released campaign")
	_check(Policy.release_enabled(true, false), "web feature: released campaign")
	_check(not Policy.release_enabled(false, false), "untagged native: not released campaign")
	_check(Policy.release_enabled(true), "explicit web with omitted standalone flag")
	_check(not Policy.release_enabled(false), "explicit native with omitted standalone flag")
	# Native flagless: everything closed (legacy).
	_check(not Policy.campaign_enabled(false, []), "native flagless campaign off")
	_check(not Policy.routes_enabled(false, []), "native flagless routes off")
	_check(not Policy.plains_enabled([], false), "native flagless plains off")
	_check(not Policy.art_enabled(false, []), "native flagless art off")
	_check(not Policy.deep_combat_enabled(false, []), "native flagless deep combat off")
	# Native QA flags: exact legacy tiers.
	_check(Policy.campaign_enabled(false, ["--qa-underroot-charter"]), "native charter tier")
	_check(not Policy.routes_enabled(false, ["--qa-underroot-charter"]), "routes need routes flag")
	_check(Policy.routes_enabled(false, ["--qa-underroot-charter", "--qa-underroot-routes"]), "native routes tier")
	_check(not Policy.plains_enabled(["--qa-underroot-charter", "--qa-underroot-routes"], false), "plains need plains flag")
	_check(Policy.plains_enabled(["--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains"], false), "native plains tier")
	_check(Policy.art_enabled(false, ["--qa-underroot-routes"]), "native art tier")
	_check(Policy.deep_combat_enabled(false, ["--qa-underroot-deep-combat"]), "native deep combat tier")
	# Live native process (smoke runner passes no QA flags): closed.
	_check(not Routes.enabled(), "live native routes closed flagless")
	_check(not Plains.enabled([]), "live native plains closed flagless")
	# Migration: old web save (no campaign keys) stays valid.
	var old_save := {"class": "bellstaff", "level": 20, "xp": 0, "pos": [0, 0],
		"flags": {"coins": 5, "bag": {}, "quests": {}}}
	_check(SaveStore.valid(old_save), "pre-flip web save valid")
	# Campaign save with charter + unaa/act + expedition stays valid.
	var campaign_save := {"class": "bellstaff", "level": 20, "xp": 0, "pos": [0, 0],
		"flags": {"coins": 5, "bag": {}, "quests": {"m24_lantern": {"n": 1, "done": true}},
			"testimonies": ["lebellia_charter", "lebellia_council", "lebellia_records"],
			"underroot_charter": {"schema": "underroot-charter-v1", "accepted": true},
			"underroot_unaa": {"schema": 1, "records": ["boot"]},
			"underroot_expedition": {"schema": 1, "events": [], "equipped": {}}}}
	_check(SaveStore.valid(campaign_save), "campaign save valid")
	# Expedition without charter is rejected (why save_game gates it).
	var orphan := campaign_save.duplicate(true)
	orphan.flags.erase("underroot_charter")
	_check(not SaveStore.valid(orphan), "orphan expedition rejected")
	if failures == 0:
		print("c02_campaign_policy_smoke: %d checks, 0 failures" % checks)
	else:
		push_error("c02_campaign_policy_smoke: %d failure(s)" % failures)
	quit(1 if failures else 0)

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)
