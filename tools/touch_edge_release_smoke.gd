extends SceneTree
## Actual touch controller and screen-event path, with isolated receivers.
## No campaign flags, account sessions or real saves are touched.
const Touch = preload("res://scripts/touch.gd")
class TestPlayer extends Node:
	var touch_input := Vector2.ZERO
class TestTown extends Node:
	var uses: Array = []
	func quick(slot: int) -> void: uses.append(slot)
class TestGame extends Node:
	var persistent_realm := false
	var shared_presence: Node
	var player := TestPlayer.new()
	var town := TestTown.new()
	var options := {"touch":"on"}
	var flags := {"companion":"", "chorlings":{}}
	var chorlings := {}
	var blocked := false
	var casts: Array = []
	var picks: Array = []
	func input_locked() -> bool: return blocked
	func nearby_prompt() -> String: return ""
	func cast_slot(slot: int) -> bool:
		casts.append(slot)
		return true
	func pick_target(at: Vector2) -> void: picks.append(at)
class TestHud extends CanvasLayer:
	var shown_slots: Array = []
	var shown_quick: Array = []
	var tips_hidden := 0
	func hide_tip() -> void: tips_hidden += 1
	func apply_layout() -> void: pass
	func show_slot_tip(slot: int) -> void: shown_slots.append(slot)
	func show_quick_tip(slot: int) -> void: shown_quick.append(slot)
	func shared_quick_control_at(_at: Vector2) -> bool: return false
var total := 0
var failed := 0
func check(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS " + label)
	else:
		failed += 1
		print("FAIL " + label)
func _initialize() -> void: call_deferred("_run")
func screen(touch: Control, i: int, at: Vector2, pressed: bool, canceled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = pressed
	e.canceled = canceled
	touch._input(e)
func drag(touch: Control, i: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at
	touch._input(e)
func _run() -> void:
	var game := TestGame.new()
	root.add_child(game)
	game.add_child(game.player)
	game.add_child(game.town)
	var hud := TestHud.new()
	root.add_child(hud)
	var touch := Touch.new()
	touch.game = game
	touch.hud = hud
	root.add_child(touch)
	touch.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	for sz in [Vector2(1280,720), Vector2(640,360), Vector2(390,844)]:
		touch.size = sz
		for hand in ["right", "left"]:
			game.options.touch_hand = hand
			for touch_size in ["small", "normal", "large"]:
				game.options.touch_size = touch_size
				var point := Vector2(12.0 if hand == "right" else sz.x-12.0, sz.y-12.0)
				var label := "%sx%s/%s/%s" % [sz.x,sz.y,hand,touch_size]
				check(touch.button_at(point)=="", label+" edge is not a disc")
				screen(touch, 11, point, true)
				check(touch.stick_finger==11 and touch.owned_fingers.has(11), label+" claims thumb")
				check(game.player.touch_input==Vector2.ZERO and touch.stick_at==Vector2.ZERO, label+" stationary down is neutral")
				var r: float = touch._stick_radius()
				check(touch.stick_home.x>=r and touch.stick_home.x<=sz.x-r and touch.stick_home.y>=r and touch.stick_home.y<=sz.y-r, label+" visual joystick remains on-screen")
				drag(touch, 11, point+Vector2(24.0 if hand=="right" else -24.0, 0.0))
				check(absf(game.player.touch_input.y)<0.0001 and is_equal_approx(game.player.touch_input.x, (24.0 if hand=="right" else -24.0)/r), label+" true physical horizontal drag")
				drag(touch, 11, point)
				check(game.player.touch_input==Vector2.ZERO, label+" returns to neutral at physical origin")
				drag(touch, 11, point+Vector2(0,-r*2.0))
				check(game.player.touch_input.is_equal_approx(Vector2(0,-1)), label+" upward drag saturates with no side drift")
				screen(touch,11,point,false)
				check(game.player.touch_input==Vector2.ZERO and touch.stick_finger==-1 and not touch.owned_fingers.has(11), label+" release clears movement and ownership")
	touch.size = Vector2(1280,720)
	game.options.touch_hand = "right"
	game.options.touch_size = "normal"
	var layout := touch.buttons()
	var skill: Vector2 = layout.a0[0]
	var quick: Vector2 = layout.q0[0]
	var outside := Vector2(600,200)
	check(touch.button_at(outside)=="", "outside release is not over a disc")
	# Browser/OS may deliver only down+up, with no intervening drag event.
	screen(touch,1,skill,true)
	check(touch.pending.has(1) and game.casts.is_empty(), "skill waits for release")
	screen(touch,1,outside,false)
	check(game.casts.is_empty() and not touch.pending.has(1), "off-disc release without drag does not cast")
	screen(touch,2,quick,true)
	screen(touch,2,outside,false)
	check(game.town.uses.is_empty(), "off-disc release without drag does not consume potion")
	var before_other: int = game.casts.size()
	screen(touch,3,skill,true)
	screen(touch,3,layout.a1[0],false)
	check(game.casts.size()==before_other, "release over a different ability uses neither")
	# Intentional taps, hold inspection and ordinary drag-off behavior remain.
	var before_casts: int = game.casts.size()
	screen(touch,4,skill,true)
	screen(touch,4,skill,false)
	check(game.casts.size()==before_casts+1 and game.casts.back()==0, "deliberate skill tap casts once")
	var before_uses: int = game.town.uses.size()
	screen(touch,5,quick,true)
	screen(touch,5,quick,false)
	check(game.town.uses.size()==before_uses+1 and game.town.uses.back()==0, "deliberate potion tap uses once")
	before_casts=game.casts.size()
	screen(touch,6,skill,true)
	touch._process(0.36)
	screen(touch,6,skill,false)
	check(hud.shown_slots==[0] and game.casts.size()==before_casts, "hold inspects without casting")
	screen(touch,7,skill,true)
	drag(touch,7,outside)
	screen(touch,7,skill,false)
	check(game.casts.size()==before_casts, "drag-off cancellation stays canceled after return")
	screen(touch,8,skill,true)
	var edge := Vector2(12,708)
	screen(touch,9,edge,true)
	drag(touch,9,edge+Vector2(60,0))
	var steering: Vector2=game.player.touch_input
	screen(touch,8,outside,false)
	check(game.casts.size()==before_casts and game.player.touch_input==steering and steering!=Vector2.ZERO, "off-disc cancellation does not cancel independent steering")
	screen(touch,9,edge,false,true)
	check(game.player.touch_input==Vector2.ZERO, "cancel still clears steering")
	before_casts=game.casts.size()
	screen(touch,10,skill,true)
	game.blocked=true
	screen(touch,10,skill,false)
	check(game.casts.size()==before_casts, "modal block still suppresses pending cast")
	game.blocked=false
	check(game.picks.is_empty(), "owned touch interactions never pick world targets")
	print("TOUCH_EDGE_RELEASE_SMOKE checks=%d failures=%d" % [total,failed])
	touch.hide()
	touch.queue_free()
	hud.queue_free()
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
