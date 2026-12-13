extends CanvasLayer
## Server-owned practice duel controls. No campaign HP mutations.
signal requested(packet:Dictionary)
var toggle:Button
var panel:PanelContainer
var notice:Label
var own_bar:ProgressBar
var rival_bar:ProgressBar
var target:OptionButton
var challenge:Button
var accept:Button
var decline:Button
var strike:Button
var signature_button:Button
var guard_button:Button
var energy_bar:ProgressBar
var energy_sample:=100.0
var energy_at:=0
var signature_at:=0
var guard_at:=0
var signature_name:="Signature art"
var surrender:Button
var invite_id:=""
var match_id:=""
var ids:Array[String]=[]
var available:=false
var arena:=false
var invite_until:=0
var ready_at:=0
var next_strike:=0

func _ready()->void:
	layer=21
	var root:=Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	toggle=Button.new()
	toggle.text="Duels"
	root.add_child(toggle)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	toggle.offset_left=-88
	toggle.offset_right=-12
	toggle.offset_top=-22
	toggle.offset_bottom=22
	toggle.pressed.connect(func():panel.visible=not panel.visible)
	panel=PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left=-330
	panel.offset_right=-96
	panel.offset_top=-180
	panel.offset_bottom=180
	panel.hide()
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var box:=VBoxContainer.new()
	box.custom_minimum_size.x=210
	scroll.add_child(box)
	var heading:=Label.new()
	heading.text="PRACTICE DUELS"
	box.add_child(heading)
	notice=Label.new()
	notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	notice.text="Chimecross practice grounds: x -32 to -26, z 16 to 22."
	box.add_child(notice)
	target=OptionButton.new()
	target.custom_minimum_size.y=40
	box.add_child(target)
	challenge=_button(box,"Challenge",func():
		if target.selected>=0 and target.selected<ids.size():
			requested.emit({"type":"duel_challenge","target_id":ids[target.selected]}))
	var row:=HBoxContainer.new()
	box.add_child(row)
	accept=_button(row,"Accept",func():_answer(true))
	decline=_button(row,"Decline",func():_answer(false))
	own_bar=_bar(box,"Your practice HP")
	rival_bar=_bar(box,"Rival practice HP")
	energy_bar=_bar(box,"Practice energy")
	strike=_button(box,"Practice strike",func():
		if not strike.disabled:
			next_strike=Time.get_ticks_msec()+900
			requested.emit({"type":"duel_strike","duel_id":match_id})
			_refresh())
	signature_button=_button(box,"Signature art",func():
		if not signature_button.disabled:
			next_strike=Time.get_ticks_msec()+900
			requested.emit({"type":"duel_signature","duel_id":match_id})
			_refresh())
	guard_button=_button(box,"Guard",func():
		if not guard_button.disabled:
			next_strike=Time.get_ticks_msec()+900
			requested.emit({"type":"duel_guard","duel_id":match_id})
			_refresh())
	surrender=_button(box,"Surrender",func():
		if not match_id.is_empty():requested.emit({"type":"duel_surrender","duel_id":match_id}))
	set_context(false,false,{})

func _button(parent:Container,caption:String,action:Callable)->Button:
	var b:=Button.new()
	b.text=caption
	b.custom_minimum_size.y=40
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	b.pressed.connect(action)
	return b

func _bar(parent:Container,caption:String)->ProgressBar:
	var label:=Label.new()
	label.text=caption
	parent.add_child(label)
	var b:=ProgressBar.new()
	b.max_value=100
	b.value=100
	b.custom_minimum_size.y=18
	parent.add_child(b)
	return b

func _answer(yes:bool)->void:
	if invite_id.is_empty() or Time.get_ticks_msec()>=invite_until:return
	requested.emit({"type":"duel_accept" if yes else "duel_decline","invite_id":invite_id})
	invite_id=""
	_refresh()

func set_context(enabled:bool,inside:bool,nearby:Dictionary)->void:
	available=enabled
	arena=inside
	toggle.visible=enabled
	if not enabled:
		panel.hide()
		invite_id=""
		match_id=""
	var new_ids:Array[String]=[]
	for id in nearby.keys():new_ids.append(str(id))
	new_ids.sort()
	if new_ids!=ids:
		var old:String=ids[target.selected] if target.selected>=0 and target.selected<ids.size() else ""
		ids=new_ids
		target.clear()
		for id in ids:target.add_item(str(nearby[id]))
		if not ids.is_empty():target.select(maxi(0,ids.find(old)))
	_refresh()

func apply_packet(data:Dictionary)->void:
	match str(data.get("type","")):
		"duel_invite":
			invite_id=str(data.get("invite_id",""))
			invite_until=Time.get_ticks_msec()+clampi(int(data.get("remaining_ms",20000)),0,20000)
			notice.text="%s challenges you." % str(data.get("from","Adventurer"))
			panel.show()
		"duel_start","duel_state":
			match_id=str(data.get("duel_id",""))
			invite_id=""
			if data.get("type")=="duel_start":
				ready_at=Time.get_ticks_msec()+clampi(int(data.get("countdown_ms",3000)),0,3000)
				next_strike=0
			own_bar.value=clampi(int(data.get("hp",0)),0,100)
			rival_bar.value=clampi(int(data.get("opponent_hp",0)),0,100)
			energy_sample=clampf(float(data.get("energy",100)),0.0,100.0)
			energy_at=Time.get_ticks_msec()
			signature_at=energy_at+clampi(int(data.get("signature_ready_ms",0)),0,5000)
			guard_at=energy_at+clampi(int(data.get("guard_ready_ms",0)),0,6000)
			signature_name=str(data.get("signature","Signature art"))
			notice.text="Sparring with "+str(data.get("opponent","Rival"))+" · no campaign damage"
			panel.show()
		"duel_end":
			match_id=""
			invite_id=""
			own_bar.value=clampi(int(data.get("hp",0)),0,100)
			rival_bar.value=clampi(int(data.get("opponent_hp",0)),0,100)
			var reason:=str(data.get("reason","ended"))
			notice.text=("Victory! " if data.get("won",false) else ("Defeat. " if reason in ["knockout","surrender"] else "Duel ended. "))+reason.replace("_"," ")
		"duel_notice","duel_error":
			notice.text=str(data.get("message",data.get("code","Duel unavailable"))).replace("_"," ")
	_refresh()

func _process(_delta:float)->void:
	if available:_refresh()

func _refresh()->void:
	if not is_instance_valid(challenge):return
	var now:=Time.get_ticks_msec()
	if not invite_id.is_empty() and now>=invite_until:
		invite_id=""
		notice.text="Challenge expired."
	var active:=not match_id.is_empty()
	var incoming:=not invite_id.is_empty()
	target.visible=not active and not incoming
	challenge.visible=not active and not incoming
	challenge.disabled=not available or not arena or ids.is_empty()
	accept.visible=incoming
	decline.visible=incoming
	accept.disabled=not available or not arena
	decline.disabled=not available
	strike.visible=active
	surrender.visible=active
	strike.disabled=not available or not arena or now<ready_at or now<next_strike
	strike.text="Ready in %ds" % ceili(float(ready_at-now)/1000.0) if active and now<ready_at else "Practice strike"
	surrender.disabled=not available
	energy_bar.visible=active
	if active:energy_bar.value=minf(100.0,energy_sample+maxf(0.0,float(now-energy_at)/1000.0)*8.0)
	signature_button.visible=active
	guard_button.visible=active
	signature_button.disabled=strike.disabled or now<signature_at or energy_bar.value<30
	guard_button.disabled=strike.disabled or now<guard_at or energy_bar.value<25
	signature_button.text=signature_name+" (%ds)" % ceili(float(signature_at-now)/1000.0) if now<signature_at else signature_name
	guard_button.text="Guard (%ds)" % ceili(float(guard_at-now)/1000.0) if now<guard_at else "Guard"
