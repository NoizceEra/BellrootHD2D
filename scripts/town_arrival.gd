extends CanvasLayer
## An illustrated arrival plate and optional real-time vignette. No video payload.
const Weather := preload("res://scripts/weather.gd")
const Interiors := preload("res://scripts/interiors.gd")
const CREST := preload("res://art/arrivals/chimecross_painted.png")
const HAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const CHIME := "Chimecross"
const TITLE_BEAT := 1.9
const SHOT_BEAT := 1.65
const RETURN_BEAT := 2.05
const GAME_LABEL_LAYER := 1 << 19
const SHOTS := [
	["The Village Bell", Vector3(-1.6, 1.05, -0.8), Vector3(4.2, 9.0, 15.6), 25.0],
	["Bramble's Market", Vector3(-9.2, 1.0, 5.9), Vector3(0.9, 4.7, 8.3), 39.0],
	["The Old Waterwheel", Vector3(6.25, 1.35, -5.4), Vector3(1.7, 4.9, 8.5), 39.0],
]

var world: Node3D
var game: Node
var scenic := Camera3D.new()
var shade := ColorRect.new()
var crest := TextureRect.new()
var caption := Label.new()
var skip := Button.new()
var root := Control.new()
var mode := ""
var elapsed := 0.0
var last_zone := ""
var away_for := 0.0
var has_left := false
var pending_return := false
var story_available := false
var old_hud_visible := true
var last_shot := -1
var label_layers := {}

func setup(w: Node3D, g: Node) -> void:
	world = w
	game = g
	layer = 42
	world.add_child(scenic)
	scenic.cull_mask = world.camera.cull_mask & ~GAME_LABEL_LAYER
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_full(shade)
	shade.color = Color(0.10, 0.11, 0.07, 0.52)
	root.add_child(crest)
	crest.texture = CREST
	crest.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_SCALE
	crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(caption)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font", HAND)
	caption.add_theme_color_override("font_color", Color("fff1c5"))
	caption.add_theme_color_override("font_outline_color", Color("2a211a"))
	caption.add_theme_constant_override("outline_size", 12)
	root.add_child(skip)
	skip.text = "Skip tour"
	skip.focus_mode = Control.FOCUS_NONE
	skip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	skip.add_theme_color_override("font_color", Color("fff1d4"))
	skip.add_theme_font_size_override("font_size", 16)
	for state in ["normal", "hover", "pressed", "focus"]:
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("5b3c2d") if state == "hover" else Color("39291d")
		plate.border_color = Color("d5a467")
		plate.set_border_width_all(2)
		plate.set_corner_radius_all(12)
		skip.add_theme_stylebox_override(state, plate)
	skip.pressed.connect(finish)
	get_viewport().size_changed.connect(_layout)
	root.hide()
	set_process(false)

func _add_full(c: Control) -> void:
	root.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var art_size := CREST.get_size()
	var scale := minf(view.x * 0.88 / art_size.x, view.y * 0.82 / art_size.y)
	if mode == "return":
		scale = minf(view.x * 0.60 / art_size.x, view.y * 0.39 / art_size.y)
	var card := art_size * scale
	var at := (view - card) * 0.5
	if mode == "return":
		at.y = view.y * 0.065
	crest.position = at
	crest.size = card
	skip.size = Vector2(122, 47)
	skip.position = view - skip.size - Vector2(28, 25)
	caption.size = Vector2(view.x * 0.84, 60)
	caption.position = Vector2(view.x * 0.08, view.y - 94)
	caption.add_theme_font_size_override("font_size", clampi(roundi(view.y * 0.061), 27, 45))

func begin_play(fresh: bool) -> void:
	if mode != "":
		finish()
	last_zone = ""
	away_for = 0.0
	has_left = false
	pending_return = false
	story_available = fresh
	set_process(true)

func locked() -> bool:
	return mode == "story"

func _input(event: InputEvent) -> void:
	if locked() and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
			finish()
		get_viewport().set_input_as_handled()
	elif locked() and event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
		finish()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not game.started or not game.player.alive:
		if mode != "":
			finish()
		return
	if mode == "":
		var at: Vector3 = game.player.global_position
		if Interiors.at(at) != "":
			return
		var zone := Weather.zone_at(at)
		if zone == CHIME and last_zone != CHIME and has_left:
			pending_return = true
			has_left = false
		if zone != CHIME:
			pending_return = false
			away_for += delta
			if away_for > 2.0:
				has_left = true
		else:
			away_for = 0.0
			if not game.hud.blocking():
				if story_available and not game.flags.get("chimecross_intro_seen", false):
					_open("story")
				elif pending_return:
					pending_return = false
					_open("return")
		last_zone = zone
		return
	elapsed += delta
	if mode == "return":
		if Weather.zone_at(game.player.global_position) != CHIME or game.hud.blocking() or elapsed >= RETURN_BEAT:
			finish()
		else:
			crest.modulate.a = minf(smoothstep(0.0, 0.22, elapsed), smoothstep(0.0, 0.35, RETURN_BEAT - elapsed))
		return
	if elapsed >= TITLE_BEAT + SHOT_BEAT * SHOTS.size():
		finish()
	elif elapsed >= TITLE_BEAT:
		var shot_id := int((elapsed - TITLE_BEAT) / SHOT_BEAT)
		var beat := fmod(elapsed - TITLE_BEAT, SHOT_BEAT) / SHOT_BEAT
		_show_shot(shot_id, beat)
	else:
		var alpha := smoothstep(0.0, 0.32, elapsed)
		crest.modulate.a = alpha

func _show_shot(shot_id: int, beat: float) -> void:
	var shot: Array = SHOTS[shot_id]
	var target: Vector3 = shot[1]
	var offset: Vector3 = shot[2]
	scenic.position = target + offset + Vector3(lerpf(-0.6, 0.77, beat), lerpf(0.25, 0.0, beat), lerpf(0.42, -0.42, beat))
	scenic.look_at(target)
	if last_shot != shot_id:
		scenic.fov = float(shot[3])
		scenic.make_current()
		last_shot = shot_id
		caption.text = shot[0]
		caption.show()
		crest.hide()
	shade.color = Color(0.09, 0.08, 0.05, 0.68 * maxf(1.0 - smoothstep(0.0, 0.15, beat), smoothstep(0.87, 1.0, beat)))
	caption.modulate.a = smoothstep(0.02, 0.19, beat)

func _open(next: String) -> void:
	mode = next
	elapsed = 0.0
	last_shot = -1
	_layout()
	root.show()
	crest.show()
	caption.hide()
	shade.visible = locked()
	shade.color = Color(0.10, 0.11, 0.07, 0.56)
	skip.visible = locked()
	root.mouse_filter = Control.MOUSE_FILTER_STOP if locked() else Control.MOUSE_FILTER_IGNORE
	if locked():
		old_hud_visible = game.hud.visible
		game.hud.hide()
		# Labels stay live and enabled for the player camera, just not the tour.
		for marker in world.find_children("*", "Label3D", true, false):
			label_layers[marker] = marker.layers
			marker.layers = GAME_LABEL_LAYER
		game.player.velocity = Vector3.ZERO
		game.player.dodge_time = 0.0
		game.player.touch_input = Vector2.ZERO
	crest.modulate.a = 0.0

func finish() -> void:
	if locked():
		game.flags["chimecross_intro_seen"] = true
		story_available = false
		for marker in label_layers:
			if is_instance_valid(marker):
				marker.layers = label_layers[marker]
		label_layers.clear()
		world.camera.make_current()
		world._follow(1.0)
		game.hud.visible = old_hud_visible
		if game.hud.banner_time <= 0.0:
			game.hud.banner("Chimecross", "The wheel has stopped. Talk to Elder Wren.")
	mode = ""
	root.hide()
