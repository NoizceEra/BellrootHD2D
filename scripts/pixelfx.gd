extends Node3D
class_name PixelFX
## Pixel-art VFX for the HD-2D world: billboarded sprite sheets rendered by pixelfx.
##
## Sheets come from https://github.com/patch-gg/pixelfx (MIT):
##   node tools/render.mjs holy/heal --sheet --out art/vfx
## Each effect is a folder with <name>.png (uniform frame grid) + <name>.json (TexturePacker frames, 30 fps).
##
## Usage:
##   PixelFX.spawn(self, "lightning/zap-hit", pos)                          # one-shot
##   PixelFX.spawn(self, "weather/fog/fog", pos, {"loop": true, "alpha": 0.4})
##   PixelFX.spawn(self, "holy/heal/heal", pos, {"height": 2.2}).auto_free()

signal finished

const ROOT := "res://art/vfx/"
const DEFAULT_PIXEL := 0.02
const Lite:=preload("res://scripts/lite.gd")
const METADATA_CAP := 32
static var metadata_cache: Dictionary={}
static var metadata_hits:=0
static var metadata_misses:=0
static func metadata(rid: String)->Dictionary:
	if metadata_cache.has(rid):
		metadata_hits+=1
		var entry: Dictionary=metadata_cache[rid]
		metadata_cache.erase(rid)
		metadata_cache[rid]=entry
		return entry
	metadata_misses+=1
	var data=JSON.parse_string(FileAccess.get_file_as_string(sheet_path(rid)))
	if not data is Dictionary or not data.get("frames",[]) is Array:
		return {}
	var rects: Array[Rect2]=[]
	var rate:=30.0
	for entry in data.frames:
		if not entry is Dictionary:
			return {}
		var f: Dictionary=entry.get("frame",{})
		var rect:=Rect2(float(f.get("x",0)),float(f.get("y",0)),float(f.get("w",0)),float(f.get("h",0)))
		if rect.size.x<=0 or rect.size.y<=0:
			return {}
		rects.append(rect)
		if float(entry.get("duration",0))>0:
			rate=1000.0/float(entry.duration)
	if rects.is_empty():
		return {}
	if metadata_cache.size()>=METADATA_CAP:
		metadata_cache.erase(metadata_cache.keys().front())
	var result: Dictionary={"frames":rects,"fps":rate}
	metadata_cache[rid]=result
	return result

var frames: Array[Rect2] = []
var fps := 30.0
var looping := false
var finished_once := false

var _sprite: Sprite3D
var _acc := 0.0
var _index := 0

static func sheet_path(fx_id: String) -> String:
	return texture_path(fx_id).trim_suffix(".png") + ".json"

static func texture_path(id:String)->String:
	if id.begins_with("optional/"):
		return "res://bellroot_optional/ambient/"+id.trim_prefix("optional/")+".png"
	return ROOT+id+".png"

## pixelfx writes art/vfx/<category>/<name>/<name>.png, so accept both
## "holy/heal" and "holy/heal/heal".
static func resolve(fx_id: String) -> String:
	if fx_id in ["optional/falling-leaves","optional/fog"]:
		return fx_id if FileAccess.file_exists(texture_path(fx_id)) else ""
	if ResourceLoader.exists(ROOT + fx_id + ".png"):
		return fx_id
	var doubled := fx_id + "/" + fx_id.get_file()
	if ResourceLoader.exists(ROOT + doubled + ".png"):
		return doubled
	return ""

static func has_sheet(fx_id: String) -> bool:
	return not resolve(fx_id).is_empty()

## First id in `candidates` that exists on disk, or "".
static func pick(candidates: Array) -> String:
	for id in candidates:
		if has_sheet(id):
			return resolve(id)
	return ""

## Spawn an effect at a world position. `opts` (all optional):
##   loop (bool), fps (float), alpha (float 0..1), height (world units for one cell),
##   pixel_size (overrides height), tint (Color), additive (bool), flip (bool),
##   face_camera (bool, default true), offset (Vector3)
static func spawn(parent: Node, fx_id: String, pos: Vector3, opts := {}) -> PixelFX:
	if Lite.on():
		return null
	if parent.is_inside_tree() and not opts.get("loop",false):
		var count:=0
		for n in parent.get_tree().get_nodes_in_group("bellroot_one_shot_fx"):
			if not n.is_queued_for_deletion():
				count+=1
		if count>=32:
			return null
	if fx_id.is_empty() or not has_sheet(fx_id):
		return null
	var fx := PixelFX.new()
	fx.name = "fx_" + fx_id.get_file()
	fx.setup(fx_id, opts)
	if fx.frames.is_empty():
		fx.free()
		return null
	parent.add_child(fx)
	if not fx.looping:
		fx.add_to_group("bellroot_one_shot_fx")
		fx.auto_free()
	var at: Vector3 = pos + (opts.get("offset", Vector3.ZERO) as Vector3)
	if parent.is_inside_tree():
		fx.global_position = at
	else:
		fx.position = at
	fx.start()
	return fx

func setup(fx_id: String, opts := {}) -> void:
	looping = bool(opts.get("loop", false))
	var rid := PixelFX.resolve(fx_id)
	if rid.is_empty():
		return
	var data:=metadata(rid)
	if data.is_empty():
		return
	frames.assign(data.frames)
	fps=data.fps
	if opts.has("fps"):
		fps = float(opts["fps"])
	if frames.is_empty():
		return
	var tex: Texture2D
	if rid.begins_with("optional/"):
		var img:=Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(texture_path(rid)))!=OK:
			frames.clear()
			return
		tex=ImageTexture.create_from_image(img)
	else:
		tex=load(texture_path(rid))
	_sprite = Sprite3D.new()
	_sprite.texture = tex
	var px := float(opts.get("pixel_size", 0.0))
	if px <= 0.0 and opts.has("height"):
		px = float(opts["height"]) / maxf(1.0, frames[0].size.y)
	if px <= 0.0:
		px = DEFAULT_PIXEL
	_sprite.pixel_size = px
	_sprite.centered = true
	_sprite.offset = Vector2(0, frames[0].size.y / 2.0)
	_sprite.region_enabled = true
	_sprite.region_rect = frames[0]
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if bool(opts.get("face_camera", true)) else BaseMaterial3D.BILLBOARD_DISABLED
	if bool(opts.get("flip", false)):
		_sprite.flip_h = true
	var tint: Color = opts.get("tint", Color.WHITE)
	tint.a *= float(opts.get("alpha", 1.0))
	_sprite.modulate = tint
	if bool(opts.get("additive", false)):
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.albedo_color = tint
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_sprite.material_override = mat
	add_child(_sprite)

func start() -> void:
	_index = 0
	_acc = 0.0
	if _sprite:
		_sprite.region_rect = frames[0]

func set_frame(i: int) -> void:
	if frames.is_empty():
		return
	_index = clampi(i, 0, frames.size() - 1)
	if _sprite:
		_sprite.region_rect = frames[_index]

func set_tint(c: Color) -> void:
	if _sprite:
		_sprite.modulate = c

## Free this effect when it finishes (one-shots only).
func auto_free() -> PixelFX:
	if not finished.is_connected(queue_free):
		finished.connect(queue_free)
	return self

func _process(delta: float) -> void:
	if frames.is_empty() or finished_once:
		return
	_acc += delta * fps
	while _acc >= 1.0:
		_acc -= 1.0
		_index += 1
		if _index >= frames.size():
			if looping:
				_index = 0
			else:
				set_frame(frames.size() - 1)
				finished_once = true
				emit_signal("finished")
				return
		if _sprite:
			_sprite.region_rect = frames[_index]
