extends Node
## Gamepad layer. Keyboard, mouse and touch keep their own handlers; this maps pad
## buttons onto the same game calls and keeps a focused button while a menu is open
## (for keyboard players too: Tab/arrows need somewhere to start, and a redraw
## must not drop the place). Mouse/touch users keep plain click focus.

const DEADZONE := 0.25
const SLOT_GLYPHS := ["X", "Y", "RB", "RT", "LT+X", "LT+Y"]
const QUICK_GLYPHS := ["◀", "▲", "▶"]
const HELP := "CONTROLLER\nLeft stick    move (push fully to run, solo)\nA    talk, gather, confirm\nB    dodge / back\nX Y RB RT    abilities 1-4\nLT + X / Y    abilities 5-6\nLB    select target\nD-pad left, up, right    potions\nD-pad down    swap Chorling\nPress right stick    command Chorling\nPress left stick    auto-run on/off (any stick push stops it)\nView    bag (LB/RB flip pages)\nStart    pause"
const STICK_ACTIONS := {
	"pad_left": [JOY_AXIS_LEFT_X, -1.0], "pad_right": [JOY_AXIS_LEFT_X, 1.0],
	"pad_up": [JOY_AXIS_LEFT_Y, -1.0], "pad_down": [JOY_AXIS_LEFT_Y, 1.0],
}

var game: Node
## True while the last input came from a controller; drives the on-screen hints.
var pad_active := false
## True while the last input was a key press; menus then keep keyboard focus.
var keyboard_menu_focus := false
var _had_panel := false
var _left_trigger := false
var _right_trigger := false
var _hinted := false
var _panel_key := ""
var _focus_index := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	register_actions()

static func register_actions() -> void:
	for action in STICK_ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, DEADZONE)
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = STICK_ACTIONS[action][0]
			motion.axis_value = STICK_ACTIONS[action][1]
			InputMap.action_add_event(action, motion)
	# Menu confirm and back must exist whatever the engine's built-in defaults are.
	for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var press := InputEventJoypadButton.new()
		press.device = -1
		press.button_index = pair[1]
		press.pressed = true
		if not InputMap.event_is_action(press, pair[0]):
			InputMap.action_add_event(pair[0], press)

## Left stick with a radial deadzone, on any connected pad.
static func move() -> Vector2:
	if not InputMap.has_action("pad_left"):
		return Vector2.ZERO
	return Input.get_vector("pad_left", "pad_right", "pad_up", "pad_down", DEADZONE)

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		if event.pressed:
			_set_pad(true)
			if press(event.button_index):
				get_viewport().set_input_as_handled()
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.5:
			_set_pad(true)
		# Triggers are analogue: act once on the way down.
		if event.axis == JOY_AXIS_TRIGGER_LEFT:
			_left_trigger = event.axis_value > 0.5
		elif event.axis == JOY_AXIS_TRIGGER_RIGHT:
			var down: bool = event.axis_value > 0.5
			if down and not _right_trigger and _field_ready():
				game.cast_slot(3)
			_right_trigger = down
	elif event is InputEventKey and event.is_pressed():
		_set_pad(false)
		keyboard_menu_focus = true
	elif (event is InputEventMouseButton or event is InputEventScreenTouch) and event.is_pressed():
		_set_pad(false)
		keyboard_menu_focus = false

func _set_pad(on: bool) -> void:
	if pad_active == on:
		return
	pad_active = on
	var hud: CanvasLayer = game.hud
	if on:
		# A pad in hand hides the automatic finger controls, as a key press does.
		if hud.touch.seen_finger and game.options.touch == "auto" and not hud.touch.on_phone():
			hud.touch.seen_finger = false
			hud.touch.apply_mode()
		if game.started and not _hinted:
			_hinted = true
			hud.toast("Controller: A talk  ·  B dodge  ·  X Y RB RT skills  ·  View bag  ·  Start pause")

func _shared() -> Node:
	return game.shared_presence if is_instance_valid(game.shared_presence) else null

func _field_ready() -> bool:
	return game.started and not get_tree().paused and ui_panel() == null and not game.input_locked()

## The front-most piece of UI that owns the pad, or null in the field.
func ui_panel() -> Control:
	var hud: CanvasLayer = game.hud
	for panel: Control in [hud.replace_save_panel, hud.select_panel, hud.pause_menu, hud.title_screen, hud.dialog_panel, hud.skill_panel, hud.windows, hud.bigmap, hud.help_panel]:
		if panel.is_visible_in_tree():
			return panel
	return null

## Handles one button. Returns false to leave it for the GUI (focus movement, confirm).
func press(button: JoyButton) -> bool:
	if game.world.region_stream.capital_transition:
		return true
	# The arrival scene reads the pad itself; chat is keyboard typing.
	if is_instance_valid(game.world.arrival) and game.world.arrival.locked():
		return false
	if is_instance_valid(game.online) and game.online.connected and game.online.chat_typing():
		return false
	var shared := _shared()
	if shared != null:
		if shared.qa_expedition:
			if button == JOY_BUTTON_A:
				game.interact()
			elif button == JOY_BUTTON_X:
				game.cast_slot(0)
			elif button == JOY_BUTTON_START:
				shared.qa_end()
			return true
		if shared.settlement_open():
			if button == JOY_BUTTON_B or button == JOY_BUTTON_START:
				shared.settlement_view.close()
				return true
			return false
		if shared.home_active() or shared.housing_pending:
			return false
	var hud: CanvasLayer = game.hud
	if button == JOY_BUTTON_START:
		hud.escape()
		return true
	var panel := ui_panel()
	if button == JOY_BUTTON_BACK:
		if panel == null:
			hud.open_menu("bag")
		elif panel in [hud.skill_panel, hud.windows, hud.bigmap]:
			hud.close_menu_pages()
		return true
	if panel != null:
		if button == JOY_BUTTON_B:
			hud.escape()
			return true
		if button == JOY_BUTTON_LEFT_SHOULDER or button == JOY_BUTTON_RIGHT_SHOULDER:
			if hud.flip_menu(-1 if button == JOY_BUTTON_LEFT_SHOULDER else 1):
				_panel_key = ""
			return true
		return false
	if not game.started or get_tree().paused:
		return false
	# A button left focused by an earlier menu must not fire in the field.
	get_viewport().gui_release_focus()
	if game.input_locked():
		return true
	if game.persistent_realm and button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B]: return true
	match button:
		JOY_BUTTON_A:
			game.player.auto_run = Vector2.ZERO
			game.player.stop_follow()
			game.interact()
		JOY_BUTTON_LEFT_STICK: game.player.toggle_auto_run()
		JOY_BUTTON_B: game.player.dodge()
		JOY_BUTTON_X: game.cast_slot(4 if _left_trigger else 0)
		JOY_BUTTON_Y: game.cast_slot(5 if _left_trigger else 1)
		JOY_BUTTON_RIGHT_SHOULDER: game.cast_slot(2)
		JOY_BUTTON_LEFT_SHOULDER: game.cycle_target()
		JOY_BUTTON_DPAD_LEFT: game.town.quick(0)
		JOY_BUTTON_DPAD_UP: game.town.quick(1)
		JOY_BUTTON_DPAD_RIGHT: game.town.quick(2)
		JOY_BUTTON_DPAD_DOWN: game.swap_chorling()
		JOY_BUTTON_RIGHT_STICK: game.command_chorling()
	return true

func _process(_delta: float) -> void:
	if (pad_active or keyboard_menu_focus) and game != null and game.hud != null:
		keep_focus()

## Gives the open menu a focused control, and restores the place after a redraw.
func keep_focus() -> void:
	var shared := _shared()
	if shared != null and (shared.home_active() or shared.settlement_open()):
		return
	var social: bool = shared != null and shared.social_panel_open()
	var panel: Control = shared.social_ui.panel if social else ui_panel()
	var owner := get_viewport().gui_get_focus_owner()
	if panel == null:
		# A button left focused by a closed menu must not eat Space (dodge)
		# in the field; a visible text field (chat) keeps its focus.
		if _had_panel and owner != null and not owner.is_visible_in_tree():
			get_viewport().gui_release_focus()
		_had_panel = false
		_panel_key = ""
		return
	_had_panel = true
	var hud: CanvasLayer = game.hud
	if not pad_active and (panel == hud.skill_panel or (panel == hud.windows and hud.windows.mode in ["journal", "options"])):
		return  # frozen panels keep their current keyboard behaviour
	var roots: Array[Node] = [panel]
	if panel == hud.bigmap:
		roots = [hud.map_nav, hud.map_close, hud.map_legend]
	var key: String = "social:" + shared.social_ui.section if social else "%d:%s" % [panel.get_instance_id(), hud.windows.mode]
	if owner is LineEdit and owner.is_visible_in_tree():
		return  # typing somewhere (chat, search, rename): never steal it
	if key == _panel_key and owner != null and owner.is_visible_in_tree() and roots.any(func(r): return r == owner or r.is_ancestor_of(owner)):
		_focus_index = maxi(0, focusables(roots).find(owner))
		return
	# Prefer a page's own contents over the tab strip above it.
	var list := focusables([hud.windows.body]) if panel == hud.windows else []
	if list.is_empty():
		list = focusables(roots)
	if list.is_empty():
		return
	if key != _panel_key:
		_panel_key = key
		_focus_index = 0
		# Start on an action, not a text field: bag search / social handle
		# entry would swallow the menu keys (I, J, Q, E) as typing.
		for i in list.size():
			if not list[i] is LineEdit:
				_focus_index = i
				break
	var chosen: Control = list[mini(_focus_index, list.size() - 1)]
	var parent := chosen.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.follow_focus = true
		parent = parent.get_parent()
	chosen.grab_focus()

static func focusables(roots: Array) -> Array:
	var out := []
	for root: Node in roots:
		var nodes: Array = [root] + root.find_children("*", "Control", true, false)
		for node in nodes:
			if node is Control and node.focus_mode == Control.FOCUS_ALL and node.is_visible_in_tree() and not (node is BaseButton and node.disabled) and not node.is_queued_for_deletion():
				out.append(node)
	return out
