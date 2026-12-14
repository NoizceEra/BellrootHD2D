## Item bank behind Ledger's conversation, drawn using the common town UI.
const Items := preload("res://scripts/items.gd")
const Bank := preload("res://scripts/bank.gd")
const PAGE_SIZE := 6

static func build(window: Node) -> void:
	var depositing: bool = window.tab == 0
	var flags: Dictionary = window.game.flags
	var bank := Bank.snapshot(flags)
	var tabs: HBoxContainer = window._row(window.body, 6)
	window._button(tabs, "Deposit", func(): _set_tab(window, 0), 142.0, not depositing)
	window._button(tabs, "Withdraw", func(): _set_tab(window, 1), 142.0, depositing)
	window._text(window.body, "%d / %d stacks used. Up to %d items per stack." % [bank.size(), Bank.STACKS, Bank.STACK_LIMIT],
		14, Color("ffe08a"), 298.0)
	window._text(window.body, "Chimes use a separate balance. Equipped gear and story materials stay with you.",
		13, Color("c8c0e0"), 298.0)
	_chime_row(window, depositing)
	var ids: Array = []
	for id: String in Items.ITEMS:
		if (Bank.carried(flags, id) if depositing else int(bank.get(id, 0))) > 0:
			ids.append(id)
	ids.sort_custom(func(a: String, b: String): return Items.ITEMS[a].name.naturalnocasecmp_to(Items.ITEMS[b].name) < 0)
	var pages := maxi(1, ceili(float(ids.size()) / PAGE_SIZE))
	window.page = clampi(window.page, 0, pages - 1)
	if ids.is_empty():
		window._text(window.body, "No items to deposit." if depositing else "No stored items.", 15)
		return
	for id in ids.slice(window.page * PAGE_SIZE, (window.page + 1) * PAGE_SIZE):
		_item_row(window, id, depositing)
	if pages > 1:
		var nav: HBoxContainer = window._row(window.body)
		window._button(nav, "<", func(): _change_page(window, -1), 44.0, window.page > 0)
		window._text(nav, "Page %d / %d" % [window.page + 1, pages], 14)
		window._button(nav, ">", func(): _change_page(window, 1), 44.0, window.page + 1 < pages)

static func _item_row(window: Node, id: String, depositing: bool) -> void:
	var flags: Dictionary = window.game.flags
	var carried := Bank.carried(flags, id)
	var stored := Bank.stored(flags, id)
	var available := carried if depositing else stored
	var room := Bank.deposit_room(flags, id) if depositing else Bank.SAFE_COUNT - carried
	var row: HBoxContainer = window._row(window.body, 6)
	var pic: TextureRect = window.hud.picture(Items.ITEMS[id].icon, 28)
	row.add_child(pic)
	var detail: VBoxContainer = window._col(row, 139.0, 0)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_label: Label = window._text(detail, Items.ITEMS[id].name, 14, Color("f4ead4"))
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text = Items.ITEMS[id].name
	window._text(detail, "%d carried / %d stored" % [carried, stored], 12, Color("c8c0e0"))
	var max_move := mini(available, room)
	window._button(row, "1", func(): _move(window, id, 1, depositing), 43.0, max_move > 0)
	window._button(row, "All" if max_move == available else "Fill",
		func(): _move(window, id, max_move, depositing), 54.0, max_move > 1)

static func _set_tab(window: Node, tab: int) -> void:
	window.tab = tab
	window.page = 0

static func _change_page(window: Node, delta: int) -> void:
	window.page += delta

static func _move(window: Node, id: String, amount: int, depositing: bool) -> void:
	var game: Node = window.game
	var success := Bank.deposit(game.flags, id, amount) if depositing else Bank.withdraw(game.flags, id, amount)
	if success:
		game.sfx.play("ui_confirm")
		game.save_game()



static func _chime_row(window: Node, depositing: bool) -> void:
	var flags: Dictionary = window.game.flags
	var carried := Bank.chimes_carried(flags)
	var stored := Bank.chimes_stored(flags)
	var limit := Bank.chimes_transfer_limit(flags, depositing)
	var row: HBoxContainer = window._row(window.body, 6)
	var pic: TextureRect = window.hud.picture("coin", 28)
	row.add_child(pic)
	var detail: VBoxContainer = window._col(row, 139.0, 0)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	window._text(detail, "Chimes", 15, Color("ffe08a"))
	window._text(detail, "%d carried / %d stored" % [carried, stored], 12, Color("c8c0e0"))
	window._button(row, "1", func(): _move_chimes(window, 1, depositing), 43.0, limit > 0)
	window._button(row, "All" if limit == (carried if depositing else stored) else "Fill",
		func(): _move_chimes(window, limit, depositing), 54.0, limit > 1)

static func _move_chimes(window: Node, amount: int, depositing: bool) -> void:
	var game: Node = window.game
	var success := Bank.deposit_chimes(game.flags, amount) if depositing else Bank.withdraw_chimes(game.flags, amount)
	if success:
		game.sfx.play("ui_confirm")
		game.save_game()
