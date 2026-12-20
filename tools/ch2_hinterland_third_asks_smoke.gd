extends SceneTree
## Chapter II Inner Roads depth (wave 15): third asks for the nine
## hinterland residents (Willowmere marsh trio, Cloudgrove sky trio,
## woodland trio). Each already gave a first errand, an oral history
## and a second errand; now each gives a third, chain-gated on
## their second ask being complete, carrying a kindness the other
## way around (woodland -> marsh -> sky) with no pairing repeated
## from the first or second errand. State is flags.chests keys only
## (ch2hr_ask3_/met3_/done3_); no save-format change, no new voices
## (lore.gd untouched). Cozy, ends on light, Chorlings never caged,
## no mystery answered.
## Run: godot --headless --path . --script res://tools/ch2_hinterland_third_asks_smoke.gd
const Residents = preload("res://scripts/hinterland_residents.gd")
const Items = preload("res://scripts/items.gd")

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

## Drive one resident through first errand + testimony + second ask.
func complete_second(game: Game, id: String) -> void:
	Residents.converse(game, id) # first offer -> seeking
	game.flags.chests.append(Residents.record(Residents.RESIDENTS[id].target))
	Residents.converse(game, id) # first ready -> complete + reward
	Residents.converse(game, id) # testimony
	Residents.converse(game, id) # second offer -> seeking
	Residents.converse(game, Residents.SECOND[id].target) # second met
	Residents.converse(game, id) # second ready -> complete + reward

func _initialize() -> void: call_deferred("run")

func run() -> void:
	var game := Game.new()
	root.add_child(game)
	check(Residents.THIRD.size() == 9, "nine third asks")
	var targets := {}
	for id in Residents.THIRD:
		var t: Dictionary = Residents.THIRD[id]
		check(Residents.RESIDENTS.has(id), "giver is a resident " + id)
		check(Residents.RESIDENTS.has(t.target), "target is a resident " + id)
		check(t.target != id, "no self errand " + id)
		check(not targets.has(t.target), "target visited once " + t.target)
		targets[t.target] = id
		check(Residents.RESIDENTS[id].target != t.target, "first pairing not repeated " + id)
		check(Residents.SECOND[id].target != t.target, "second pairing not repeated " + id)
		check(Items.ITEMS.has(t.material), "real reward item " + id)
		check(int(t.count) > 0 and int(t.coins) > 0, "positive reward " + id)
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(str(t[field]).length() > 20, "copy present " + id + " " + field)
			var copy := str(t[field]).to_lower()
			for banned in ["cage", "caged", "owned", "listener", "wall builder"]:
				check(not copy.contains(banned), "cozy copy " + id + " " + field + " " + banned)
	check(targets.size() == 9, "ring covers every resident")

	for id in Residents.THIRD:
		var t: Dictionary = Residents.THIRD[id]
		fresh(game)
		check(Residents.third_state(game.flags, id) == "locked", "locked before first " + id)
		Residents.converse(game, id) # first accepted
		check(Residents.third_state(game.flags, id) == "locked", "locked while first seeking " + id)
		game.flags.chests.append(Residents.record(Residents.RESIDENTS[id].target))
		Residents.converse(game, id) # first complete
		check(Residents.third_state(game.flags, id) == "locked", "locked before testimony " + id)
		Residents.converse(game, id) # testimony
		check(Residents.second_state(game.flags, id) == "offer", "second offered " + id)
		check(Residents.third_state(game.flags, id) == "locked", "locked while second offered " + id)
		Residents.converse(game, id) # second accepted
		check(Residents.third_state(game.flags, id) == "locked", "locked while second seeking " + id)
		Residents.converse(game, Residents.SECOND[id].target) # second met
		check(Residents.third_state(game.flags, id) == "locked", "locked while second ready " + id)
		Residents.converse(game, id) # second complete
		check(Residents.second_state(game.flags, id) == "complete", "second complete " + id)
		check(Residents.third_state(game.flags, id) == "offer", "third offered after second " + id)
		# Offer rollback on save failure.
		game.save_ok = false
		Residents.converse(game, id)
		check(Residents.third_state(game.flags, id) == "offer", "offer rollback " + id)
		game.save_ok = true
		Residents.converse(game, id)
		check(Residents.third_state(game.flags, id) == "seeking", "third accepted " + id)
		check(t.title in game.spoken, "third title spoken " + id)
		var coins_before: int = game.flags.coins
		Residents.converse(game, id)
		check(game.spoken.contains(t.remind), "remind spoken " + id)
		check(game.flags.coins == coins_before, "no unearned payout " + id)
		# Target talk lands the kindness, with rollback.
		game.save_ok = false
		Residents.converse(game, t.target)
		check(Residents.third_state(game.flags, id) == "seeking", "met rollback " + id)
		game.save_ok = true
		Residents.converse(game, t.target)
		check(Residents.third_state(game.flags, id) == "ready", "target met " + id)
		check(game.spoken.contains(t.target_line), "target line spoken " + id)
		# Reward exactly once, with rollback.
		game.save_ok = false
		Residents.converse(game, id)
		check(Residents.third_state(game.flags, id) == "ready" and game.flags.coins == coins_before, "reward rollback " + id)
		game.save_ok = true
		Residents.converse(game, id)
		check(Residents.third_state(game.flags, id) == "complete", "third complete " + id)
		check(game.flags.coins == coins_before + int(t.coins), "coins paid " + id)
		check(Items.count(game.flags, t.material) >= int(t.count), "material paid " + id)
		var paid_coins: int = game.flags.coins
		Residents.converse(game, id)
		check(game.flags.coins == paid_coins, "no repeat payout " + id)
		# Wave 20: that talk accepts the giver's fourth ask instead
		# of repeating the third done line.
		check(Residents.fourth_state(game.flags, id) == "seeking",
			"fourth ask offered after third " + id)
		check(game.spoken.contains(Residents.FOURTH[id].title),
			"fourth title spoken " + id)
		# Only this giver's ch2hr_ third-ask keys were added.
		for key in game.flags.chests:
			if str(key).begins_with("ch2hr_") and ("3_" in str(key)):
				check(str(key) in [Residents.third_ask(id), Residents.third_met(id), Residents.third_done(id)], "only own ch2hr third keys " + id)
		# Save-safety: no new top-level flag fields were introduced.
		check(game.flags.keys().size() == 4, "no new save fields " + id)

	# Full ring: complete every chain through the second ask, then
	# walk all nine third asks in ring order in one save.
	fresh(game)
	for id in Residents.THIRD:
		complete_second(game, id)
	for id in Residents.THIRD:
		check(Residents.third_state(game.flags, id) == "offer", "ring offer " + id)
	for id in Residents.THIRD:
		Residents.converse(game, id)
		Residents.converse(game, Residents.THIRD[id].target)
		Residents.converse(game, id)
		check(Residents.third_state(game.flags, id) == "complete", "ring complete " + id)
	check(game.flags.testimonies.size() == 9, "nine testimonies kept")

	game.queue_free()
	await process_frame
	print("CH2_HINTERLAND_THIRD_ASKS ", checks, " passed; ", failures, " failures")
	quit(0 if failures == 0 else 1)
