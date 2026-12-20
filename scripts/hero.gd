extends "res://scripts/unit.gd"
## Shared by the player and allies: class look, 8-way facing, walk and attack frames.

var class_id := "bellstaff"
var facing := 0
var anim_time := 0.0
const ATTACK_TIME := 0.36
const Motion=preload("res://scripts/combat_motion.gd")
var pose_kind:="strike"
var pose_duration:=ATTACK_TIME
func begin_combat_pose(kind:String,duration:float)->void:
	pose_kind=kind
	pose_duration=duration
	attack_pose=duration

## Sheets from tools/render_heroes.py: 15 columns by 8 directions of 80x80.
const CELL := 80
const PIXEL := 0.025
const FEET := 9
const FRAME_CACHE_CAP:=512
static var _frames := {}
const Look := preload("res://scripts/look.gd")
const SpeciesLook := preload("res://scripts/species_look.gd")
const CapitalModels := preload("res://scripts/capital_species_3d.gd")

## Scene sprites still hold their own texture references. Drop cached sky
## atlases only after the sky region is detached, retaining other actors.
static func release_sky_cache()->void:
	for key in _frames.keys():
		if str(key).begins_with("sky:"):
			_frames.erase(key)

static func sheet_frame(id: String, dir: int, col: int) -> Texture2D:
	var rat:=CapitalModels.rat_model(id)
	if not rat.is_empty():return CapitalModels.frame(rat,dir,col)
	if id.begins_with("look:"):
		return Look.frame(id, dir, col)
	if id.begins_with("species:"):
		return SpeciesLook.frame(id, dir, col)
	var key := "%s/%d/%d" % [id, dir, col]
	if not _frames.has(key):
		var t := AtlasTexture.new()
		t.atlas = load("res://art/capital_pixel/%s.png" % id.trim_prefix("sky:")) if id.begins_with("sky:") else load("res://art/heroes/%s.png" % id)
		t.region = Rect2(col * CELL, dir * CELL, CELL, CELL)
		if _frames.size()>=FRAME_CACHE_CAP:
			_frames.erase(_frames.keys().front())
		_frames[key] = t
	return _frames[key]

## Tightly cropped front view for menus and unit frames.
static func portrait(id: String) -> AtlasTexture:
	id = Data.companion_def(id).get("sheet", id)
	var key := id + "/portrait/" + str(Look.asset_generation if id.begins_with("look:") else 0)
	if not _frames.has(key):
		var t := AtlasTexture.new()
		var rat:=CapitalModels.rat_model(id)
		if not rat.is_empty():
			t.atlas=CapitalModels.frame(rat,0,0)
		else:
			t.atlas = Look.frame(id, 0, 0) if id.begins_with("look:") else (sheet_frame(id, 0, 0) if id.begins_with("sky:") else (SpeciesLook.frame(id, 0, 0) if id.begins_with("species:") else load("res://art/heroes/%s.png" % id)))
		t.region = Rect2(8, 2, 64, 72)
		if _frames.size()>=FRAME_CACHE_CAP:
			_frames.erase(_frames.keys().front())
		_frames[key] = t
	return _frames[key]

func apply_class(id: String) -> void:
	class_id = id
	var c: Dictionary = Data.companion_def(id)
	element = c.get("element", id)
	title = c.name
	sprite.texture = frame_tex(0, 0)

func build_hero() -> void:
	build_body(frame_tex(0, 0), 1.0, PIXEL)
	sprite.offset = Vector2(0, CELL / 2.0 - FEET)
	plate.position.y = 1.95

func frame_tex(dir: int, col: int) -> Texture2D:
	return sheet_frame(Data.companion_def(class_id).get("sheet", class_id), dir, col)

func face(v: Vector3) -> void:
	if Vector2(v.x, v.z).length() > 0.05:
		facing = Pixel.dir_from(Vector2(v.x, v.z))

func facing_vector() -> Vector3:
	return Vector3(0, 0, 1).rotated(Vector3.UP, facing * PI / 4.0)

## Columns: idle 0-3, walk 4-9, attack 10-13, hurt 14.
func animate(delta: float, moving: bool, rate := 8.0) -> void:
	if pose_held():
		return
	anim_time += delta * (rate * 1.3 if moving else 3.0)
	var col := 4 + int(anim_time) % 6 if moving else int(anim_time) % 4
	if attack_pose > 0.0:
		col = Motion.pose_column(pose_kind,attack_pose,pose_duration,is_instance_valid(game) and game.options.get("reduced_motion",false))
	elif flash > 0.0:
		col = 14
	sprite.texture = frame_tex(facing, col)
