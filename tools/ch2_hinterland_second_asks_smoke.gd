extends SceneTree
## Chapter II Inner Roads depth (wave 11): second asks for the nine
## hinterland residents (Willowmere marsh trio, Cloudgrove sky trio,
## woodland trio). Each already gave one errand plus an oral
## history; now each gives a second errand, chain-gated on their
## first request being complete AND their testimony heard, carrying
## a kindness across woodland -> sky -> marsh in one ring with no
## repeated pairing. State is flags.chests keys only (ch2hr_);
## no save-format change, no new voices (lore.gd untouched).
## Cozy, ends on light, Chorlings never caged, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch2_hinterland_second_asks_smoke.gd
const Residents = preload("res://scripts/hinterland_residents.gd")
const Items = preload("res://scripts/items.gd")
const Lore = preload("res://scripts/lore.gd")

class Game:
	extends Node
	var shared_presence: Node
	var flags: Dictionary = {"chests": [], "bag": {}, "coins": 0, "testimonies": []}
	var save_ok := true
	var spoken := ""
	func save_game() -> bool: return save_ok
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message
	func record_testimony(id: String) -> bool:
		if id in flags.testimonies: return false
		flags.testimonies.append(id); return true

var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func fresh(game: Game) -> void:
	game.flags = {"chests": [], "bag": {}, "coins": 0, "testimonies": []}
	game.save_ok = true
	game.spoken = ""

## Drive one resident through first errand + testimony via converse.
func complete_first(game: Game, id: String) -> void:
	Residents.converse(game, id) # offer -> seeking
	game.flags.chests.append(Residents.record(Residents.RESIDENTS[id].target))
	Residents.converse(game, id) # ready -> complete + reward
	Residents.converse(game, id) # testimony

func _initialize() -> void: call_deferred("run")

func run() -> void:
	var game := Game.new()
	root.add_child(game)
	check(Residents.SECOND.size() == 9, "nine second asks")
	var targets := {}
	for id in Residents.SECOND:
		var s: Dictionary = Residents.SECOND[id]
		check(Residents.RESIDENTS.has(id), "giver is a resident " + id)
		check(Residents.RESIDENTS.has(s.target), "target is a resident " + id)
		check(s.target != id, "no self errand " + id)
		check(not targets.has(s.target), "target visited once " + s.target)
		targets[s.target] = id
		check(Residents.RESIDENTS[id].target != s.target, "pairing not repeated " + id)
		check(Items.ITEMS.has(s.material), "real reward item " + id)
		check(int(s.count) > 0 and int(s.coins) > 0, "positive reward " + id)
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(str(s[field]).length() > 20, "copy present " + id + " " + field)
		check(Lore.VOICES.has(Residents.voice_id(id)), "voice exists " + id)
	check(targets.size() == 9, "ring covers every resident")

	for id in Residents.SECOND:
		var s: Dictionary = Residents.SECOND[id]
		fresh(game)
		check(Residents.second_state(game.flags, id) == "locked", "locked before first " + id)
		Residents.converse(game, id)
		check(Residents.state(game.flags, id) == "seeking", "first accepted " + id)
		check(Residents.second_state(game.flags, id) == "locked", "locked while seeking " + id)
		game.flags.chests.append(Residents.record(Residents.RESIDENTS[id].target))
		Residents.converse(game, id)
		check(Residents.state(game.flags, id) == "complete", "first complete " + id)
		check(Residents.second_state(game.flags, id) == "locked", "locked before testimony " + id)
		Residents.converse(game, id)
		check(Residents.voice_id(id) in game.flags.testimonies, "testimony heard " + id)
		check(Residents.second_state(game.flags, id) == "offer", "second offered after testimony " + id)
		# Offer rollback on save failure.
		game.save_ok = false
		Residents.converse(game, id)
		check(Residents.second_state(game.flags, id) == "offer", "offer rollback " + id)
		game.save_ok = true
		Residents.converse(game, id)
		check(Residents.second_state(game.flags, id) == "seeking", "second accepted " + id)
		check(s.title in game.spoken, "second title spoken " + id)
		var coins_before: int = game.flags.coins
		Residents.converse(game, id)
		check(game.spoken.contains(s.remind), "remind spoken " + id)
		check(game.flags.coins == coins_before, "no unearned payout " + id)
		# Target talk lands the kindness, with rollback.
		game.save_ok = false
		Residents.converse(game, s.target)
		check(Residents.second_state(game.flags, id) == "seeking", "met rollback " + id)
		game.save_ok = true
		Residents.converse(game, s.target)
		check(Residents.second_state(game.flags, id) == "ready", "target met " + id)
		check(game.spoken.contains(s.target_line), "target line spoken " + id)
		# Reward exactly once, with rollback.
		game.save_ok = false
		Residents.converse(game, id)
		check(Residents.second_state(game.flags, id) == "ready" and game.flags.coins == coins_before, "reward rollback " + id)
		game.save_ok = true
		Residents.converse(game, id)
		check(Residents.second_state(game.flags, id) == "complete", "second complete " + id)
		check(game.flags.coins == coins_before + int(s.coins), "coins paid " + id)
		check(Items.count(game.flags, s.material) >= int(s.count), "material paid " + id)
		var paid_coins: int = game.flags.coins
		Residents.converse(game, id)
		check(game.flags.coins == paid_coins, "no repeat payout " + id)
		# Wave 15: once the second ask completes, the next talk
		# offers the resident's third ask instead of repeating done.
		check(Residents.third_state(game.flags, id) == "seeking", "third accepted after second " + id)
		check(game.spoken.contains(Residents.THIRD[id].title), "third title spoken " + id)
		# Only ch2hr_ keys were added for the second ask.
		for key in game.flags.chests:
			if str(key).begins_with("ch2hr_"):
				check(str(key) in [Residents.second_ask(id), Residents.second_met(id), Residents.second_done(id), Residents.third_ask(id)], "only own ch2hr keys " + id)

	# Full ring: complete every first errand, then walk all nine
	# second asks in ring order in one save.
	fresh(game)
	for id in Residents.SECOND:
		complete_first(game, id)
	for id in Residents.SECOND:
		check(Residents.second_state(game.flags, id) == "offer", "ring offer " + id)
	for id in Residents.SECOND:
		Residents.converse(game, id)
		Residents.converse(game, Residents.SECOND[id].target)
		Residents.converse(game, id)
		check(Residents.second_state(game.flags, id) == "complete", "ring complete " + id)
	check(game.flags.testimonies.size() == 9, "nine testimonies kept")

	game.queue_free()
	await process_frame
	print("CH2_HINTERLAND_SECOND_ASKS ", checks, " passed; ", failures, " failures")
	quit(0 if failures == 0 else 1)
