extends SceneTree
## Exact HUD reservation + inherited touch controller. Isolated fixture game
## observes local input dispatch only; no authority, saves or encounter claims.
const Hud = preload("res://scripts/hud.gd")
const Ledger = preload("res://scripts/world_progression_ui.gd")
const Chat = preload("res://scripts/world_chat_ui.gd")
class ProbeTouch extends "res://scripts/touch.gd":
	func _ready() -> void:
		# Only skip visual art drawing and the full HUD's layout boot.
		mouse_filter = MOUSE_FILTER_IGNORE
		active = true
		seen_finger = true
	func _draw() -> void: pass
	func _process(_delta: float) -> void: pass
class ProbePlayer extends Node:
	var touch_input := Vector2.ZERO
class ProbePresence extends Node:
	var progression_ui: CanvasLayer
	var chat_ui: CanvasLayer
	var bell_ui: Node
	var shared_skills_enabled := true
	var extended_skills_enabled := false
	func uses_authoritative_movement() -> bool: return true
class ProbeGame extends Node:
	var shared_presence := ProbePresence.new()
	var player := ProbePlayer.new()
	var persistent_realm := true
	var options := {"touch":"on"}
	var flags := {"companion":"","chorlings":{}}
	var chorlings := {}
	var casts: Array[int] = []
	var picked: Array[Vector2] = []
	func input_locked() -> bool: return false
	func nearby_prompt() -> String: return ""
	func cast_slot(slot: int) -> bool:
		casts.append(slot)
		return true
	func pick_target(at: Vector2) -> void:
		picked.append(at)
var count := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func check(ok: bool, label: String) -> void:
	count+=1
	if not ok: failures+=1
	print("PASS " if ok else "FAIL ",label)
func frames() -> void:
	for _n in range(6): await process_frame
func finger(touch: ProbeTouch, at: Vector2, id: int, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position=at
	event.index=id
	event.pressed=down
	touch._input(event)
func drag(touch: ProbeTouch, at: Vector2, id: int) -> void:
	var event := InputEventScreenDrag.new()
	event.position=at
	event.index=id
	touch._input(event)
func _run() -> void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(640,360)
	var game:=ProbeGame.new()
	root.add_child(game)
	game.add_child(game.shared_presence)
	game.add_child(game.player)
	var ledger:=Ledger.new()
	game.shared_presence.add_child(ledger)
	game.shared_presence.progression_ui=ledger
	var hud:=Hud.new()
	hud.game=game
	# HUD not built/attached: test its actual reservation method, not a shim.
	var touch:=ProbeTouch.new()
	touch.game=game
	touch.hud=hud
	root.add_child(touch)
	touch.size=Vector2(640,360)
	await frames()
	ledger.apply_state({"scope":"verified_character","level":3,"xp":12,"coins":30})
	ledger.toggle_ledger()
	await frames()
	var inside:=Vector2(180,220)
	var skill:Vector2=touch.buttons().a1[0]
	var outside:=Vector2(78,260)
	check(ledger.panel.get_global_rect().has_point(inside) and touch._stick_zone(inside) and touch.button_at(inside)=="","fixture overlaps joystick zone")
	check(ledger.panel.get_global_rect().has_point(skill) and touch.button_at(skill)=="a1","fixture overlaps ability 2")
	check(hud.shared_quick_control_at(inside) and hud.shared_quick_control_at(skill),"actual HUD forwards ledger bounds")
	finger(touch,inside,0,true)
	drag(touch,inside+Vector2(26,0),0)
	finger(touch,inside,0,false)
	check(touch.owned_fingers.is_empty() and touch.stick_finger==-1 and game.player.touch_input==Vector2.ZERO and game.picked.is_empty(),"ledger touch cannot target or steer world")
	finger(touch,skill,2,true)
	finger(touch,skill,2,false)
	check(touch.pending.is_empty() and touch.held.is_empty() and game.casts.is_empty(),"ledger touch cannot cast through ability disc")
	check(not hud.shared_quick_control_at(outside) and touch._stick_zone(outside),"outside joystick stays available")
	finger(touch,outside,3,true)
	drag(touch,outside+Vector2(35,0),3)
	check(touch.stick_finger==3 and game.player.touch_input!=Vector2.ZERO,"ordinary outside touch steers while ledger open")
	finger(touch,outside,3,false)
	check(touch.stick_finger==-1 and game.player.touch_input==Vector2.ZERO,"outside release neutralizes stick")
	ledger.visible=false
	check(not hud.shared_quick_control_at(skill),"covered ledger releases HUD input reservation")
	finger(touch,skill,4,true)
	finger(touch,skill,4,false)
	check(game.casts==[1],"ordinary skill after hiding ledger dispatches exactly once")
	ledger.visible=true
	ledger.toggle_ledger()
	ledger.show_reward({"scope":"verified_character","source":"gather_root_patch","earned":{"root_fibre":4}})
	await frames()
	var toast_point:=ledger.toast_panel.get_global_rect().get_center()
	check(ledger.toast_panel.visible and not hud.shared_quick_control_at(toast_point),"passive reward never claims world touch")
	finger(touch,toast_point,0,true)
	finger(touch,toast_point,0,false)
	check(game.picked==[toast_point],"passive toast permits ordinary world targeting")
	var chat:=Chat.new()
	chat.start_collapsed=true
	game.shared_presence.add_child(chat)
	game.shared_presence.chat_ui=chat
	await frames()
	check(hud.shared_quick_control_at(chat.toggle_button.get_global_rect().get_center()),"existing chat dock reservation preserved")
	check(not hud.shared_quick_control_at(Vector2(2,2)),"ordinary point unclaimed")
	touch.queue_free()
	game.queue_free()
	hud.root.free()
	hud.hud_root.free()
	hud.free()
	await frames()
	print("PROGRESSION_LEDGER_TOUCH_SMOKE: %d checks, %d failures"%[count,failures])
	quit(1 if failures else 0)
