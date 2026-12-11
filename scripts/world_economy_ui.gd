extends CanvasLayer
signal requested(packet: Dictionary)
signal trade_target(handle: String)
var panel: PanelContainer
var body: VBoxContainer
var status: Label
var heading: Label
var tabs: OptionButton
var state: Dictionary = {}
var trade: Dictionary = {}
var catalog: Dictionary = {}
var draft: Dictionary = {}
var draft_coins := 0
var nonce := ""

func _ready() -> void:
	layer = 26
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -190
	panel.offset_right = 190
	panel.offset_top = -220
	panel.offset_bottom = 220
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202d29")
	style.border_color = Color("bd9c65")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	var layout := VBoxContainer.new()
	panel.add_child(layout)
	heading = Label.new()
	heading.text = "BELLROOT / FIELD SATCHEL"
	heading.add_theme_color_override("font_color",Color("efcf86"))
	layout.add_child(heading)
	status = Label.new()
	status.text = "Loading your shared inventory..."
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status)
	tabs = OptionButton.new()
	for label in ["Inventory & gear","Merchant","Crafting","Trade"]:
		tabs.add_item(label)
	tabs.item_selected.connect(func(_i: int): _render())
	layout.add_child(tabs)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(340,290)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	var footer := HBoxContainer.new()
	layout.add_child(footer)
	_button(footer,"Refresh",func(): requested.emit({"type":"economy_get"}))
	_button(footer,"Close",func(): panel.hide())
	panel.hide()

func _button(parent: Node,label: String,callback: Callable,disabled: bool=false) -> void:
	var b := Button.new()
	b.text = label
	b.disabled = disabled
	b.pressed.connect(callback)
	parent.add_child(b)

func _label(value: String) -> void:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(l)

func _row() -> HBoxContainer:
	var r := HBoxContainer.new()
	body.add_child(r)
	return r

func _uuid() -> String:
	var hex := Crypto.new().generate_random_bytes(16).hex_encode()
	return "%s-%s-4%s-8%s-%s" % [hex.substr(0,8),hex.substr(8,4),hex.substr(13,3),hex.substr(17,3),hex.substr(20,12)]

func _action(action: String,extra: Dictionary) -> void:
	nonce = _uuid()
	var packet := {"type":"economy_action","action":action,"request_id":nonce}
	packet.merge(extra)
	requested.emit(packet)

func _trade_action(kind: String,extra: Dictionary={}) -> void:
	var packet := {"type":kind,"trade_id":trade.get("id",""),"revision":trade.get("revision",0)}
	packet.merge(extra)
	requested.emit(packet)

func _name(id: String) -> String:
	if id.is_empty():
		return "Unequipped"
	var item: Dictionary=catalog.get(id,{})
	var lifecycle:=str(item.get("status","active"))
	return str(item.get("name",id))+(" ("+lifecycle.capitalize()+")" if lifecycle!="active" else "")

func show_panel() -> void:
	panel.show()
	requested.emit({"type":"economy_get"})

func notice(value: String) -> void:
	status.text = value

func apply_state(data: Dictionary) -> void:
	state = data.duplicate(true)
	catalog.clear()
	for item in state.get("catalog",[]):
		catalog[str(item.get("id",""))] = item
	heading.text = "FIELD SATCHEL / %d BELLS" % int(state.get("coins",0))
	status.text = "%d / %d item stacks" % [state.get("inventory",{}).size(),int(state.get("capacity",60))]
	var professions: Dictionary = state.get("professions",{})
	for discipline in ["smithing","tailoring","gathering","cooking"]:
		if professions.has(discipline):
			var entry: Dictionary = professions[discipline]
			status.text += "\n%s: %s (%d mastery)" % [discipline.capitalize(),str(entry.get("rank","Novice")),int(entry.get("xp",0))]
	_render()

func apply_trade(data: Dictionary) -> void:
	var changed := str(trade.get("id","")) != str(data.get("id",""))
	trade = data.duplicate(true)
	if changed:
		draft = data.get("offer",{}).get("items",{}).duplicate(true)
		draft_coins = int(data.get("offer",{}).get("coins",0))
	tabs.select(3)
	panel.show()
	_render()

func close_trade(message: String) -> void:
	trade.clear()
	draft.clear()
	draft_coins = 0
	notice(message)
	_render()

func _offer_text(offer: Dictionary) -> String:
	var parts: Array[String] = ["%d Bells" % int(offer.get("coins",0))]
	for id in offer.get("items",{}):
		parts.append("%s x%d" % [_name(str(id)),int(offer.items[id])])
	return ", ".join(parts)

func _render() -> void:
	if body == null:
		return
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	var owned: Dictionary = state.get("inventory",{})
	var gear: Dictionary = state.get("equipment",{})
	var merchant := bool(state.get("merchant",false))
	match tabs.selected:
		0:
			_label("EQUIPPED")
			for slot in ["weapon","armour"]:
				var id := str(gear.get(slot,""))
				_label(slot.capitalize()+": "+_name(id))
				_button(body,"Unequip "+slot,func(): _action("unequip",{"slot":slot}),id.is_empty())
			var nourishment := int(state.get("provision_bonus",0))
			if nourishment > 0:
				_label("Nourished: +%d materials on your next gathering reward." % nourishment)
			_label("OWNED ITEMS")
			for id_value in owned:
				var id := str(id_value)
				var item: Dictionary = catalog.get(id,{})
				var count := int(owned[id])
				_label("%s x%d" % [_name(id),count])
				var r := _row()
				if item.get("kind","") in ["weapon","armour"]:
					_button(r,"Equip",func(): _action("equip",{"item_id":id}),id in gear.values())
				if bool(item.get("provision",false)) and int(item.get("provision_bonus",0)) > 0:
					_button(r,"Eat (+%d gather)" % int(item.provision_bonus),func(): _action("eat",{"item_id":id}),nourishment>0)
				if int(item.get("sell",0))>0:
					_button(r,"Sell %d Bells" % int(item.sell),func(): _action("sell",{"item_id":id,"quantity":1}),not merchant or (id in gear.values() and count<2))
		1:
			var quotes:Array=state.get("regional_quotes",[])
			if not quotes.is_empty():
				_label("REGIONAL COUNTER / LIVE QUOTES")
				for offer in quotes:
					var q:Dictionary=offer.duplicate(true)
					var price:int=int(q.get("unit_price",0))
					_label("%s / %d available" % [_name(str(q.get("item_id",""))),int(q.get("remaining",0))])
					_button(body,"Buy 1 / %d Bells (quote)" % price,func():_action("regional_buy",{"profile":q.profile,"item_id":q.item_id,"quantity":1,"quote":q.quote}),int(q.get("remaining",0))<=0 or int(state.get("coins",0))<price)
			_label("CHIMECROSS TRADING POST")
			if not merchant:
				_label("Return to the Chimecross arrival gate and refresh.")
			for stock in state.get("stock",[]):
				var id := str(stock.get("id",""))
				var item: Dictionary = catalog.get(id,{})
				var left := int(stock.get("remaining",0))
				var price := int(item.get("buy",0))
				_label("%s / %d available" % [_name(id),left])
				_button(body,"Buy 1 / %d Bells" % price,func(): _action("buy",{"item_id":id,"quantity":1}),not merchant or left<=0 or int(state.get("coins",0))<price)
		2:
			_label("CALLING & CULINARY RECIPES")
			var location:=str(state.get("crafting_location",""))
			if location!="":
				_label(location)
				if location=="Fen Masterwork Counter":
					_label("Fen masterworks and regional cooking require two Twin Sluices credits. Buy and sell in Chimecross.")
			for recipe in state.get("recipes",[]):
				var id := str(recipe.get("id",""))
				var costs: Array[String] = ["%d Bells" % int(recipe.get("coins",0))]
				var available := bool(recipe.get("available_here",merchant)) and int(state.get("coins",0))>=int(recipe.get("coins",0))
				for mat in recipe.get("materials",{}):
					var need := int(recipe.materials[mat])
					costs.append("%s %d/%d" % [_name(str(mat)),int(owned.get(mat,0)),need])
					if int(owned.get(mat,0))<need:
						available = false
				if str(recipe.get("profession",""))=="cooking":
					var required:=int(recipe.get("mastery",0))
					var station:="Fen Masterwork Counter" if recipe.get("station","")=="willowmere_fen" else "Chimecross Trading Post"
					_label("Cooking / %d mastery / %s" % [required,station])
					available = available and bool(recipe.get("mastery_met",false))
				_label(_name(id)+" / "+", ".join(costs))
				_button(body,"Craft",func(): _action("craft",{"item_id":id}),not available)
		3:
			if trade.is_empty():
				_label("Invite a nearby adventurer. Both offers must be confirmed; no items move until settlement.")
				var entry := LineEdit.new()
				entry.placeholder_text = "Nearby character name"
				body.add_child(entry)
				_button(body,"Request trade",func(): trade_target.emit(entry.text.strip_edges()))
				return
			_label("TRADE WITH "+str(trade.get("partner","")))
			var phase := str(trade.get("phase",""))
			_label("Your offer: "+_offer_text(trade.get("offer",{})))
			_label("Their offer: "+_offer_text(trade.get("other_offer",{})))
			if phase=="invite":
				_button(body,"Accept invitation",func(): _trade_action("trade_accept"),not bool(trade.get("can_accept",false)))
			elif phase=="offer":
				var amount := SpinBox.new()
				amount.max_value = mini(100000,int(state.get("coins",0)))
				amount.value = mini(draft_coins,int(amount.max_value))
				amount.value_changed.connect(func(v: float): draft_coins=int(v))
				body.add_child(amount)
				_label("Draft Bells")
				for id_value in owned:
					var id := str(id_value)
					var item: Dictionary = catalog.get(id,{})
					if item.is_empty() or int(item.get("tier",-1))==0 or item.get("status","active")!="active":
						continue
					var count := int(owned[id])-(1 if id in gear.values() else 0)
					if count<=0:
						continue
					var r := _row()
					var label := Label.new()
					label.text = "%s: %d" % [_name(id),int(draft.get(id,0))]
					r.add_child(label)
					_button(r,"+",func():
						if draft.has(id) or draft.size()<8:
							draft[id]=mini(mini(count,99),int(draft.get(id,0))+1)
							label.text="%s: %d" % [_name(id),int(draft[id])])
					_button(r,"-",func():
						var n := maxi(0,int(draft.get(id,0))-1)
						if n==0:
							draft.erase(id)
						else:
							draft[id]=n
						label.text="%s: %d" % [_name(id),n])
				_button(body,"Update offer",func(): _trade_action("trade_offer",{"offer":{"coins":draft_coins,"items":draft.duplicate(true)}}))
				_label("You: "+("confirmed" if trade.get("confirmed",false) else "not confirmed")+" / Partner: "+("confirmed" if trade.get("other_confirmed",false) else "not confirmed"))
				_button(body,"Confirm displayed offers",func(): _trade_action("trade_confirm"),bool(trade.get("confirmed",false)))
			else:
				_label("Settling both inventories...")
			_button(body,"Cancel trade",func(): _trade_action("trade_cancel"),phase=="settling")
