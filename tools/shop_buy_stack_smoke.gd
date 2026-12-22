extends SceneTree
## Wave 67: shop Buy was one unit per click, each click a full save and
## window rebuild — stocking 5 tonics meant 5 clicks/saves/chat lines
## (sell-all landed Wave 63; buy never got the mirror). A per-row "xN"
## button (N = up to 5, fewer when Chimes run short, non-gear only)
## buys the stack in one tap and one save at the same unit price — a
## bulk discount would erode the sell+1 price floor. Static checks,
## shop_sell_stack pattern; runtime clamp assert lives in tests.gd.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SHOP_BUY_STACK_FAIL: " + message)
func _initialize() -> void:
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	var windows := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var tests := FileAccess.get_file_as_string("res://scripts/tests.gd")
	_check(town.contains('func buy(id: String,merchant: String="",amount: int = 1) -> bool:'), "buy takes an amount, default 1 keeps old callers")
	_check(town.contains("var n := clampi(amount, 1, maxi(1, game.flags.coins / maxi(1, price)))"), "amount clamped to affordable, stale window cannot overspend")
	_check(town.contains("var total := price * n"), "stack costs unit price times count, no bulk discount")
	_check(town.contains("Items.add(game.flags, id, n)"), "whole stack lands in the bag at once")
	_check(town.contains('game.say("Bought %s x%d for %d Chimes"'), "stack purchase announced once with count and total")
	var buy_body := town.substr(town.find("func buy("), town.find("func sell(") - town.find("func buy("))
	_check(buy_body.count("game.save_game()") == 1, "one save for the whole stack")
	_check(buy_body.contains("game.flags.bag=before") and buy_body.contains("game.flags.coins+=total"), "save-failure rollback returns bag and full total")
	_check(buy_body.contains('return game._deny("Not enough Chimes")'), "cannot-afford-one deny kept")
	_check(windows.contains('_button(r, "Buy", func(): game.town.buy(id,npc), 64.0, game.flags.coins >= price)'), "single Buy button kept, sell-width")
	_check(windows.contains("var bulk := mini(5, game.flags.coins / maxi(1, price))"), "bulk label is the real affordable count, capped at 5")
	_check(windows.contains('if bulk > 1 and it.get("kind", "") != "gear":'), "bulk button only when it buys more than one, never gear")
	_check(windows.contains('_button(r, "x%d" % bulk, func(): game.town.buy(id, npc, bulk), 84.0)'), "xN button buys the stack")
	_check(windows.contains("var col_w := 250.0"), "shop rows narrow the text column so both buttons fit")
	_check(tests.contains('town.buy("potion_red", "", 99)'), "runtime clamp assert in tests.gd")
	print("SHOP_BUY_STACK_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
