extends CanvasLayer
## Illustrated village tours and a clean, skippable capital arrival film.
const Weather := preload("res://scripts/weather.gd")
const Interiors := preload("res://scripts/interiors.gd")
const SKY_CREST_PATH := "res://art/arrivals/cloudgrove_painted.png"
const CREST_PATH := "res://art/arrivals/chimecross_painted.png"
# Preserve the preview/test accessor without keeping both plates resident.
var SKY_CREST: Texture2D:
	get:
		return load(SKY_CREST_PATH) as Texture2D
var CREST: Texture2D:
	get:
		return load(CREST_PATH) as Texture2D
const HAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const CHIME := "Chimecross"
const SKY := "Cloudgrove"
const CAPITAL := "Lebellia"
const CAPITAL_FILM := "res://art/arrivals/lebellia_arrival.ogv"
const CAPITAL_TIMEOUT := 43.0
const TITLE_BEAT := 1.9
const SHOT_BEAT := 1.65
const RETURN_BEAT := 2.05
const GAME_LABEL_LAYER := 1 << 19
const SHOTS := [
	["The Village Bell", Vector3(-1.6, 1.05, -0.8), Vector3(4.2, 9.0, 15.6), 25.0],
	["Bramble's Market", Vector3(-9.2, 1.0, 5.9), Vector3(10.0, 7.0, 1.0), 39.0],
	["The Old Waterwheel", Vector3(6.25, 1.35, -5.4), Vector3(1.7, 4.9, 8.5), 39.0],
]
const SKY_SHOTS := [
	["Skybridge Landing", Vector3(30, 0.2, -160.5), Vector3(11.0, 12.5, 23.0), 46.0],
	["Kitefen Terraces", Vector3(30, 0.95, -138.0), Vector3(-8.8, 9.5, 15.5), 42.0],
	["Cloudbell Overlook", Vector3(78.5, 1.1, -173.0), Vector3(7.5, 9.0, 15.0), 43.0],
]


var world: Node3D
var game: Node
var scenic := Camera3D.new()
var shade := ColorRect.new()
var crest := TextureRect.new()
var caption := Label.new()
var skip := Button.new()
var root := Control.new()
var film := VideoStreamPlayer.new()
var capital_inside := false
var capital_pending := false
var capital_unsaved := false
var village_tours_enabled := true
var mode := ""
var elapsed := 0.0
var last_zone := ""
var active_town := CHIME
var town_state := {}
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
	root.add_child(film)
	film.expand = true
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.finished.connect(finish)
	film.hide()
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
	var film_scale := minf(view.x / 16.0, view.y / 9.0)
	film.size = Vector2(16, 9) * film_scale
	film.position = (view - film.size) * 0.5
	var art_size := crest.texture.get_size() if crest.texture != null else Vector2(16.0, 9.0)
	if art_size.x <= 0.0 or art_size.y <= 0.0:
		art_size = Vector2(16.0, 9.0)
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
	if view.x < view.y:  # portrait: the title is wide enough to run under Skip, so sit above it
		caption.position.y = skip.position.y - caption.size.y - 10.0
	caption.add_theme_font_size_override("font_size", clampi(roundi(view.y * 0.061), 27, 45))

func begin_play(fresh: bool, village_tours: bool = true) -> void:
	if mode != "":
		finish()
	last_zone = ""
	capital_inside = Weather.zone_at(game.player.global_position) == CAPITAL
	capital_pending = false
	capital_unsaved = false
	village_tours_enabled = village_tours
	# Saves that already reached the capital do not get the film again.
	if not fresh and (capital_inside or CAPITAL in game.flags.get("discovered_regions", [])):
		game.flags["lebellia_intro_seen"] = true
	town_state = {CHIME: {"away": 0.0, "pending": false, "first": false}, SKY: {"away": 0.0, "pending": false, "first": false}}
	if village_tours_enabled and not fresh and not game.flags.has("cloudgrove_intro_seen"):
		# Keep veteran saves quiet. New arrivals still get the tour after loading in another region.
		game.flags["cloudgrove_intro_seen"] = SKY in game.flags.get("discovered_regions", []) or Weather.zone_at(game.player.global_position) == SKY
	if village_tours_enabled and not fresh and game.flags.get("cloudgrove_intro_seen") == false and Weather.zone_at(game.player.global_position) == SKY:
		town_state[SKY].first = true
	story_available = fresh
	set_process(true)

func locked() -> bool:
	return mode == "story" or mode == "capital"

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
		var inside := zone == CAPITAL
		if inside and not capital_inside and not game.flags.get("lebellia_intro_seen", false):
			capital_pending = true
		elif not inside:
			capital_pending = false
		capital_inside = inside
		if capital_pending and not game.input_locked() and not game.in_combat():
			capital_pending = false
			_open_capital()
			if mode == "capital":
				return
		if not village_tours_enabled:
			return
		for town in [CHIME, SKY]:
			var state: Dictionary = town_state[town]
			if zone != town:
				state.pending = false
				state.first = false
				state.away += delta
				continue
			if last_zone != town and state.away > 2.0:
				state.pending = true
			state.away = 0.0
			if town == SKY and last_zone != "" and last_zone != SKY and not game.flags.get("cloudgrove_intro_seen", false):
				game.flags["cloudgrove_intro_seen"] = false
				state.first = true
			if game.input_locked() or game.in_combat():
				continue
			if town == CHIME and story_available and not game.flags.get("chimecross_intro_seen", false):
				_open("story", town)
			if mode.is_empty() and state.first:
				state.first = false
				state.pending = false
				_open("story", town)
			elif mode.is_empty() and state.pending:
				state.pending = false
				_open("return", town)
		last_zone = zone
		return
	elapsed += delta
	if mode == "capital":
		# Counts as seen once it really plays, so a video that fails to start can retry.
		if film.stream_position > 0.01 and not game.flags.get("lebellia_intro_seen", false):
			game.flags["lebellia_intro_seen"] = true
			capital_unsaved = true
		if Weather.zone_at(game.player.global_position) != CAPITAL or elapsed >= CAPITAL_TIMEOUT or (elapsed > 2.75 and film.stream_position <= 0.01):
			finish()
		return
	if mode == "return":
		if Weather.zone_at(game.player.global_position) != active_town or game.hud.blocking() or elapsed >= RETURN_BEAT:
			finish()
		else:
			crest.modulate.a = minf(smoothstep(0.0, 0.22, elapsed), smoothstep(0.0, 0.35, RETURN_BEAT - elapsed))
		return
	var shots: Array = SKY_SHOTS if active_town == SKY else SHOTS
	if elapsed >= TITLE_BEAT + SHOT_BEAT * shots.size():
		finish()
	elif elapsed >= TITLE_BEAT:
		var shot_id := int((elapsed - TITLE_BEAT) / SHOT_BEAT)
		var beat := fmod(elapsed - TITLE_BEAT, SHOT_BEAT) / SHOT_BEAT
		_show_shot(shots, shot_id, beat)
	else:
		var alpha := smoothstep(0.0, 0.32, elapsed)
		crest.modulate.a = alpha

func _show_shot(shots: Array, shot_id: int, beat: float) -> void:
	var shot: Array = shots[shot_id]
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

func _open(next: String, town: String) -> void:
	active_town = town
	var plate_path := SKY_CREST_PATH if town == SKY else CREST_PATH
	if crest.texture == null or crest.texture.resource_path != plate_path:
		crest.texture = load(plate_path) as Texture2D
		if crest.texture == null:
			push_warning("Arrival illustration unavailable: " + plate_path)
	mode = next
	elapsed = 0.0
	last_shot = -1
	_layout()
	root.show()
	crest.show()
	caption.hide()
	shade.visible = locked()
	shade.color = Color(0.09, 0.12, 0.25, 0.56) if town == SKY else Color(0.10, 0.11, 0.07, 0.56)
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

func _open_capital() -> void:
	if not ResourceLoader.exists(CAPITAL_FILM):
		return
	var stream := load(CAPITAL_FILM) as VideoStream
	if stream == null:
		return
	mode = "capital"
	elapsed = 0.0
	old_hud_visible = game.hud.visible
	game.hud.hide()
	game.player.velocity = Vector3.ZERO
	game.player.dodge_time = 0.0
	game.player.touch_input = Vector2.ZERO
	_layout()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.color = Color.BLACK
	shade.show()
	crest.hide()
	caption.hide()
	skip.show()
	film.stream = stream
	film.show()
	root.show()
	film.play()

func finish() -> void:
	if mode == "capital":
		film.stop()
		film.hide()
		film.stream = null
		game.hud.visible = old_hud_visible
		if capital_unsaved and game.started and game.player.alive:
			capital_unsaved = false
			game.save_game()
	elif locked():
		if active_town == SKY:
			game.flags["cloudgrove_intro_seen"] = true
			game.save_game()
		else:
			game.flags["chimecross_intro_seen"] = true
			story_available = false
		for marker in label_layers:
			if is_instance_valid(marker):
				marker.layers = label_layers[marker]
		label_layers.clear()
		world.camera.make_current()
		world._follow(1.0)
		game.hud.visible = old_hud_visible
		if active_town == CHIME and game.hud.banner_time <= 0.0:
			game.hud.banner("Chimecross", "The wheel has stopped. Talk to Elder Wren.")
	mode = ""
	root.hide()
