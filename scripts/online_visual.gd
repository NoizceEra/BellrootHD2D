extends Node3D
## Bellroot pixel-sheet avatar for a server-owned network actor.
## Render-only, with no collision, local inventory, or gameplay authority.
const HERO_IDS := ["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]
const ENEMY_IDS := ["imp", "wisp", "golem", "mossbell", "knockroot", "cloudray", "glimmermoth", "lanternsnail", "rainwick", "boss"]
const Look := preload("res://scripts/look.gd")
var look_id := ""

var sprite := Sprite3D.new()
var plate := Label3D.new()
var sheet: Texture2D
var frames := {}
var cell := 80
var enemy := false
var presence_only := false
var target_position := Vector3.ZERO
var previous_target := Vector3.ZERO
var initialized := false
var facing := 0
var anim_clock := 0.0
var moving := false
var last_snapshot_msec := 0
var hp := 100
var max_hp := 100
var alive := true
var label_name := "Bellkeeper"

func configure(name: String, kind: String, is_enemy := false, appearance := "") -> void:
	label_name = name
	enemy = is_enemy
	look_id = appearance if not is_enemy and appearance.begins_with("look:") else ""
	var id: String = kind if kind in (ENEMY_IDS if enemy else HERO_IDS) else ("imp" if enemy else "bellstaff")
	var source: String = "res://art/%s/%s.png" % ["enemies" if enemy else "heroes", id]
	sheet = load(source) as Texture2D
	if sheet == null:
		# Headless tests can run before Godot has imported the source PNGs.
		var raw: Image = Image.load_from_file(ProjectSettings.globalize_path(source))
		if raw != null:
			sheet = ImageTexture.create_from_image(raw)
	if sheet == null:
		push_warning("Network preview art missing: " + source)
		return
	cell = int(sheet.get_height() / 8)
	sprite.texture = _frame(0, 0)
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = true
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	sprite.pixel_size = (0.025 * (96.0 if enemy else 80.0)) / float(cell)
	sprite.offset = Vector2(0.0, cell * (0.5 - (9.0 / (96.0 if enemy else 80.0))))
	add_child(sprite)
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	plate.no_depth_test = true
	plate.font_size = 27
	plate.outline_size = 9
	plate.pixel_size = 0.006
	plate.position.y = 2.05
	add_child(plate)
	_render_health()

func _frame(dir: int, col: int) -> Texture2D:
	if not look_id.is_empty():
		return Look.frame(look_id, dir, col)
	var key: String = "%d/%d" % [dir, col]
	if not frames.has(key):
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(col * cell, dir * cell, cell, cell)
		frames[key] = tex
	return frames[key]

func apply_snapshot(data: Dictionary) -> void:
	if not enemy:
		var appearance: String = str(data.get("look", look_id))
		if appearance != look_id:
			look_id = appearance if appearance.begins_with("look:") else ""
			# Update immediately even when the character is standing still.
			if sheet != null:
				sprite.texture = _frame(facing, 0)
	target_position = Vector3(
		clampf(float(data.get("x", 0.0)), -5000.0, 5000.0),
		0.0,
		clampf(float(data.get("z", 0.0)), -5000.0, 5000.0)
	)
	if not initialized:
		position = target_position
		previous_target = target_position
		initialized = true
	var direction: Vector3 = target_position - previous_target
	moving = direction.length() > 0.025
	if moving:
		facing = wrapi(int(round(atan2(direction.x, direction.z) / (PI / 4.0))), 0, 8)
	previous_target = target_position
	last_snapshot_msec = Time.get_ticks_msec()
	if position.distance_to(target_position) > 8.0:
		position = target_position
	hp = maxi(0, int(data.get("hp", hp)))
	max_hp = maxi(1, int(data.get("max_hp", max_hp)))
	alive = hp > 0 if enemy else bool(data.get("alive", hp > 0))
	_render_health()

func _render_health() -> void:
	plate.text = label_name if presence_only else "%s  %d/%d%s" % [label_name, hp, max_hp, "" if alive else "  KO"]
	plate.modulate = Color("f5d2b5") if enemy else (Color("ff9999") if not alive else Color("d1f6e7"))
	sprite.modulate = Color(0.55, 0.55, 0.6, 0.7) if not alive else Color.WHITE

func _process(delta: float) -> void:
	if not initialized or sheet == null:
		return
	position = position.lerp(target_position, 1.0 - exp(-13.0 * delta))
	# Keep distant avatars from endlessly running after their last network update.
	if Time.get_ticks_msec() - last_snapshot_msec > 450:
		moving = false
	anim_clock += delta * (8.0 if moving else 3.0)
	var col := 4 + int(anim_clock) % 6 if moving else int(anim_clock) % 4
	sprite.texture = _frame(facing, col)
