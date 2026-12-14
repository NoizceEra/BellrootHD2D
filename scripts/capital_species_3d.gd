extends RefCounted
## Blender meshes remain source assets; gameplay uses their baked 8-way pixel atlases.
const CELL:=80
const COLS:=10
const CACHE_CAP:=512
const LITE_CACHE_CAP:=128
const Lite=preload("res://scripts/lite.gd")
# Each extra civilian retains its identity and route, but Lite shares four resident
# atlases rather than decoding 24 separate 800x640 textures during capital entry.
const LITE_CIVILIANS={"frog":"roam_var_frog_jade","owl":"roam_var_owl_snow","rat":"roam_var_rat_silver","turtle":"roam_var_turtle_jade"}
static func atlas_id(id:String,lite:bool)->String:
	if lite and id.begins_with("roam_var_"):
		var species:=id.trim_prefix("roam_var_").get_slice("_",0)
		return str(LITE_CIVILIANS.get(species,id))
	return id
static func release_cache()->void:
	# Live sprites own their textures. Cached animation frames are only an optimization.
	frames.clear()

static var frames:Dictionary={}
static func frame(id:String,direction:int,col:int)->AtlasTexture:
	var d:=posmod(direction,8)
	var c:=clampi(col,0,COLS-1)
	var source:=atlas_id(id,Lite.on())
	var key:="%s/%d/%d"%[source,d,c]
	if frames.has(key):return frames[key]
	var path:="res://art/capital_pixel/"+source+".png"
	if not ResourceLoader.exists(path,"Texture2D"):return null
	var t:=AtlasTexture.new()
	t.atlas=load(path)
	t.region=Rect2(c*CELL,d*CELL,CELL,CELL)
	while frames.size()>=(LITE_CACHE_CAP if Lite.on() else CACHE_CAP):frames.erase(frames.keys().front())
	frames[key]=t
	return t

static func attach(actor:Sprite3D,id:String)->Node3D:
	actor.set_meta("capital_model_id",id)
	var t:=frame(id,0,0)
	if t==null:return null
	actor.texture=t
	actor.modulate.a=1.0
	actor.pixel_size=.025
	actor.offset=Vector2(0,31)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	actor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	actor.shaded=true
	actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if Lite.on() else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	# Old attach returned a 3D scene. Keep signature for legacy ward array.
	return null

static func select_frame(actor:Sprite3D,direction:int,col:int)->bool:
	if not actor.has_meta("capital_model_id"):return false
	var t:=frame(str(actor.get_meta("capital_model_id")),direction,col)
	if t==null:return false
	actor.texture=t
	return true

static func pose(actor:Sprite3D,heading:float,seconds:float,moving:bool,reduced:bool=false,performing:bool=false)->void:
	var direction:=posmod(roundi(heading/(PI/4.0)),8)
	var col:=0 if reduced else (4+posmod(int(seconds*7.0),6) if moving else posmod(int(seconds*(3.0 if performing else 2.0)),4))
	select_frame(actor,direction,col)
