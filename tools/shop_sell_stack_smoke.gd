extends SceneTree
## Wave 63: shop Sell was one unit per click, each click a full save and
## window rebuild — selling a 12-stack meant 12 clicks/saves/chat lines.
## A per-stack "All xN" button (bank 1/All pattern) sells the stack in
## one tap and one save, at the same 40% unit price. Static checks,
## shift_run_mp_hint pattern; runtime stack assert lives in tests.gd.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SHOP_SELL_STACK_FAIL: " + message)
func _initialize() -> void:
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	var windows := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var items := FileAccess.get_file_as_string("res://scripts/items.gd")
	var tests := FileAccess.get_file_as_string("res://scripts/tests.gd")
	_check(town.contains("func sell(id: String, amount: int = 1) -> bool:"), "sell takes an amount, default 1 keeps old callers")
	_check(town.contains("var n := clampi(amount, 1, held)") and town.contains("if held < 1:"), "amount clamped to held, stale window cannot oversell")
	_check(town.contains("var value:=Items.sell_price(id) * n"), "stack pays unit price times count")
	_check(town.contains("Items.add(game.flags, id, -n)"), "whole stack leaves the bag at once")
	_check(town.contains('game.say("Sold %s x%d for %d Chimes"'), "stack sale announced once with count and total")
	var sell_body := town.substr(town.find("func sell("), town.find("func buyback(") - town.find("func sell(")) # W68 buyback sits between sell and craft
	_check(sell_body.count("game.save_game()") == 1, "one save for the whole stack")
	_check(sell_body.contains("game.flags.bag=before"), "save-failure rollback kept")
	_check(windows.contains('var held := Items.count(game.flags, id)'), "sell row reads held count")
	_check(windows.contains('_button(r, "Sell", func(): game.town.sell(id), 64.0)'), "single Sell button kept")
	_check(windows.contains('if held > 1:'), "All button only on real stacks")
	_check(windows.contains('_button(r, "All x%d" % held, func(): game.town.sell(id, held), 84.0)'), "All xN button sells the stack")
	_check(windows.contains("var col_w := 250.0"), "shop rows narrow the text column so both buttons fit (W67 buy xN)")
	_check(items.contains("sell_price"), "sell price source present")
	_check(not town.contains("sell_price(id) * n *"), "no price multiplier drift")
	_check(tests.contains('town.sell("potion_red", 99)'), "runtime clamp assert in tests.gd")
	print("SHOP_SELL_STACK_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
