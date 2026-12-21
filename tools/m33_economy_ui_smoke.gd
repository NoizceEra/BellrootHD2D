extends SceneTree
const World = preload("res://scripts/world_presence.gd")
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("M33_UI_FAIL: "+message)
		quit(1)
	return ok
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world.commission_enabled=true
	world._attach_economy()
	await process_frame
	var ui: Variant = world.economy_ui
	ui.show_panel()
	var sent := [{}]
	ui.requested.connect(func(packet: Dictionary): sent[0]=packet)
	world._receive({"type":"economy_state","coins":50,"capacity":60,"merchant":true,"inventory":{"w_hammer0":1,"root_fibre":2},"equipment":{"weapon":"w_hammer0","armour":""},"catalog":[{"id":"w_hammer0","name":"Apprentice Hammer","kind":"weapon","tier":0},{"id":"root_fibre","name":"Root Fibre","kind":"material","buy":4,"sell":1},{"id":"w_hammer1","name":"Silverpeal Hammer","kind":"weapon","tier":1},{"id":"w_hammer2","name":"Chorus Hammer","kind":"weapon","tier":2},{"id":"driftglass","name":"Driftglass","kind":"material","sell":5}],"recipes":[{"id":"w_hammer1","coins":6,"materials":{"root_fibre":2},"known":true},{"id":"w_hammer2","known":false,"hint":"driftglass","available_here":false}],"stock":[{"id":"root_fibre","remaining":100}]})
	if not _check(ui.panel.visible and ui.heading.text.contains("50 BELLS"),"inventory panel"):
		return
	ui.tabs.select(1)
	ui._render()
	var buy: Button = null
	for child in ui.body.get_children():
		if child is Button and child.text.begins_with("Buy"):
			buy=child
	if not _check(buy!=null and not buy.disabled,"merchant"):
		return
	buy.pressed.emit()
	if not _check(sent[0].get("action")=="buy" and sent[0].get("request_id","").length()==36,"purchase nonce"):
		return
	ui.tabs.select(2)
	ui._render()
	var craft: Button = null
	for child in ui.body.get_children():
		if child is Button and child.text=="Craft x1" and not child.disabled:
			craft=child
	if not _check(craft!=null and not craft.disabled,"crafting"):
		return
	craft.pressed.emit()
	if not _check(sent[0].get("action")=="craft" and int(sent[0].get("quantity",0))==1,"batch craft packet quantity"):
		return
	ui.craft_quantity=2
	ui._render()
	var batch_blocked := false
	for child in ui.body.get_children():
		if child is Button and child.text=="Craft x2" and child.disabled:
			batch_blocked=true
	if not _check(batch_blocked,"batch availability scales with quantity"):
		return
	ui.craft_quantity=1
	ui._render()
	var undiscovered := false
	var locked_craft := false
	for child in ui.body.get_children():
		if child is Label and child.text.contains("Undiscovered recipe") and child.text.contains("Driftglass"):
			undiscovered=true
		if child is Button and child.text=="Craft" and child.disabled:
			locked_craft=true
	if not _check(undiscovered and locked_craft,"undiscovered recipe locked with hint"):
		return
	world._receive({"type":"economy_state","coins":50,"capacity":60,"merchant":true,"inventory":{"w_hammer1":2},"equipment":{"weapon":"w_hammer1","armour":""},"catalog":[{"id":"w_hammer1","name":"Silverpeal Hammer","kind":"weapon","tier":1,"sell":12,"salvage":{"root_fibre":1},"salvage_available_here":true},{"id":"root_fibre","name":"Root Fibre","kind":"material","sell":1,"salvage":{},"salvage_available_here":false}],"recipes":[],"stock":[]})
	ui.tabs.select(0)
	ui._render()
	var salvage_btn: Button = null
	var stack: Array = [ui.body]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button and node.text.begins_with("Salvage"):
			salvage_btn=node
		for child in node.get_children():
			stack.append(child)
	if not _check(salvage_btn!=null and not salvage_btn.disabled and salvage_btn.text.contains("Root Fibre x1"),"salvage preview at workshop"):
		return
	salvage_btn.pressed.emit()
	if not _check(sent[0].get("action")=="salvage" and sent[0].get("item_id")=="w_hammer1" and int(sent[0].get("quantity",0))==1 and sent[0].get("request_id","").length()==36,"salvage packet"):
		return
	world._receive({"type":"economy_state","coins":50,"capacity":60,"merchant":true,"inventory":{"w_hammer1":2,"driftglass":1},"equipment":{"weapon":"w_hammer1","armour":""},"catalog":[{"id":"w_hammer1","name":"Silverpeal Hammer","kind":"weapon","tier":1}],"recipes":[{"id":"w_hammer2","known":true,"coins":14,"materials":{"driftglass":1}}],"stock":[],"learned_recipes":[{"id":"w_hammer2","name":"Chorus Hammer"}]})
	if not _check(ui.heading.text.contains("50 BELLS"),"recipe-learned state applies"):
		return
	world._receive({"type":"trade_state","id":"qa","phase":"offer","revision":2,"partner":"Fern","offer":{"coins":0,"items":{}},"other_offer":{"coins":5,"items":{}}})
	if not _check(ui.tabs.selected==3 and ui.trade.revision==2,"private trade panel"):
		return
	world._receive({"type":"trade_closed","notice":"Trade completed."})
	if not _check(ui.trade.is_empty(),"trade cleanup"):
		return
	# Commission panel (#570 server, client wired here): invite accept,
	# requester terms offer, quote breakdown, confirm, close, junk packet.
	world._receive({"type":"commission_state","id":"c1","phase":"invite","revision":0,"partner":"Moss","role":"crafter","can_accept":true,"terms":null,"quote":null,"confirmed":false,"other_confirmed":false})
	if not _check(ui.tabs.selected==4 and ui.commission.role=="crafter","commission invite panel"):
		return
	var accept_btn: Button = null
	for child in ui.body.get_children():
		if child is Button and child.text=="Accept commission":
			accept_btn=child
	if not _check(accept_btn!=null,"commission accept button"):
		return
	accept_btn.pressed.emit()
	if not _check(sent[0].get("type")=="commission_accept" and sent[0].get("commission_id")=="c1","commission accept packet"):
		return
	world._receive({"type":"economy_state","coins":200,"capacity":60,"merchant":true,"inventory":{"driftglass":2},"equipment":{"weapon":"","armour":""},"catalog":[{"id":"w_bow2","name":"Chorus Bow","kind":"weapon","tier":2},{"id":"driftglass","name":"Driftglass","kind":"material"}],"recipes":[{"id":"w_bow2","known":false,"hint":"driftglass"}],"stock":[]})
	world._receive({"type":"commission_state","id":"c1","phase":"terms","revision":1,"partner":"Fern","role":"requester","can_accept":false,"terms":null,"quote":null,"confirmed":false,"other_confirmed":false})
	var offer_btn: Button = null
	var confirm_btn: Button = null
	for child in ui.body.get_children():
		if child is Button and child.text=="Offer terms":
			offer_btn=child
		if child is Button and child.text=="Confirm displayed terms":
			confirm_btn=child
	if not _check(offer_btn!=null and confirm_btn!=null and confirm_btn.disabled,"terms offer before quote, confirm locked"):
		return
	ui.commission_quantity=2
	ui.commission_fee=50
	offer_btn.pressed.emit()
	if not _check(sent[0].get("type")=="commission_terms" and sent[0].get("item_id")=="w_bow2" and int(sent[0].get("quantity",0))==2 and int(sent[0].get("fee",0))==50 and int(sent[0].get("revision",0))==1,"commission terms packet"):
		return
	world._receive({"type":"commission_state","id":"c1","phase":"terms","revision":2,"partner":"Fern","role":"requester","can_accept":false,"terms":{"item_id":"w_bow2","quantity":2,"fee":50},"quote":{"item_id":"w_bow2","name":"Chorus Bow","quantity":2,"materials":{"driftglass":2},"recipe_coins":24,"fee":50,"total_coins":74},"confirmed":false,"other_confirmed":true})
	var quote_seen := false
	confirm_btn = null
	for child in ui.body.get_children():
		if child is Label and child.text.contains("74 Bells"):
			quote_seen=true
		if child is Label and child.text.contains("you hold 2"):
			quote_seen=quote_seen and true
		if child is Button and child.text=="Confirm displayed terms":
			confirm_btn=child
	if not _check(quote_seen and confirm_btn!=null and not confirm_btn.disabled,"quote breakdown + confirm unlocked"):
		return
	confirm_btn.pressed.emit()
	if not _check(sent[0].get("type")=="commission_confirm" and int(sent[0].get("revision",0))==2,"commission confirm packet"):
		return
	world._receive({"type":"commission_state","id":7,"phase":["terms"],"revision":"x","partner":null,"role":{},"can_accept":"yes","terms":"junk","quote":[1],"confirmed":"yes","other_confirmed":1})
	if not _check(ui.commission.terms.is_empty() and ui.commission.quote.is_empty() and not ui.commission.confirmed and not ui.commission.can_accept,"junk commission packet normalized"):
		return
	world._receive({"type":"commission_closed","notice":"Commission completed."})
	if not _check(ui.commission.is_empty(),"commission cleanup"):
		return
	world.queue_free()
	await process_frame
	print("M33_ECONOMY_UI_SMOKE_PASS")
	quit(0)
