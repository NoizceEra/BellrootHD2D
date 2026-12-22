extends Node3D
const Sites=preload("res://scripts/hinterland_sites.gd")
var world:Node3D
var creatures:Array[Node3D]=[]
var homes:Array[Vector3]=[]
var sprites:Array[Sprite3D]=[]
var frames:Array[Array]=[]
var clock:=0.0
var accum:=0.0
var lite_mode:=false

static func build(parent:Node3D,region:String,lite:bool)->Node3D:
	var n=load("res://scripts/hinterland_chorling_habitats.gd").new()
	n.name="HinterlandChorlingHabitats_"+region
	n.world=parent
	n.lite_mode=lite
	parent.add_child(n)
	for id in Sites.SITES:
		var s:Dictionary=Sites.SITES[id]
		if s.region!=region:continue
		n.add_sighting(s.chorling,s.habitat)
	return n

func add_sighting(id:String,at:Vector3)->void:
	var path:="res://art/hinterland_chorlings/"+id+".png"
	var texture:=load(path) as Texture2D
	if texture==null or texture.get_height()%8!=0:return
	if lite_mode:
		var img:=texture.get_image()
		if img.is_compressed():img.decompress()
		img.resize(img.get_width()/2,img.get_height()/2,Image.INTERPOLATE_NEAREST)
		texture=ImageTexture.create_from_image(img)
	var cell:=int(texture.get_height()/8)
	var creature:=Node3D.new()
	creature.name="Wild_"+id
	creature.position=at
	add_child(creature)
	var sprite:=Sprite3D.new()
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.pixel_size=.022*96.0/cell
	sprite.offset=Vector2(0,cell*(.5-9.0/96.0))
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.visibility_range_end=40 if lite_mode else 55
	creature.add_child(sprite)
	var options:Array=[]
	for i in 4:
		var frame:=AtlasTexture.new()
		frame.atlas=texture
		frame.region=Rect2(i*cell,0,cell,cell)
		options.append(frame)
	sprite.texture=options[0]
	var label:=Label3D.new()
	label.text="Wild "+id.capitalize()
	label.position=Vector3(0,1.3,0)
	label.font_size=26
	label.pixel_size=.005
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.visibility_range_end=12
	label.modulate=Color("c9e6b7")
	creature.add_child(label)
	creatures.append(creature)
	homes.append(at)
	sprites.append(sprite)
	frames.append(options)

func tick(seconds:float,reduced:bool,viewer:Vector3=Vector3.ZERO,gate:bool=false)->void:
	for i in creatures.size():
		var actor:=creatures[i]
		if gate and not reduced and actor.global_position.distance_squared_to(viewer)>625.0:continue
		var phase:=seconds*.48+i*2.1
		actor.position=homes[i] if reduced else homes[i]+Vector3(.48*cos(phase),0,.28*sin(phase))
		sprites[i].position.y=0.0 if reduced else .035*absf(sin(phase*5))
		sprites[i].texture=frames[i][0 if reduced else int(seconds*4.0+i)%4]

func _process(delta:float)->void:
	if not is_instance_valid(world):return
	var game:Variant=world.get("game")
	if not is_instance_valid(game) or not is_instance_valid(game.player):return
	clock+=delta
	accum+=delta
	if accum<(.25 if lite_mode else .15):return
	accum=0
	var reduced:bool=is_instance_valid(game.hud) and bool(game.hud.get("access_motion"))
	tick(clock,reduced,game.player.global_position,true)
