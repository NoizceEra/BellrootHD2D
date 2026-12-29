extends SceneTree
## Actual touch controller with isolated test-only input/dispatch receivers.
## This is a geometry / event contract, not a real account or campaign claim.
const Touch = preload("res://scripts/touch.gd")

class TestPlayer extends Node:
	var touch_input := Vector2.ZERO

class TestPresence extends Node:
	var shared_skills_enabled := true
	var extended_skills_enabled := false
	var bell_ui: Node
	func uses_authoritative_movement() -> bool: return true

class TestGame extends Node:
	var persistent_realm := false
	var shared_presence := TestPresence.new()
	var player := TestPlayer.new()
	var options := {"touch":"on"}
	var flags := {"companion":"", "chorlings":{}}
	var chorlings := {}
	var blocked := false
	var casts: Array = []
	func input_locked() -> bool: return blocked
	func nearby_prompt() -> String: return ""
	func cast_slot(slot: int) -> bool:
		casts.append(slot)
		return true

class TestHUD extends CanvasLayer:
	var menus: Array = []
	func hide_tip() -> void: pass
	func apply_layout() -> void: pass
	func open_menu(id: String) -> void: menus.append(id)

var count := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	count += 1
	if ok: print("PASS " + label)
	else:
		failures += 1
		print("FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := TestGame.new()
	root.add_child(game)
	game.add_child(game.shared_presence)
	game.add_child(game.player)
	var hud := TestHUD.new()
	root.add_child(hud)
	var touch := Touch.new()
	touch.game = game
	touch.hud = hud
	touch.hide()
	root.add_child(touch)
	touch.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	touch.size = Vector2(1280,720)
	var before: Dictionary = touch.buttons()
	check(before.has_all(["a0","a1","a2","a3","page","q0","q1","q2","dodge","target","menu","help"]), "solo buttons unchanged")
	var a: Vector2 = before.a0[0]
	check(touch.finger_down(11,a), "ordinary skill finger-down captured")
	touch.owned_fingers[11] = true
	var stick := Vector2(118,600)
	check(touch.finger_down(12,stick), "second finger can steer while skill pending")
	touch.finger_move(12,stick+Vector2(60,0))
	check(game.player.touch_input != Vector2.ZERO, "other finger is steering before cancel")
	var canceled := InputEventScreenTouch.new()
	canceled.index=11
	canceled.position=a
	canceled.canceled=true
	touch._input(canceled)
	check(game.casts.is_empty(), "canceled skill never dispatches")
	check(not touch.pending.has(11) and not touch.held.has(11), "cancel clears only its pending button")
	check(touch.stick_finger==12 and game.player.touch_input!=Vector2.ZERO, "cancel does not release independent finger")
	touch.finger_up(11)
	check(game.casts.is_empty(), "late release after cancel never dispatches")
	touch.finger_up(12)
	check(game.player.touch_input==Vector2.ZERO, "stick release neutralizes direction")
	check(touch.finger_down(13,a), "next intentional tap reacquires")
	touch.finger_up(13)
	check(game.casts==[0], "deliberate release dispatches one slot")
	# Web template sends both touchend and touchcancel as ordinary release.
	# Drive the exact FIFO helper and EventScreenTouch handler without a fake JS engine.
	check(touch.finger_down(14,a), "web pending tap captured")
	touch.owned_fingers[14]=true
	touch._remember_web_release(14,true)
	var web_release := InputEventScreenTouch.new()
	web_release.index=14
	web_release.position=a
	web_release.pressed=false
	web_release.canceled=false
	touch._input(web_release)
	check(game.casts==[0], "web-disposition canceled ordinary release never dispatches")
	check(touch.finger_down(14,a), "web next reused finger captured")
	touch.owned_fingers[14]=true
	touch._remember_web_release(14,false)
	touch._input(web_release)
	check(game.casts==[0,0], "web next ordinary tap dispatches exactly once")
	touch._remember_web_release(19,false)
	touch._remember_web_release(19,true)
	check(not touch._consume_web_release(19) and touch._consume_web_release(19) and not touch.web_release_dispositions.has(19), "web per-finger FIFO preserves same-frame order")
	touch.press("menu")
	check(hud.menus==["bag"], "solo menu unchanged")
	game.persistent_realm = true
	for sz in [Vector2(1280,720), Vector2(640,360), Vector2(480,720), Vector2(360,640)]:
		touch.size = sz
		for hand in ["right","left"]:
			game.options.touch_hand = hand
			var label := "%sx%s %s" % [sz.x,sz.y,hand]
			touch.skill_page=1
			var layout: Dictionary = touch.buttons()
			check(layout.has_all(["a0","a1","a2","a3","menu","help"]), label + " base realm controls available")
			check(not layout.has("page") and not layout.has("q0") and not layout.has("q1") and not layout.has("q2") and not layout.has("target") and not layout.has("dodge") and not layout.has("a4") and not layout.has("a5"), label+" no dead controls or unavailable skills")
			var inside := true
			for pair in layout.values():
				var pos: Vector2 = pair[0]
				var r: float = pair[1]
				inside=inside and pos.x-r>=0 and pos.y-r>=0 and pos.x+r<=sz.x and pos.y+r<=sz.y
			check(inside, label+" visible controls fit viewport")
	touch.press("menu")
	check(hud.menus==["bag","map"], "realm menu opens allowed map")
	game.shared_presence.extended_skills_enabled=true
	touch.skill_page=1
	var extended: Dictionary = touch.buttons()
	check(extended.has_all(["a4","a5","page"]) and not extended.has("a0"), "advertised extended ability page kept")
	game.shared_presence.shared_skills_enabled=false
	var disabled: Dictionary=touch.buttons()
	check(not disabled.has("a0") and not disabled.has("a4") and not disabled.has("page"), "no inert skills before capability")
	game.persistent_realm=false
	touch.skill_page=0
	check(touch.buttons().has_all(["a0","page","q0","dodge","target"]), "solo controls preserved after realm case")
	print("TOUCH_CANCEL_SMOKE checks=%d failures=%d" % [count,failures])
	touch.release()
	touch.queue_free()
	hud.queue_free()
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
