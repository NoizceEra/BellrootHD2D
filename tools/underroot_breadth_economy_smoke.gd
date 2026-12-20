extends SceneTree

const Progress = preload("res://scripts/underroot/deep_progress.gd")

var failures := 0
var checks := 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	var progress = Progress.new()

	# Quest sites must not advance out of order.
	check(progress.objective() == "An Accord Older Than Roads", "initial objective")
	check(progress.visit("underroot_accord", "rook").begins_with("Survey notes"), "rook is gated")
	check(progress.done.is_empty(), "out-of-order visit does not complete a quest")
	check(progress.visit("underroot_accord", "marl").begins_with("An Accord Older Than Roads"), "first quest")
	check(progress.visit("underroot_archive", "machine").begins_with("Survey notes"), "machine is gated")
	check(progress.visit("underroot_accord", "rook").begins_with("Two Ledgers"), "second quest")
	check(progress.visit("underroot_lumenwater", "spring").begins_with("A Light for the Lower Road"), "spring quest")

	# Registered gathering is finite, including repeat visits.
	var gathered: Dictionary = progress.bag.duplicate(true)
	progress.visit("underroot_lumenwater", "spring")
	check(progress.bag == gathered, "spring gathers only once")
	check(progress.collected.size() == 1 and progress.collected.has("spring"), "spring collection recorded once")

	check(progress.visit("underroot_accord", "forge").begins_with("The Shared Flame"), "lantern quest crafts in order")
	check(progress.bag.get("accord_lantern", 0) == 1, "lantern exists once")
	var after_lantern: Dictionary = progress.bag.duplicate(true)
	check(not progress.craft("accord_lantern"), "duplicate craft rejected")
	check(progress.bag == after_lantern, "duplicate craft cannot mutate resources")
	check(progress.visit("underroot_archive", "machine").begins_with("A Machine Without a Maker"), "machine quest")
	check(progress.visit("underroot_accord", "marl").begins_with("What the Roots Remember"), "report quest")
	check(progress.objective() == "Accord survey complete (temporary)", "quest sequence completes")

	# Defeats and exchanges are one-shot operations.
	check(progress.record_defeat("brass_revenant"), "first defeat accepted")
	var coils := int(progress.bag.get("spring_coil", 0))
	check(not progress.record_defeat("brass_revenant"), "duplicate defeat rejected")
	check(int(progress.bag.get("spring_coil", 0)) == coils, "duplicate defeat grants no drop")
	check(progress.exchange("resin"), "first exchange accepted")
	var after_exchange: Dictionary = progress.bag.duplicate(true)
	check(not progress.exchange("resin"), "duplicate exchange rejected")
	check(progress.bag == after_exchange, "duplicate exchange cannot mutate resources")

	# The spare repair key can be granted once and consumed once.
	check(progress.grant_repair_key(), "repair key granted")
	check(not progress.grant_repair_key(), "duplicate repair key grant rejected")
	check(progress.consume_repair_key(), "repair key consumed")
	check(not progress.consume_repair_key(), "repair key cannot be consumed twice")
	check(progress.key_used and not progress.bag.has("repair_key"), "repair key remains spent")

	# Strict snapshot validation rejects malformed envelopes and event streams.
	check(Progress.replay(null) == null, "null snapshot rejected")
	check(Progress.replay({"schema": 1, "events": []}) == null, "missing snapshot field rejected")
	check(Progress.replay({"schema": 2, "events": [], "equipped": {}}) == null, "unknown schema rejected")
	check(Progress.replay({"schema": 1, "events": "bad", "equipped": {}}) == null, "non-array events rejected")
	check(Progress.replay({"schema": 1, "events": [["unknown"]], "equipped": {}}) == null, "unknown event rejected")
	check(Progress.replay({"schema": 1, "events": [["visit", "underroot_accord"]], "equipped": {}}) == null, "malformed visit rejected")
	check(Progress.replay({"schema": 1, "events": [["defeat", "brass_revenant"], ["defeat", "brass_revenant"]], "equipped": {}}) == null, "duplicate replay operation rejected")

	var rebuilt = Progress.replay(progress.snapshot())
	check(rebuilt != null, "valid snapshot replays")
	if rebuilt != null:
		check(rebuilt.journal == progress.journal, "replay preserves journal")
		check(rebuilt.bag == progress.bag, "replay rebuilds resource balances")
		check(rebuilt.done == progress.done, "replay rebuilds quest completion")
		check(rebuilt.collected == progress.collected, "replay rebuilds finite gathering")
		check(rebuilt.defeated == progress.defeated, "replay rebuilds defeats")
		check(rebuilt.exchanged == progress.exchanged, "replay rebuilds exchanges")
		check(rebuilt.key_used == progress.key_used, "replay rebuilds repair-key state")
	check(progress.consistent(), "live ledger is replay-consistent")

	if failures == 0:
		print("underroot_breadth_economy_smoke: %d checks, 0 failures" % checks)
	else:
		print("underroot_breadth_economy_smoke: %d failures" % failures)
	quit(1 if failures else 0)
