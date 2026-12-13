extends SceneTree
const UI=preload("res://scripts/world_duel_ui.gd")
var failures:=0
var checks:=0
var sent:Array[Dictionary]=[]
func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",what)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var ui=UI.new()
	root.add_child(ui)
	ui.requested.connect(func(packet:Dictionary):sent.append(packet))
	check(not ui.toggle.visible,"disabled by default")
	ui.set_context(true,false,{"b":"Fern"})
	check(ui.toggle.visible and ui.challenge.disabled,"outside arena")
	ui.set_context(true,true,{"b":"Fern"})
	check(not ui.challenge.disabled,"eligible")
	ui.challenge.pressed.emit()
	check(sent.size()==1 and sent[0].target_id=="b","challenge")
	ui.apply_packet({"type":"duel_invite","invite_id":"i","from":"Fern","remaining_ms":20000})
	check(ui.panel.visible and ui.accept.visible,"incoming consent")
	ui.accept.pressed.emit()
	check(sent.size()==2 and sent[1].type=="duel_accept","accept packet")
	ui.apply_packet({"type":"duel_start","duel_id":"d","hp":100,"opponent_hp":100,"countdown_ms":3000})
	check(ui.strike.disabled,"countdown")
	ui.ready_at=Time.get_ticks_msec()-1
	ui._refresh()
	check(not ui.strike.disabled,"strike available")
	ui.strike.pressed.emit()
	check(sent.size()==3 and sent[2]=={"type":"duel_strike","duel_id":"d"},"strike sends no damage")
	check(ui.strike.disabled,"local click cooldown")
	ui.apply_packet({"type":"duel_state","duel_id":"d","hp":80,"opponent_hp":60,"energy":50,"signature":"Ricochet Shot","signature_ready_ms":0,"guard_ready_ms":0})
	check(ui.own_bar.value==80 and ui.rival_bar.value==60,"server health")
	check(ui.energy_bar.value>=50 and ui.energy_bar.value<51 and ui.signature_button.text=="Ricochet Shot","server energy and calling")
	ui.next_strike=0
	ui._refresh()
	ui.signature_button.pressed.emit()
	check(sent.size()==4 and sent[3].type=="duel_signature","signature intent")
	ui.next_strike=0
	ui._refresh()
	ui.guard_button.pressed.emit()
	check(sent.size()==5 and sent[4].type=="duel_guard","guard intent")
	ui.apply_packet({"type":"duel_state","duel_id":"d","hp":80,"opponent_hp":60,"energy":10,"signature_ready_ms":5000,"guard_ready_ms":6000})
	check(ui.signature_button.disabled and ui.guard_button.disabled,"energy/cooldowns")
	ui.set_context(true,false,{"b":"Fern"})
	check(ui.strike.disabled,"arena exit")
	ui.surrender.pressed.emit()
	check(sent.size()==6 and sent[5].type=="duel_surrender","surrender")
	ui.apply_packet({"type":"duel_end","reason":"surrender","hp":80,"opponent_hp":60})
	check(ui.match_id=="" and not ui.strike.visible,"terminal cleanup")
	ui.set_context(false,false,{})
	check(not ui.panel.visible and not ui.toggle.visible,"disconnect cleanup")
	print("PVP_UI ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
