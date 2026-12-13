extends CanvasLayer
## Server-owned practice duel controls. No campaign HP mutations.
signal requested(packet:Dictionary)
const InputRoute=preload("res://scripts/world_pvp_input.gd")
const MatchView=preload("res://scripts/world_pvp_match_view.gd")
var match_view:VBoxContainer
var layout_root:Control
var scroll:ScrollContainer
var content_box:VBoxContainer
var bar_labels:Array[Label]=[]
var toggle:Button
var panel:PanelContainer
var notice:Label
var own_bar:ProgressBar
var rival_bar:ProgressBar
var target:OptionButton
var mode_picker:OptionButton
var queue_join:Button
var queue_leave:Button
var ladder_button:Button
var queued:=false
var competitive_enabled:=false
var match_team:=0
var mode_names:Array[String]=["ranked","team2","team3"]
var challenge:Button
var accept:Button
var decline:Button
var strike:Button
var signature_button:Button
var guard_button:Button
var tactic_button:Button
var tactic_at:=0
var tactic_cost:=0
var tactic_name:="Tactical art"
var tournament_active:=false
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
	layout_root=root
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
	scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var box:=VBoxContainer.new()
	content_box=box
	box.custom_minimum_size.x=210
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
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
	mode_picker=OptionButton.new()
	for caption in ["Session ranked 1v1","Team 2v2","Team 3v3"]:mode_picker.add_item(caption)
	mode_picker.custom_minimum_size.y=40
	box.add_child(mode_picker)
	queue_join=_button(box,"Join match queue",func():
		if not queue_join.disabled and mode_picker.selected>=0:
			requested.emit({"type":"duel_queue_join","mode":mode_names[mode_picker.selected]}))
	queue_leave=_button(box,"Leave queue",func():requested.emit({"type":"duel_queue_leave"}))
	ladder_button=_button(box,"Session standings",func():requested.emit({"type":"duel_ladder"}))
	match_view=MatchView.new()
	box.add_child(match_view)
	var row:=HBoxContainer.new()
	box.add_child(row)
	accept=_button(row,"Accept",func():_answer(true))
	decline=_button(row,"Decline",func():_answer(false))
	own_bar=_bar(box,"Your practice HP")
	rival_bar=_bar(box,"Rival practice HP")
	energy_bar=_bar(box,"Practice energy")
	strike=_button(box,"Practice strike",func():cast_slot(0))
	signature_button=_button(box,"Signature art",func():cast_slot(1))
	guard_button=_button(box,"Guard",func():cast_slot(2))
	tactic_button=_button(box,"Tactical art",func():cast_slot(3))
	surrender=_button(box,"Surrender",func():
		if not match_id.is_empty():requested.emit({"type":"duel_surrender","duel_id":match_id}))
	get_viewport().size_changed.connect(_layout)
	_layout()
	set_context(false,false,{})

func _layout()->void:
	var size:=get_viewport().get_visible_rect().size
	# Fit both narrow portrait and landscape; retain a scrollable content area.
	var narrow:=size.x<620 or size.y<420
	var width:=minf(340.0,maxf(120.0,size.x-(24.0 if narrow else 108.0)))
	var height:=minf(470.0,maxf(80.0,size.y-112.0))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_right=-12.0 if narrow else -96.0
	panel.offset_left=panel.offset_right-width
	panel.offset_top=-height*.5
	panel.offset_bottom=height*.5
	content_box.custom_minimum_size.x=maxf(0.0,width-32.0)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT if narrow else Control.PRESET_CENTER_RIGHT)
	toggle.offset_left=-92
	toggle.offset_right=-12
	toggle.offset_top=12 if narrow else -22
	toggle.offset_bottom=56 if narrow else 22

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
	bar_labels.append(label)
	parent.add_child(label)
	var b:=ProgressBar.new()
	b.max_value=100
	b.value=100
	b.custom_minimum_size.y=18
	parent.add_child(b)
	return b

func enable_guild_mode()->void:
	if not "guild2" in mode_names:
		mode_names.append("guild2")
		mode_picker.add_item("Guild vs Guild 2v2")

func enable_tournament_mode()->void:
	if not "tournament4" in mode_names:
		mode_names.append("tournament4")
		mode_picker.add_item("Four-player tournament")

func cast_slot(slot:int)->bool:
	var route:=InputRoute.route(not match_id.is_empty(),slot,available,arena,own_bar.value,Time.get_ticks_msec(),ready_at,next_strike,energy_bar.value,signature_at,guard_at,tactic_at,tactic_cost)
	if not str(route.action).is_empty():
		next_strike=Time.get_ticks_msec()+900
		requested.emit({"type":route.action,"duel_id":match_id})
		_refresh()
	return route.consumed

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
		match_view.reset()
		tournament_active=false
		queued=false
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
	match_view.apply(data)
	match str(data.get("type","")):
		"duel_queue_state":
			queued=bool(data.get("queued",false))
			notice.text=str(data.get("message","Queue updated"))
		"duel_tournament_state":
			tournament_active=true
			if match_id.is_empty():
				notice.text="Tournament · "+str(data.get("round","")).replace("_"," ")
				panel.show()
		"duel_tournament_end":
			tournament_active=false
			queued=false
			notice.text="Tournament champion: "+str(data.get("champion","")) if data.get("reason")=="complete" else "Tournament cancelled."
		"duel_ladder":
			var personal:Dictionary=data.get("personal",{})
			var scope_text: String = "Season "+str(data.get("season",""))+" standings" if data.get("scope")=="seasonal" else "Session standings (reset on restart)"
			var lines:=PackedStringArray([scope_text,"Your rating: %d" % int(personal.get("rating",1000))])
			for entry in data.get("leaders",[]):
				if entry is Dictionary:lines.append("%s · %d" % [str(entry.get("name","Player")),int(entry.get("rating",1000))])
			notice.text="\n".join(lines)
		"duel_rank_receipt":
			notice.text+="\n"+str(data.get("message","Rating receipt updated."))
		"duel_invite":
			invite_id=str(data.get("invite_id",""))
			invite_until=Time.get_ticks_msec()+clampi(int(data.get("remaining_ms",20000)),0,20000)
			notice.text="%s challenges you." % str(data.get("from","Adventurer"))
			panel.show()
		"duel_start","duel_state":
			match_id=str(data.get("duel_id",""))
			queued=false
			match_team=int(data.get("team",0))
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
			tactic_name=str(data.get("tactic","Tactical art"))
			tactic_cost=clampi(int(data.get("tactic_cost",0)),0,100)
			tactic_at=energy_at+clampi(int(data.get("tactic_ready_ms",0)),0,12000)
			notice.text="Sparring with "+str(data.get("opponent","Rival"))+" · no campaign damage"
			if str(data.get("mode","practice")) in ["team2","team3","guild2"]:
				notice.text="Team %d · %d vs %d remaining\nNearest rival: %s" % [match_team+1,int(data.get("team_alive",0)),int(data.get("rival_alive",0)),str(data.get("opponent","Rival"))]
			panel.show()
		"duel_end":
			match_id=""
			invite_id=""
			own_bar.value=clampi(int(data.get("hp",0)),0,100)
			rival_bar.value=clampi(int(data.get("opponent_hp",0)),0,100)
			var reason:=str(data.get("reason","ended"))
			notice.text=("Victory! " if data.get("won",false) or (data.get("winner_team")!=null and int(data.get("winner_team"))==match_team) else ("Defeat. " if reason in ["knockout","surrender"] else "Duel ended. "))+reason.replace("_"," ")
			if data.get("rating_pending",false):notice.text+=" · Rating pending"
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
	target.visible=not active and not incoming and not queued and not tournament_active
	challenge.visible=target.visible
	mode_picker.visible=competitive_enabled and target.visible
	queue_join.visible=mode_picker.visible
	queue_join.disabled=not competitive_enabled or not available or not arena
	queue_leave.visible=competitive_enabled and (queued or tournament_active) and not active
	ladder_button.visible=competitive_enabled and not active and not incoming
	ladder_button.disabled=not available or not arena
	challenge.disabled=not available or not arena or ids.is_empty()
	accept.visible=incoming
	decline.visible=incoming
	accept.disabled=not available or not arena
	decline.disabled=not available
	strike.visible=active
	surrender.visible=active
	strike.disabled=not available or not arena or own_bar.value<=0 or now<ready_at or now<next_strike
	strike.text="Ready in %ds" % ceili(float(ready_at-now)/1000.0) if active and now<ready_at else "1 · Practice strike"
	surrender.disabled=not available or own_bar.value<=0
	own_bar.visible=active
	rival_bar.visible=active
	for label in bar_labels:label.visible=active
	energy_bar.visible=active
	if active:energy_bar.value=minf(100.0,energy_sample+maxf(0.0,float(now-energy_at)/1000.0)*8.0)
	signature_button.visible=active
	guard_button.visible=active
	signature_button.disabled=strike.disabled or now<signature_at or energy_bar.value<30
	guard_button.disabled=strike.disabled or now<guard_at or energy_bar.value<25
	signature_button.text=signature_name+" (%ds)" % ceili(float(signature_at-now)/1000.0) if now<signature_at else "2 · "+signature_name
	guard_button.text="Guard (%ds)" % ceili(float(guard_at-now)/1000.0) if now<guard_at else "3 · Guard"
	tactic_button.visible=active and tactic_cost>0
	tactic_button.disabled=strike.disabled or now<tactic_at or energy_bar.value<tactic_cost
	tactic_button.text=tactic_name+" (%ds)" % ceili(float(tactic_at-now)/1000.0) if now<tactic_at else "4 · "+tactic_name
