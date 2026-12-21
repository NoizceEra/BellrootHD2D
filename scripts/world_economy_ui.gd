extends CanvasLayer
signal requested(packet: Dictionary)
signal trade_target(handle: String)
signal commission_target(handle: String)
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
var marketplace_enabled:=false
var market_entries:Array=[]
var market_history:Array=[]
var market_next:Variant=null
var market_pending:Dictionary={}
var market_notice:="Load listings or your seller history."
var market_item:="root_fibre"
var market_quantity:=1
var market_price:=10
var craft_quantity:=1
var commission_enabled:=false
var commission: Dictionary = {}
var commission_item:=""
var commission_quantity:=1
var commission_fee:=0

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
	if commission_enabled:tabs.add_item("Commissions")
	if marketplace_enabled:tabs.add_item("Player marketplace")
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

func _market_tab() -> int:
	return 5 if commission_enabled else 4

func _commission_action(kind: String,extra: Dictionary={}) -> void:
	var packet := {"type":kind,"commission_id":str(commission.get("id","")),"revision":int(commission.get("revision",0))}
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

func apply_commission(data: Dictionary) -> void:
	# Wrong-typed fields normalize to safe defaults (presence hardening
	# pattern): a junk packet must never crash the panel or fake a
	# confirmable state.
	var terms: Variant = data.get("terms")
	var quote: Variant = data.get("quote")
	commission = {
		"id":str(data.get("id","")),"phase":str(data.get("phase","")),
		"revision":int(data.get("revision",0)) if data.get("revision") is int or data.get("revision") is float else 0,
		"partner":str(data.get("partner","")),"role":str(data.get("role","")),
		"can_accept":data.get("can_accept") is bool and data.get("can_accept"),
		"confirmed":data.get("confirmed") is bool and data.get("confirmed"),
		"other_confirmed":data.get("other_confirmed") is bool and data.get("other_confirmed"),
		"terms":terms.duplicate(true) if terms is Dictionary else {},
		"quote":quote.duplicate(true) if quote is Dictionary else {},
	}
	if not commission.terms.is_empty():
		commission_item=str(commission.terms.get("item_id",commission_item))
		commission_quantity=clampi(int(commission.terms.get("quantity",1)),1,10)
		commission_fee=clampi(int(commission.terms.get("fee",0)),0,100000)
	tabs.select(4)
	panel.show()
	_render()

func close_commission(message: String) -> void:
	commission.clear()
	notice(message)
	_render()

func _commission_view() -> void:
	if commission.is_empty():
		_label("Ask a nearby crafter of another calling to make gear for you at the base workshop. You supply every material, the recipe cost and a fee you set; nothing moves until both of you confirm the exact terms.")
		var entry := LineEdit.new()
		entry.placeholder_text = "Nearby crafter name"
		body.add_child(entry)
		_button(body,"Request commission",func(): commission_target.emit(entry.text.strip_edges()))
		return
	var phase := str(commission.get("phase",""))
	var role := str(commission.get("role",""))
	_label("COMMISSION WITH "+str(commission.get("partner","")))
	_label("You are the "+("requester: you supply materials and pay." if role=="requester" else "crafter: your hands and recipe, their materials."))
	if phase=="invite":
		if bool(commission.get("can_accept",false)):
			_button(body,"Accept commission",func(): _commission_action("commission_accept"))
			_button(body,"Decline",func(): _commission_action("commission_cancel"))
		else:
			_label("Waiting for "+str(commission.get("partner",""))+" to accept...")
			_button(body,"Cancel commission",func(): _commission_action("commission_cancel"))
		return
	if phase=="settling":
		_label("Settling the commission...")
		return
	var quote: Dictionary = commission.get("quote",{})
	if not quote.is_empty():
		var owned: Dictionary = state.get("inventory",{})
		_label("Terms: %s x%d" % [_name(str(quote.get("item_id",""))),int(quote.get("quantity",1))])
		for mat in quote.get("materials",{}):
			var need := int(quote.materials[mat])
			_label("Requester supplies %s x%d%s" % [_name(str(mat)),need,(" (you hold %d)" % int(owned.get(mat,0))) if role=="requester" else ""])
		_label("Requester pays %d Bells (%d recipe + %d fee to crafter)" % [int(quote.get("total_coins",0)),int(quote.get("recipe_coins",0)),int(quote.get("fee",0))])
		if role=="crafter":
			var kind := str(catalog.get(str(quote.get("item_id","")),{}).get("kind",""))
			_label("You receive the %d Bell fee plus %s training." % [int(quote.get("fee",0)),"smithing" if kind=="weapon" else "tailoring"])
	else:
		_label("No terms offered yet." if role=="crafter" else "Choose what you want made, then offer terms.")
	if role=="requester":
		# state.recipes only lists our own calling; the catalog lists every
		# piece, and recipe id == output item id, so pick from catalog gear.
		# The server quote then reveals materials; whether the crafter knows
		# the recipe is settled server-side.
		var recipes: Array = []
		for id in catalog:
			var item: Dictionary = catalog[id]
			if item.get("kind","") in ["weapon","armour"] and int(item.get("tier",0))>=1 and item.get("status","active")=="active":
				recipes.append({"id":id})
		if recipes.is_empty():
			_label("Load your satchel (Refresh) to choose a piece.")
		else:
			var picker := OptionButton.new()
			var ids: Array[String] = []
			for recipe in recipes:
				ids.append(str(recipe.get("id","")))
				picker.add_item(_name(ids[-1]))
			if commission_item not in ids:
				commission_item=ids[0]
			picker.select(ids.find(commission_item))
			picker.item_selected.connect(func(index:int): commission_item=ids[index])
			body.add_child(picker)
			_label("Quantity (1-10)")
			var qty := SpinBox.new()
			qty.min_value=1
			qty.max_value=10
			qty.set_value_no_signal(commission_quantity)
			qty.value_changed.connect(func(v:float): commission_quantity=int(v))
			body.add_child(qty)
			_label("Crafter fee (0-100000 Bells, on top of recipe cost)")
			var fee := SpinBox.new()
			fee.min_value=0
			fee.max_value=100000
			fee.set_value_no_signal(commission_fee)
			fee.value_changed.connect(func(v:float): commission_fee=int(v))
			body.add_child(fee)
			_button(body,"Offer terms",func(): _commission_action("commission_terms",{"item_id":commission_item,"quantity":commission_quantity,"fee":commission_fee}))
	_label("You: "+("confirmed" if commission.get("confirmed",false) else "not confirmed")+" / Partner: "+("confirmed" if commission.get("other_confirmed",false) else "not confirmed"))
	_button(body,"Confirm displayed terms",func(): _commission_action("commission_confirm"),quote.is_empty() or bool(commission.get("confirmed",false)))
	_button(body,"Cancel commission",func(): _commission_action("commission_cancel"))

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

func _market_send(kind:String,extra:Dictionary={},mutation:bool=false)->void:
	if not marketplace_enabled or not market_pending.is_empty():return
	var packet:Dictionary={"type":kind}
	packet.merge(extra)
	if mutation:
		packet.request_id=_uuid()
		market_pending=packet.duplicate(true)
		market_notice="Awaiting server receipt. Retry sends the same request."
		_render()
	requested.emit(packet)

func market_result(packet:Dictionary)->void:
	if not marketplace_enabled:return
	var action:=str(packet.get("action",""))
	var result:Variant=packet.get("result")
	if action=="market_browse" and result is Dictionary:
		market_entries=result.get("entries",[])
		market_next=result.get("next",null)
		market_notice="Active listings loaded."
	elif action=="market_history" and result is Array:
		market_history=result
		market_notice="Seller history loaded."
	elif not market_pending.is_empty() and packet.get("request_id","")==market_pending.get("request_id",""):
		market_pending.clear()
		market_entries=[]
		market_history=[]
		market_next=null
		market_notice="Server confirmed: "+str(result.get("status","recorded") if result is Dictionary else "recorded")+". Refresh listings and inventory."
	_render()

func market_error(packet:Dictionary)->void:
	if not marketplace_enabled:return
	var code:=str(packet.get("code","market_storage_unavailable"))
	if not market_pending.is_empty() and packet.get("request_id","")==market_pending.get("request_id",""):
		if code not in ["market_storage_unavailable","market_cooldown","market_unavailable"]:
			market_pending.clear()
	market_notice=code.replace("market_","").replace("_"," ").capitalize()
	_render()

func _market_view()->void:
	_label("PLAYER MARKETPLACE / VERIFIED CHARACTER")
	_label("Trade materials only. Whole listings, 24-hour expiry, 5% fee rounded up. No real money.")
	_label(market_notice)
	if not market_pending.is_empty():
		_button(body,"Retry same request",func():requested.emit(market_pending.duplicate(true)))
		return
	var controls:=_row()
	_button(controls,"Browse",func():_market_send("market_browse"))
	_button(controls,"My listings",func():_market_send("market_history"))
	_button(body,"Next page",func():_market_send("market_browse",{"cursor":market_next}),market_next==null)
	for listing in market_entries:
		if not listing is Dictionary:continue
		var id:=str(listing.get("listing_id",""))
		var amount:=int(listing.get("quantity",0))
		var price:=int(listing.get("unit_price",0))
		_label("%s x%d | %d Bells each" % [_name(str(listing.get("item_id",""))),amount,price])
		_button(body,"Buy whole listing: %d Bells" % (amount*price),func():_market_send("market_buy",{"listing_id":id,"unit_price":price},true))
	if not market_history.is_empty():
		_label("YOUR SELLER HISTORY")
	for listing in market_history:
		if not listing is Dictionary:continue
		var id:=str(listing.get("listing_id",""))
		var status_name:=str(listing.get("status",""))
		_label("%s x%d | %s" % [_name(str(listing.get("item_id",""))),int(listing.get("quantity",0)),status_name.replace("_"," ").capitalize()])
		if status_name=="open":_button(body,"Cancel and return materials",func():_market_send("market_cancel",{"listing_id":id},true))
		if status_name=="return_pending":_button(body,"Claim held materials",func():_market_send("market_claim",{"listing_id":id},true))
	_label("CREATE MATERIAL LISTING")
	var material:=OptionButton.new()
	var ids:=["root_fibre","iron_bloom"]
	for id in ids:material.add_item(_name(id))
	material.select(maxi(0,ids.find(market_item)))
	material.item_selected.connect(func(index:int):market_item=ids[index])
	body.add_child(material)
	_label("Quantity (1–99)")
	var quantity:=SpinBox.new()
	quantity.min_value=1
	quantity.max_value=99
	quantity.value=market_quantity
	quantity.value_changed.connect(func(v:float):market_quantity=int(v))
	body.add_child(quantity)
	_label("Unit price (1–10000 Bells)")
	var price:=SpinBox.new()
	price.min_value=1
	price.max_value=10000
	price.value=market_price
	price.value_changed.connect(func(v:float):market_price=int(v))
	body.add_child(price)
	var summary:=Label.new()
	var update_summary:=func(_v:float):
		var total:=market_quantity*market_price
		summary.text="Total %d Bells; seller receives %d after fee." % [total,total-ceili(total*.05)]
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(summary)
	quantity.value_changed.connect(update_summary)
	price.value_changed.connect(update_summary)
	update_summary.call(0.0)
	_button(body,"List selected materials (moves into escrow)",func():_market_send("market_create",{"item_id":market_item,"quantity":market_quantity,"unit_price":market_price},true))

func _render() -> void:
	if body == null:
		return
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	var owned: Dictionary = state.get("inventory",{})
	var gear: Dictionary = state.get("equipment",{})
	var merchant := bool(state.get("merchant",false))
	if marketplace_enabled and tabs.selected==_market_tab():
		_market_view()
		return
	match tabs.selected:
		4:
			if commission_enabled:_commission_view()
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
				var salvage: Dictionary = item.get("salvage",{})
				if not salvage.is_empty():
					var yields: Array[String] = []
					for mat in salvage:
						yields.append("%s x%d" % [_name(str(mat)),int(salvage[mat])])
					var spare := count - (1 if id in gear.values() else 0)
					_button(r,"Salvage -> "+", ".join(yields),func(): _action("salvage",{"item_id":id,"quantity":1}),not bool(item.get("salvage_available_here",false)) or spare<1)
		1:
			var quotes:Array=state.get("regional_quotes",[])
			if not quotes.is_empty():
				_label("REGIONAL COUNTER / LIVE QUOTES")
				for offer in quotes:
					var q:Dictionary=offer.duplicate(true)
					var price:int=int(q.get("unit_price",0))
					_label("%s / %d available" % [_name(str(q.get("item_id",""))),int(q.get("remaining",0))])
					_button(body,"Buy 1 / %d Bells (quote)" % price,func():_action("regional_buy",{"profile":q.profile,"item_id":q.item_id,"quantity":1,"quote":q.quote}),int(q.get("remaining",0))<=0 or int(state.get("coins",0))<price)
			_label(str(state.get("merchant_location","Chimecross Trading Post")).to_upper() if merchant else "REGIONAL MERCHANTS")
			if not merchant:
				_label("Visit the Chimecross arrival gate or Lebellia Bellmarket and refresh.")
			for stock in state.get("stock",[]):
				var id := str(stock.get("id",""))
				var item: Dictionary = catalog.get(id,{})
				var left := int(stock.get("remaining",0))
				var price := int(item.get("buy",0))
				_label("%s / %d available" % [_name(id),left])
				_button(body,"Buy 1 / %d Bells" % price,func(): _action("buy",{"item_id":id,"quantity":1}),not merchant or left<=0 or int(state.get("coins",0))<price)
		2:
			_label("CALLING & CULINARY RECIPES")
			_label("Batch quantity (1–10, one server transaction)")
			var batch:=SpinBox.new()
			batch.min_value=1
			batch.max_value=10
			batch.set_value_no_signal(craft_quantity)
			batch.value_changed.connect(func(v:float):craft_quantity=int(v);_render())
			body.add_child(batch)
			var location:=str(state.get("crafting_location",""))
			if location!="":
				_label(location)
				if location=="Fen Masterwork Counter":
					_label("Fen masterworks and regional cooking require two Twin Sluices credits. Buy and sell in Chimecross.")
			for recipe in state.get("recipes",[]):
				var id := str(recipe.get("id",""))
				if not bool(recipe.get("known",true)):
					var hint := str(recipe.get("hint",""))
					_label("Undiscovered recipe / find %s in the wild to learn it" % (_name(hint) if hint!="" else "its signature material"))
					_button(body,"Craft",func(): _action("craft",{"item_id":id}),true)
					continue
				var costs: Array[String] = ["%d Bells" % (int(recipe.get("coins",0))*craft_quantity)]
				var available := bool(recipe.get("available_here",merchant)) and int(state.get("coins",0))>=int(recipe.get("coins",0))*craft_quantity
				for mat in recipe.get("materials",{}):
					var need := int(recipe.materials[mat])*craft_quantity
					costs.append("%s %d/%d" % [_name(str(mat)),int(owned.get(mat,0)),need])
					if int(owned.get(mat,0))<need:
						available = false
				if str(recipe.get("profession",""))=="cooking":
					var required:=int(recipe.get("mastery",0))
					var station:="Fen Masterwork Counter" if recipe.get("station","")=="willowmere_fen" else "Chimecross Trading Post"
					_label("Cooking / %d mastery / %s" % [required,station])
					available = available and bool(recipe.get("mastery_met",false))
				_label(_name(id)+" / "+", ".join(costs))
				_button(body,"Craft x%d" % craft_quantity,func(): _action("craft",{"item_id":id,"quantity":craft_quantity}),not available)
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
