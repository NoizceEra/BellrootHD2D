extends Sprite3D
## Idle animation with local room residency; no AI, physics or companion state.
var frames:Array[AtlasTexture]=[]
var world:Node3D
var clock:=0.0
var interval:=0.0
func configure(sheet:Texture2D,host:Node3D)->void:
	world=host
	var cell:=int(sheet.get_height()/8)
	for i in 4:
		var f:=AtlasTexture.new()
		f.atlas=sheet
		f.region=Rect2(i*cell,0,cell,cell)
		frames.append(f)
	texture=frames[0]
	pixel_size=.025*80.0/cell
	offset=Vector2(0,cell*(.5-9.0/80.0))
	billboard=BaseMaterial3D.BILLBOARD_ENABLED
	texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func tick(seconds:float,reduced:bool)->void:
	if frames.is_empty():return
	texture=frames[0 if reduced else int(seconds*3.0)%4]
func _process(delta:float)->void:
	if not is_instance_valid(world):return
	var game:Variant=world.get("game")
	if not is_instance_valid(game) or not is_instance_valid(game.player):return
	if global_position.distance_squared_to(game.player.global_position)>225.0:return
	clock+=delta
	interval+=delta
	if interval<.20:return
	interval=0.0
	var hud:Variant=game.get("hud")
	tick(clock,is_instance_valid(hud) and bool(hud.get("access_motion")))
