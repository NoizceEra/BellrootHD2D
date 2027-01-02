extends Control
## On-screen stick and buttons. Handles every finger itself so moving and casting work together.

const Data := preload("res://scripts/data.gd")
const Items := preload("res://scripts/items.gd")
const SkillArt := preload("res://scripts/skill_art.gd")
const PetArt:=preload("res://scripts/enemy.gd")
const PetProfiles:=preload("res://scripts/chorling_profiles.gd")
const STICK := 78.0
const HOLD_INSPECT := 0.35  # hold a skill/potion disc this long to read it instead of using it
const BLOOM_TOUCH := preload("res://art/storybook/bloom_touch.png")

var hud: CanvasLayer
var game: Node
var active := false
var seen_finger := false
var stick_finger := -1
var stick_home := Vector2.ZERO
# The visible base is clamped on-screen; the physical thumb origin is not.
var stick_origin := Vector2.ZERO
var stick_at := Vector2.ZERO
var owned_fingers:Dictionary={}
var held := {}        # finger -> button id
var pending := {}     # finger -> {id, held_for, inspected} for deferred skill/potion taps
var art := {}
var skill_page := 0
var redraw_timer := 0.0
# Godot's Web template maps touchend and touchcancel to the same release
# callback. Capture browser release dispositions per finger before Godot's
# handler receives them; let the engine still process its own release.
var web_release_dispositions: Dictionary = {}
var web_release_callback: JavaScriptObject
var web_touch_canvas: JavaScriptObject

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	process_mode = PROCESS_MODE_ALWAYS
	visibility_changed.connect(release)
	_install_web_release_capture()
	apply_mode()

func _install_web_release_capture() -> void:
	if not OS.has_feature("web"): return
	var doc: JavaScriptObject = JavaScriptBridge.get_interface("document")
	if doc == null: return
	web_touch_canvas = doc.getElementById("canvas")
	if web_touch_canvas == null: return
	web_release_callback = JavaScriptBridge.create_callback(_on_web_touch_release)
	web_touch_canvas.addEventListener("touchend", web_release_callback, true)
	web_touch_canvas.addEventListener("touchcancel", web_release_callback, true)

func _exit_tree() -> void:
	if web_touch_canvas != null and web_release_callback != null:
		web_touch_canvas.removeEventListener("touchend", web_release_callback, true)
		web_touch_canvas.removeEventListener("touchcancel", web_release_callback, true)
	web_release_callback = null
	web_touch_canvas = null
	web_release_dispositions.clear()

func _on_web_touch_release(args: Array) -> void:
	if args.is_empty(): return
	var evt: JavaScriptObject = args[0]
	var changed: JavaScriptObject = evt.changedTouches
	var canceled: bool = str(evt.type) == "touchcancel"
	for i in range(int(changed.length)):
		var finger: JavaScriptObject = changed.item(i)
		_remember_web_release(int(finger.identifier), canceled)

func _remember_web_release(finger: int, canceled: bool) -> void:
	# A short per-finger FIFO also handles two events arriving within a frame.
	# Bounded defensively if a browser stops delivering corresponding events.
	if web_release_dispositions.size() >= 64 and not web_release_dispositions.has(finger):
		web_release_dispositions.erase(web_release_dispositions.keys()[0])
	var entries: Array = web_release_dispositions.get(finger, [])
	if entries.size() >= 8: entries.pop_front()
	entries.append(canceled)
	web_release_dispositions[finger] = entries

func _consume_web_release(finger: int) -> bool:
	var entries: Array = web_release_dispositions.get(finger, [])
	if entries.is_empty(): return false
	var canceled: bool = bool(entries.pop_front())
	if entries.is_empty(): web_release_dispositions.erase(finger)
	return canceled

## "auto" shows the controls on phones, or from the first finger until a key is pressed.
func apply_mode() -> void:
	var mode: String = game.options.touch
	active = mode == "on" or (mode == "auto" and (on_phone() or seen_finger))
	modulate.a=0.64 if game.options.get("touch_opacity","full")=="soft" else 1.0
	queue_redraw()
	if not active:
		release()
	hud.apply_layout()

## A native phone build or a phone browser.
func on_phone() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")

func release() -> void:
	stick_finger = -1
	stick_origin = Vector2.ZERO
	stick_at = Vector2.ZERO
	held.clear()
	pending.clear()
	if is_instance_valid(hud):
		hud.hide_tip()
	if game != null and game.player != null:
		game.player.touch_input = Vector2.ZERO

## Block world controls while UI owns the screen; never cast through a menu.
func _controls_blocked() -> bool:
	return game == null or game.input_locked()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		owned_fingers.clear()
		web_release_dispositions.clear()
		release()

func _stick_radius() -> float:
	return (64.0 if size.x < 800.0 else STICK)*size_factor()

func size_factor()->float:
	return float({"small":0.86,"normal":1.0,"large":1.10}.get(game.options.get("touch_size","normal"),1.0))

func left_handed()->bool:
	return game.options.get("touch_hand","right")=="left"

## id -> [centre, radius] in screen units, anchored to the corners.
func _realm_feature(property: String) -> bool:
	var presence: Node = game.shared_presence
	return is_instance_valid(presence) and presence.get(property) == true

func _visible_skill_page() -> int:
	return skill_page if not game.persistent_realm or _realm_feature("extended_skills_enabled") else 0

func buttons() -> Dictionary:
	var s := size
	var compact: bool = s.x < 800.0
	var main := s - (Vector2(75, 83) if compact else Vector2(88, 88))
	var out := {}
	if compact:
		out = {
			"a0": [main, 48.0],
			"a1": [main + Vector2(-108, 18), 38.0],
			"a2": [main + Vector2(-77, -85), 38.0],
			"a3": [main + Vector2(-4, -131), 38.0],
			"dodge": [main + Vector2(-190, 35), 32.0],
			"target": [main + Vector2(-181, -59), 30.0],
			"menu": [Vector2(s.x - 50, 42), 28.0],
		}
	else:
		out = {
			"a0": [main, 56.0],
			"a1": [main + Vector2(-122, 22), 41.0],
			"a2": [main + Vector2(-96, -84), 41.0],
			"a3": [main + Vector2(6, -126), 41.0],
			"dodge": [main + Vector2(-218, 34), 34.0],
			"target": [main + Vector2(-190, -52), 30.0],
			"menu": [Vector2(s.x - 190, 40), 30.0],
		}
	out["page"] = [out.menu[0] + Vector2(-74, 0), 25.0]
	out["help"] = [out.page[0] + Vector2(-70, 0), 25.0]
	var companion:String=game.flags.companion
	if companion in game.flags.chorlings and PetProfiles.stance(game.flags)=="manual" and game.chorlings.has(companion):
		if not (is_instance_valid(game.shared_presence) and game.shared_presence.uses_authoritative_movement()):
			out["pet"]=[out.help[0]+Vector2(-70,0),25.0]
	if _visible_skill_page() == 1:
		out["a4"] = out.a0
		out["a5"] = out.a1
		for i in 4:
			out.erase("a%d" % i)
	for i in 3:
		var pos: Vector2 = Vector2(s.x / 2.0 - 60.0 + i * 60.0, 132.0) if compact else Vector2(s.x / 2.0 - 70.0 + i * 70.0, s.y - 46.0)
		out["q%d" % i] = [pos, 26.0 if compact else 30.0]
	var show_use: bool = game.nearby_prompt() != ""
	if game.persistent_realm:
		var presence: Node = game.shared_presence
		var bell: Node = presence.bell_ui if is_instance_valid(presence) else null
		show_use = is_instance_valid(bell) and bell.panel.visible and bell.action.visible and not bell.action.disabled
	if show_use:
		out["use"] = [main + (Vector2(-125, -198) if compact else Vector2(-44, -200)), 34.0 if compact else 40.0]
	if game.persistent_realm:
		# Local-only controls are not usable on the verified account realm.
		# Remove their hit targets as well as icons; do not intercept touches.
		for id in ["q0", "q1", "q2", "pet", "dodge", "target"]:
			out.erase(id)
		if not _realm_feature("shared_skills_enabled"):
			for i in 6:
				out.erase("a%d" % i)
			out.erase("page")
		elif not _realm_feature("extended_skills_enabled"):
			out.erase("page")
	var factor:=size_factor()
	for id in out:
		var b:Array=out[id]
		b[1]=float(b[1])*factor
		var centre:Vector2=b[0]
		if left_handed() and id not in ["menu","page","pet","help"]:centre.x=s.x-centre.x
		var margin:float=b[1]+6.0
		b[0]=centre.clamp(Vector2.ONE*margin,s-Vector2.ONE*margin)
	return out

func button_at(at: Vector2) -> String:
	var layout := buttons()
	var closest:=""
	var best:=INF
	# Visible targets win over neighbouring generous hit slop. Within each
	# pass pick the nearest centre, independent of Dictionary insertion order.
	for padding in [0.0,8.0]:
		for id in layout:
			var b:Array=layout[id]
			var distance:=at.distance_to(b[0])
			if distance<=float(b[1])+padding and distance<best:
				closest=id
				best=distance
		if closest!="":return closest
	return ""

func _stick_zone(at: Vector2) -> bool:
	return (at.x > size.x*0.64 if left_handed() else at.x < size.x*0.36) and at.y > size.y*0.42

func covers(at: Vector2) -> bool:
	return active and (_controls_blocked() or button_at(at) != "" or _stick_zone(at))

func press(id: String) -> void:
	if game.persistent_realm and (id.begins_with("q") or id in ["pet","dodge","target"]): return
	if id.begins_with("a"):
		game.cast_slot(int(id.substr(1)))
	elif id.begins_with("q"):
		game.town.quick(int(id.substr(1)))
	elif id == "pet":
		game.command_chorling()
	elif id == "page":
		skill_page = 1 - skill_page
		queue_redraw()
	elif id == "dodge":
		game.player.dodge()
	elif id == "target":
		game.cycle_target()
	elif id == "use":
		game.interact()
	elif id == "menu":
		hud.open_menu("map" if game.persistent_realm else "bag")
	elif id == "help":
		hud.toggle_help()

func finger_down(finger: int, at: Vector2) -> bool:
	if not active or _controls_blocked():
		return false
	var id := button_at(at)
	if id != "":
		held[finger] = id
		if id.begins_with("a") or id.begins_with("q"):
			# Deferred: a tap uses it on release, a hold reads it (see _process).
			pending[finger] = {"id": id, "held_for": 0.0, "inspected": false}
		else:
			press(id)
		queue_redraw()
		return true
	if stick_finger < 0 and _stick_zone(at):
		stick_finger = finger
		stick_origin = at
		var r: float = _stick_radius()
		stick_home = at.clamp(Vector2(r + 12, r + 12), size - Vector2(r + 12, r + 12))
		finger_move(finger, at)
		return true
	return false

func finger_move(finger: int, at: Vector2) -> void:
	if _controls_blocked():
		release()
		return
	if pending.has(finger) and button_at(at) != pending[finger].id:
		pending.erase(finger)  # slid off the disc: cancel, use nothing
		held.erase(finger)
		hud.hide_tip()
		queue_redraw()
		return
	if finger != stick_finger:
		return
	var r: float = _stick_radius()
	stick_at = (at - stick_origin).limit_length(r)
	var push := stick_at / r
	game.player.touch_input = Vector2.ZERO if push.length() < 0.18 else push
	queue_redraw()

func finger_cancel(finger: int) -> void:
	# A browser/OS gesture cancellation is not a deliberate tap release.
	# Cancel only that finger: other held fingers may still be moving.
	if pending.has(finger):
		pending.erase(finger)
		hud.hide_tip()
	held.erase(finger)
	if finger == stick_finger:
		stick_finger = -1
		stick_origin = Vector2.ZERO
		stick_at = Vector2.ZERO
		game.player.touch_input = Vector2.ZERO
	queue_redraw()

func finger_up(finger: int) -> void:
	if pending.has(finger):
		var entry: Dictionary = pending[finger]
		pending.erase(finger)
		if entry.inspected:
			hud.hide_tip()
		elif not _controls_blocked():
			press(entry.id)
	held.erase(finger)
	queue_redraw()
	if finger == stick_finger:
		stick_finger = -1
		stick_origin = Vector2.ZERO
		stick_at = Vector2.ZERO
		game.player.touch_input = Vector2.ZERO

func _finish_finger_at(finger: int, at: Vector2) -> void:
	# A touchend can arrive without any intermediate drag event.
	# The release itself must still be over the original deferred disc.
	if pending.has(finger) and button_at(at) != pending[finger].id:
		finger_cancel(finger)
	else:
		finger_up(finger)

func _input(event: InputEvent) -> void:
	var web_canceled := false
	if event is InputEventScreenTouch and not event.pressed:
		web_canceled = _consume_web_release(event.index)
	if event is InputEventScreenTouch and (event.canceled or web_canceled):
		var owned:=owned_fingers.has(event.index)
		owned_fingers.erase(event.index)
		finger_cancel(event.index)
		if owned:get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch and event.pressed:
		if owned_fingers.has(event.index):
			finger_cancel(event.index)
		owned_fingers.erase(event.index)
	if event is InputEventScreenTouch and not event.pressed and owned_fingers.has(event.index):
		owned_fingers.erase(event.index)
		_finish_finger_at(event.index, event.position)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenDrag and owned_fingers.has(event.index):
		finger_move(event.index,event.position)
		get_viewport().set_input_as_handled()
		return
	if _controls_blocked():
		release()
		return
	if event is InputEventScreenTouch:
		if event.pressed and not seen_finger:
			seen_finger = true
			apply_mode()
		if not event.pressed:
			_finish_finger_at(event.index, event.position)
		elif is_visible_in_tree():
			# Visible chat-row controls are foreground GUI, not joystick.
			# Do not mark handled: the regular Control receives this same touch.
			if is_instance_valid(hud) and hud.has_method("shared_quick_control_at") and hud.shared_quick_control_at(event.position):
				return
			# the first finger also clicks, which picks targets; later fingers do not
			if finger_down(event.index,event.position):
				owned_fingers[event.index]=true
				get_viewport().set_input_as_handled()
			elif event.index==0:
				game.pick_target(event.position)
	elif event is InputEventScreenDrag:
		finger_move(event.index, event.position)
	elif event is InputEventKey and event.pressed and seen_finger and game.options.touch == "auto" and not on_phone():
		seen_finger = false
		apply_mode()

func _process(delta: float) -> void:
	if _controls_blocked() and (stick_finger >= 0 or not held.is_empty()):
		release()
	for finger in pending:
		var entry: Dictionary = pending[finger]
		entry.held_for += delta
		if not entry.inspected and entry.held_for >= HOLD_INSPECT:
			entry.inspected = true
			if entry.id.begins_with("a"):
				hud.show_slot_tip(int(entry.id.substr(1)))
			else:
				hud.show_quick_tip(int(entry.id.substr(1)))
	redraw_timer -= delta
	if visible and redraw_timer <= 0.0:
		redraw_timer = 1.0 / 30.0
		queue_redraw()

func _icon(name: String) -> Texture2D:
	if not art.has(name):
		var fresh := "res://art/storybook/icon_%s.png" % name
		art[name] = load(fresh) if ResourceLoader.exists(fresh, "Texture2D") else load("res://art/icons/%s.png" % name)
	return art[name]

func _text(at: Vector2, text: String, px: int, color := Color.WHITE) -> void:
	var font: Font = hud.title_font
	var where := at - Vector2(100, -px * 0.35)
	draw_string_outline(font, where, text, HORIZONTAL_ALIGNMENT_CENTER, 200, px, 5, Color.BLACK)
	draw_string(font, where, text, HORIZONTAL_ALIGNMENT_CENTER, 200, px, color)

func _disc(id: String, b: Array, cooling := 0.0) -> void:
	var down: bool = id in held.values()
	if hud.ui_skin == "storybook":
		var r: float = b[1]
		draw_texture_rect(BLOOM_TOUCH, Rect2(b[0] - Vector2.ONE * r, Vector2.ONE * r * 2.0), false,
			Color("ffe4a4") if down else Color.WHITE)
	else:
		draw_circle(b[0], b[1], Color(0.09, 0.06, 0.15, 0.82 if down else 0.62))
		draw_arc(b[0], b[1], 0, TAU, 40, Color("ffe08a") if down else Color("c89a3a"), 3.0, true)
	if cooling > 0.0:
		draw_arc(b[0], b[1] - 5.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(cooling, 0.0, 1.0), 40, Color(0.75, 0.8, 1.0, 0.8), 6.0, true)

func _picture(name: String, at: Vector2, px: float, tint := Color.WHITE) -> void:
	var texture: Texture2D = hud._art(name, "icon") if hud.ui_skin == "storybook" else _icon(name)
	if texture != null:
		draw_texture_rect(texture, Rect2(at - Vector2(px, px) / 2.0, Vector2(px, px)), false, tint)

func _draw() -> void:
	if _controls_blocked():
		return
	var p: Node = game.player
	var build: Dictionary = p.build()
	var all := buttons()
	var ability_mask := 0
	for i in 6:
		if all.has("a%d" % i):
			ability_mask |= 1 << i
	var abilities: Array[Dictionary] = p.ability_snapshot(ability_mask)
	for i in 6:
		var id := "a%d" % i
		if not all.has(id): continue
		var a: Dictionary = abilities[i]
		if a.is_empty():
			_disc(id, all[id])
			_text(all[id][0], "%d +" % (i + 1), 18)
			continue
		_disc(id, all[id], p.cooldowns[i] / a.cd)
		var tint: Color = Color.WHITE if hud.ui_skin == "storybook" else Data.COLORS[a.element].lightened(0.25)
		tint.a = 1.0 if p.mana >= a.cost and p.cooldowns[i] <= 0.0 else 0.4
		var skill_name := SkillArt.key(p.class_id, str(build.loadout[i]))
		_picture(skill_name, all[id][0], all[id][1] * 1.15, Color(1, 1, 1, tint.a))
		if p.cooldowns[i] > 0.05:
			_text(all[id][0], "%d" % ceili(p.cooldowns[i]), 24)
	for i in 3:
		var id := "q%d" % i
		if not all.has(id): continue
		var have := 0
		for item in [["potion_red", "stew"], ["potion_blue", "stew"], ["tonic"]][i]:
			have += Items.count(game.flags, item)
		_disc(id, all[id], game.town.use_cd / 5.0)
		_picture(["potion_red", "potion_blue", "tonic"][i], all[id][0], 38.0, Color(1, 1, 1, 1.0 if have > 0 else 0.3))
		_text(all[id][0] + Vector2(20, 18), str(have), 14, Color("cfe0ff"))
		if game.town.use_cd > 0.05:
			_text(all[id][0], "%d" % ceili(game.town.use_cd), 24)
	if all.has("pet"):
		var pet_id:String=game.flags.companion
		var cd:float=game.chorlings[pet_id].act_cd
		_disc("pet",all.pet,cd/float(PetProfiles.COOLDOWNS[pet_id]))
		draw_texture_rect(PetArt.frame_of(pet_id,0,0),Rect2(all.pet[0]-Vector2(24,24),Vector2(48,48)),false,Color(1,1,1,.45 if cd>0.0 else 1.0))
		if cd>0.05:
			_text(all.pet[0],str(ceili(cd)),18)
	_disc("help", all.help)
	_text(all.help[0], "?", 20)
	if all.has("page"):
		_disc("page", all.page)
		_text(all.page[0], "5-6" if _visible_skill_page() == 0 else "1-4", 15)
	if all.has("dodge"):
		_disc("dodge", all.dodge, p.dodge_cd / 1.4)
		_text(all.dodge[0], "Dodge", 15)
	if all.has("target"):
		_disc("target", all.target)
		_text(all.target[0], "Foe", 15)
	_disc("menu", all.menu)
	if game.persistent_realm:
		_text(all.menu[0], "Map", 14)
	else:
		for y in [-9.0, 0.0, 9.0]:
			draw_line(all.menu[0] + Vector2(-12, y), all.menu[0] + Vector2(12, y), Color("ffe08a"), 3.0)
	if all.has("use"):
		_disc("use", all.use)
		_text(all.use[0], "Use", 18, Color("ffe9a8"))
	# the stick rests low on the left until a thumb lands
	var radius: float = _stick_radius()
	var home := stick_home if stick_finger >= 0 else (Vector2(92, size.y - 92) if size.x < 800.0 else Vector2(118, size.y - 118))
	if stick_finger<0 and left_handed():home.x=size.x-home.x
	draw_circle(home, radius, Color(0.09, 0.06, 0.15, 0.35))
	draw_arc(home, radius, 0, TAU, 48, Color(0.78, 0.6, 0.23, 0.8), 3.0, true)
	draw_circle(home + (stick_at if stick_finger >= 0 else Vector2.ZERO), 32.0*size_factor(), Color(1.0, 0.88, 0.54, 0.75))
	_text(Vector2(size.x / 2.0, size.y - 92.0), "%d Chimes" % game.flags.coins, 14, Color("ffd84a"))
