extends Node3D
## Bellroot pixel-sheet avatar for a server-owned network actor.
## Render-only, with no collision, local inventory, or gameplay authority.
const ContentIds := preload("res://scripts/world_content_ids.gd")
const LabelCull := preload("res://scripts/label_cull.gd")
const HERO_IDS := ContentIds.HERO_IDS
const ENEMY_IDS := ContentIds.ENEMY_IDS
const Look := preload("res://scripts/look.gd")
const ChorlingData:=preload("res://scripts/data.gd")
const ChorlingArt:=preload("res://scripts/enemy.gd")
var companion_id:=""
var companion_sprite:Sprite3D
var companion_frame:=""
func _companion_visual(id:String)->void:
	if enemy or not presence_only:
		return
	if not ChorlingData.CHORLINGS.has(id):
		id=""
	if id==companion_id:
		return
	companion_id=id
	companion_frame=""
	if id=="":
		if is_instance_valid(companion_sprite):
			companion_sprite.queue_free()
		companion_sprite=null
		return
	if not is_instance_valid(companion_sprite):
		companion_sprite=Sprite3D.new()
		add_child(companion_sprite)
		companion_sprite.position=Vector3(.9,0,.7)
		companion_sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		companion_sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		companion_sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		companion_sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		companion_sprite.visibility_range_end=30.0
	var tex:=ChorlingArt.frame_of(id,0,0)
	companion_sprite.texture=tex
	companion_sprite.pixel_size=.022*96.0/tex.get_height()
	companion_sprite.offset=Vector2(0,tex.get_height()*(.5-9.0/96.0))
	companion_sprite.modulate=ChorlingData.CHORLINGS[id].get("tint",Color.WHITE)

var look_id := ""

var sprite := Sprite3D.new()
var plate := Label3D.new()
var sheet: Texture2D
# Separate remote cache so a crowd cannot evict the local hero's hot frames.
const REMOTE_FRAME_CAP:=640
static var base_frames:={}
static var remote_frames:={}
static var compose_frame:=-1
static var composed_this_frame:=0
static var total_compositions:=0
var sheet_key:=""
var shown_key:=""
var shown_look:=""
var pending_visual:=false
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
var party_marker := "" # party_markers_v1 tag, e.g. "bell" -> plate "[bell] Name"
var title_label := "" # titles_v1 server-authored label -> plate "Name · Title"
var away := false # away_status_v1 flag -> plate "Name (away)", note stays in /who
var ping_kind := "" # party_ping_v1 flash -> plate "Name [!help]" for a few seconds
var ping_until_msec := 0

func configure(name: String, kind: String, is_enemy := false, appearance := "") -> void:
	label_name = name
	enemy = is_enemy
	look_id = appearance if not is_enemy and appearance.begins_with("look:") else ""
	var id: String = kind if kind in (ENEMY_IDS if enemy else HERO_IDS) else ("imp" if enemy else "bellstaff")
	if enemy:
		id=ChorlingArt.variant_for(id,appearance)
	var source: String = "res://art/%s/%s.png" % ["enemies" if enemy else "heroes", id]
	sheet_key=source
	# ResourceLoader only: a raw filesystem fallback breaks in exported
	# builds (C02) and shipped hero/enemy PNG imports are pinned, so a
	# null here is a genuinely missing sheet, warned about below.
	sheet = load(source) as Texture2D
	if sheet == null:
		push_warning("Network preview art missing: " + source)
		return
	cell = int(sheet.get_height() / 8)
	_show_frame(0,0)
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = true
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if presence_only and OS.has_feature("web") else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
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
	plate.add_to_group("nameplate") # wave 79: Alt+V sweep
	plate.set_meta("plate_always", true) # peer/foe plate text is never empty
	add_child(plate)
	_render_health()

static func reset_remote_cache() -> void:
	remote_frames.clear()
	base_frames.clear()
	compose_frame=-1
	composed_this_frame=0
	total_compositions=0

func _base_frame(dir: int,col: int) -> Texture2D:
	var key:="%s/%d/%d" % [sheet_key,dir,col]
	if not base_frames.has(key):
		var tex:=AtlasTexture.new()
		tex.atlas=sheet
		tex.region=Rect2(col*cell,dir*cell,cell,cell)
		base_frames[key]=tex
	return base_frames[key]

func _show_frame(dir: int,col: int) -> void:
	var key:="%s/%s/%d/%d/%d" % [sheet_key,look_id,dir,col,Look.asset_generation]
	if key==shown_key and not pending_visual:
		return
	var texture: Texture2D
	if look_id.is_empty():
		texture=_base_frame(dir,col)
	else:
		var remote_key:="%s/%d/%d/%d" % [look_id,dir,col,Look.asset_generation]
		texture=Look.cached_frame(look_id,dir,col)
		if texture==null:
			texture=remote_frames.get(remote_key) as Texture2D
		if texture==null:
			var frame_id:=Engine.get_process_frames()
			if frame_id!=compose_frame:
				compose_frame=frame_id
				composed_this_frame=0
			if composed_this_frame<1:
				composed_this_frame+=1
				total_compositions+=1
				texture=ImageTexture.create_from_image(Look.compose(look_id,dir,col))
				if remote_frames.size()>=REMOTE_FRAME_CAP:
					remote_frames.erase(remote_frames.keys().front())
				remote_frames[remote_key]=texture
		if texture==null:
			# Preserve a composed frame for this look rather than flickering to
			# default art. A newly joined/changed look gets a cheap atlas fallback.
			if shown_look!=look_id or sprite.texture==null:
				sprite.texture=_base_frame(dir,col)
				shown_look=""
			pending_visual=true
			return
	if sprite.texture!=texture:
		sprite.texture=texture
	shown_key=key
	shown_look=look_id
	pending_visual=false

func apply_snapshot(data: Dictionary) -> void:
	if data.has("companion"):
		_companion_visual(str(data.companion))
	if not enemy:
		var appearance: String = str(data.get("look", look_id))
		if appearance != look_id:
			look_id = appearance if appearance.begins_with("look:") else ""
			# Update immediately even when the character is standing still.
			if sheet != null:
				_show_frame(facing,0)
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
	var old_hp:=hp
	var old_max:=max_hp
	var old_alive:=alive
	hp = maxi(0, int(data.get("hp", hp)))
	max_hp = maxi(1, int(data.get("max_hp", max_hp)))
	alive = hp > 0 if enemy else bool(data.get("alive", hp > 0))
	if old_hp!=hp or old_max!=max_hp or old_alive!=alive:
		_render_health()

func set_title(title: String) -> void:
	if title == title_label:
		return
	title_label = title
	_render_health()

func set_away(is_away: bool) -> void:
	if is_away == away:
		return
	away = is_away
	_render_health()

func set_ping(kind: String) -> void:
	ping_kind = kind
	ping_until_msec = Time.get_ticks_msec() + 4000 if not kind.is_empty() else 0
	_render_health()

func set_party_marker(marker: String) -> void:
	if marker == party_marker:
		return
	party_marker = marker
	_render_health()

func _render_health() -> void:
	var shown_name := ("[%s] %s" % [party_marker, label_name]) if not party_marker.is_empty() else label_name
	if not title_label.is_empty():
		shown_name += " · " + title_label
	if away:
		shown_name += " (away)"
	if not ping_kind.is_empty():
		shown_name += " [!%s]" % ping_kind
	plate.text = shown_name if presence_only else "%s  %d/%d%s" % [shown_name, hp, max_hp, "" if alive else "  KO"]
	plate.visible = LabelCull.plates_shown # wave 79: peers spawning while hidden stay hidden
	plate.modulate = Color("f5d2b5") if enemy else (Color("ff9999") if not alive else Color("d1f6e7"))
	sprite.modulate = Color(0.55, 0.55, 0.6, 0.7) if not alive else Color.WHITE

func _process(delta: float) -> void:
	if not ping_kind.is_empty() and Time.get_ticks_msec() >= ping_until_msec:
		ping_kind = ""
		_render_health()
	if not initialized or sheet == null:
		return
	position = position.lerp(target_position, 1.0 - exp(-13.0 * delta))
	# Keep distant avatars from endlessly running after their last network update.
	if Time.get_ticks_msec() - last_snapshot_msec > 450:
		moving = false
	anim_clock += delta * (8.0 if moving else 3.0)
	var col := 4 + int(anim_clock) % 6 if moving else int(anim_clock) % 4
	_show_frame(facing,col)
	if is_instance_valid(companion_sprite) and companion_id!="":
		var frame:=int(anim_clock/2.0)%4
		var key:="%d/%d"%[facing,frame]
		if key!=companion_frame:
			companion_sprite.texture=ChorlingArt.frame_of(companion_id,facing,frame)
			companion_frame=key
		companion_sprite.position.y=absf(sin(anim_clock*.7))*.08
