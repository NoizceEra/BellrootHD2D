extends SceneTree
## Wave 68: a misclicked Sell / All xN was final — no buyback existed,
## and most sold gear/materials are not in merchant stock to rebuy (and
## rebuying pays full value for a 40% sale). The town now remembers the
## last sold batch for the session and offers it back at the exact sell
## proceeds: sell -> buyback -> sell nets zero, so the economy cannot
## mint. Static checks, shop_buy_stack pattern; runtime asserts in
## tests.gd (buyback restores, clears, re-sell nets zero).
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SHOP_BUYBACK_FAIL: " + message)
func _initialize() -> void:
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	var windows := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var tests := FileAccess.get_file_as_string("res://scripts/tests.gd")
	_check(town.contains("var last_sold := {}"), "session-only last sold batch, no save-schema change")
	_check(town.contains('last_sold = {"id": id, "n": n, "total": value}'), "sale records id, count and exact proceeds")
	_check(town.contains('if last_sold.get("id", "") == id:'), "repeat sales of the same item merge into one batch")
	_check(town.contains("func buyback() -> bool:"), "buyback verb exists")
	var body := town.substr(town.find("func buyback("), town.find("func craft(") - town.find("func buyback("))
	_check(body.contains("var total: int = last_sold.total"), "buyback price is the exact sell proceeds, no markup or discount")
	_check(body.contains('return game._deny("Not enough Chimes to buy that back")'), "cannot-afford deny is plain")
	_check(body.contains("Items.add(game.flags, last_sold.id, last_sold.n)"), "whole batch returns to the bag, gear included")
	_check(body.count("game.save_game()") == 1, "one save for the whole buyback")
	_check(body.contains("game.flags.bag=before") and body.contains("game.flags.coins+=total"), "save-failure rollback returns bag and Chimes")
	_check(body.contains("last_sold = {}"), "batch clears on use, cannot buy back twice")
	_check(body.contains('game.say("Bought back %s x%d for %d Chimes"'), "buyback announced once with count and total")
	_check(windows.contains("if tab == 1 and not game.town.last_sold.is_empty():"), "buyback row tops the Sell tab only when a batch exists")
	_check(windows.contains('_button(br, "Buy back", func(): game.town.buyback(), 84.0, game.flags.coins >= sold.total)'), "Buy back button wired, disabled when Chimes run short")
	_check(windows.contains('_text(bc, "Sold by mistake?", 16, Color("ffd84a"))'), "row explains itself in plain words")
	_check(tests.contains('town.buyback() and f.coins == 975'), "runtime buyback assert in tests.gd")
	_check(tests.contains("check(not town.buyback()"), "runtime batch-clears assert in tests.gd")
	print("SHOP_BUYBACK_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
