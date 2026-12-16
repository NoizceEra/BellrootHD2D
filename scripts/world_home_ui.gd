extends CanvasLayer
## Read-only physical cottage scene; never modifies solo world state.
signal requested(packet:Dictionary)
const Actor:=preload("res://scripts/online_visual.gd")
const ITEMS:=["lantern","planter","relic","rug","archive","chime"]
const COLORS:=["f0c36c","8fb87c","85bfdb","bb7577","b89468","dfd3a7"]
var room:Node3D
var decor:Node3D
var heading:Label
var detail:Label
var figures:Dictionary={}
var room_id:=""
var revision:=-1
var sequence:=0
var held:=Vector2.ZERO
var elapsed:=0.0
var leaving:=false

func _ready()->void:
	layer=40
	var backdrop:=ColorRect.new()
	backdrop.color=Color("111b19")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(backdrop)
	var panel:=PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=8
	panel.offset_top=8
	panel.offset_right=-8
	panel.offset_bottom=-8
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("22342c")
	style.border_color=Color("d8b475")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",6)
	panel.add_child(column)
	heading=Label.new()
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font",preload("res://art/fonts/Briarhand-Bold.ttf"))
	heading.add_theme_font_size_override("font_size",24)
	heading.add_theme_color_override("font_color",Color("f4d59d"))
	column.add_child(heading)
	detail=Label.new()
	detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(detail)
	var container:=SubViewportContainer.new()
	container.stretch=true
	container.size_flags_vertical=Control.SIZE_EXPAND_FILL
	container.mouse_filter=Control.MOUSE_FILTER_IGNORE
	container.custom_minimum_size.y=120
	column.add_child(container)
	var view:=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(640,420)
	view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	container.add_child(view)
	room=Node3D.new()
	view.add_child(room)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("27352d")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("e7d9bf")
	env.environment.ambient_light_energy=.8
	room.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-25,0)
	sun.light_color=Color("ffe0a4")
	sun.light_energy=1.25
	room.add_child(sun)
	var camera:=Camera3D.new()
	room.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=15.5
	camera.position=Vector3(9,16,18)
	camera.look_at(Vector3(0,.5,0))
	camera.current=true
	view.size_changed.connect(func():camera.size=maxf(15.5,15.5*float(view.size.y)/maxf(1.0,float(view.size.x))))
	var movement:=HBoxContainer.new()
	column.add_child(movement)
	for spec in [["West",Vector2(-1,0)],["North",Vector2(0,-1)],["South",Vector2(0,1)],["East",Vector2(1,0)]]:
		var b:=Button.new()
		b.text=spec[0]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y=38
		var direction:Vector2=spec[1]
		b.button_down.connect(func():held=direction)
		b.button_up.connect(func():
			if held==direction:held=Vector2.ZERO)
		movement.add_child(b)
	var exit_button:=Button.new()
	exit_button.text="Return outdoors"
	exit_button.custom_minimum_size.y=38
	exit_button.pressed.connect(leave)
	column.add_child(exit_button)

func _box(parent:Node3D,at:Vector3,size:Vector3,color:Color)->MeshInstance3D:
	var mesh:=BoxMesh.new()
	mesh.size=size
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.86
	node.material_override=mat
	node.position=at
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func _build(kind:String)->void:
	for x in range(12):
		_box(room,Vector3(x-5.5,-.15,0),Vector3(.98,.28,9),Color("8a674b") if x%2 else Color("9b7653"))
	_box(room,Vector3(0,1.3,-4.65),Vector3(12.4,2.6,.3),Color("c8b597"))
	for side in [-1.0,1.0]:
		_box(room,Vector3(side*6.15,.7,0),Vector3(.3,1.4,9),Color("80624b"))
	for x in [-3.5,0.0,3.5]:
		_box(room,Vector3(x,1.65,-4.47),Vector3(.95,.85,.12),Color("92c9b4"))
	# Furniture matches the two server room geometries.
	if kind=="guild":
		for x in [-3.0,3.0]:
			_table(Vector3(x,0,-1.8))
		_box(room,Vector3(0,.3,-3.8),Vector3(2.0,.6,.65),Color("82603d"))
	else:
		_box(room,Vector3(-4.6,.25,-3),Vector3(1.1,.5,2),Color("66452f"))
		_box(room,Vector3(-4.6,.57,-2.92),Vector3(1.0,.14,1.5),Color("557d83"))
		_box(room,Vector3(-4.6,.66,-3.7),Vector3(.8,.16,.35),Color("e2d5b2"))
		_table(Vector3(2.8,0,-1.2))
	_box(room,Vector3(0,.025,3.8),Vector3(1.6,.05,.85),Color("97bf91"))
	decor=Node3D.new()
	room.add_child(decor)

func _table(at:Vector3)->void:
	_box(room,at+Vector3(0,.7,0),Vector3(1.6,.12,1),Color("715136"))
	for x in [-.65,.65]:
		_box(room,at+Vector3(x,.35,0),Vector3(.12,.7,.8),Color("715136"))

func _decorate(layout:Dictionary)->void:
	for node in decor.get_children():
		decor.remove_child(node)
		node.queue_free()
	for i in range(ITEMS.size()):
		var id:String=ITEMS[i]
		if not layout.has(id):continue
		var slot:=int(layout[id])
		if slot not in [0,1]:continue
		var side:float=-1.0 if slot==0 else 1.0
		var at:=Vector3(side*(.7+float(i%3)*1.55),.02,-3.7 if i<3 else 2.55)
		var color:=Color(COLORS[i])
		match id:
			"lantern":
				_box(decor,at+Vector3(0,.4,0),Vector3(.38,.76,.38),color)
				_box(decor,at+Vector3(0,.82,0),Vector3(.48,.12,.48),Color("704d36"))
			"planter":
				_box(decor,at+Vector3(0,.22,0),Vector3(.65,.42,.65),Color("926745"))
				_box(decor,at+Vector3(0,.65,0),Vector3(.48,.5,.48),color)
			"relic":
				_box(decor,at+Vector3(0,.18,0),Vector3(.55,.33,.55),Color("5c6766"))
				_box(decor,at+Vector3(0,.57,0),Vector3(.36,.6,.36),color).rotation_degrees.y=45
			"rug":
				_box(decor,at,Vector3(1.1,.045,1.2),color)
			"archive":
				_box(decor,at+Vector3(0,.32,0),Vector3(.7,.6,.45),Color("6a4c38"))
				for n in range(3):
					_box(decor,at+Vector3(-.21+float(n)*.2,.69,0),Vector3(.15,.22,.32),color.lightened(float(n)*.12))
			"chime":
				_box(decor,at+Vector3(0,.4,0),Vector3(.12,.8,.12),Color("73553f"))
				_box(decor,at+Vector3(0,.85,0),Vector3(.54,.45,.54),color)

func apply_state(data:Dictionary,local_name:String,calling:String)->void:
	if room_id!="" and str(data.get("room_id",""))!=room_id:return
	var kind:=str(data.get("kind","home"))
	if room_id=="":_build(kind)
	room_id=str(data.get("room_id",""))
	heading.text=str(data.get("handle","Bellkeeper"))+(" / Guild Hall" if kind=="guild" else "'s cottage")
	var occupants:Array=data.get("occupants",[])
	detail.text="%s | %d / 8 adventurers" % ["Guest visit" if data.get("read_only",true) else "Your home",occupants.size()+1]
	if kind=="guild":
		var guild:Dictionary=data.get("guild",{})
		var festival:Dictionary=guild.get("festival",{})
		detail.text="%s | %d renown | %d / 8" % [str(guild.get("role","member")).capitalize(),int(guild.get("renown",0)),occupants.size()+1]
		detail.text+="\n%s: %d/%d%s" % [str(festival.get("name","Festival")),int(festival.get("progress",0)),int(festival.get("goal",0))," Complete" if festival.get("complete",false) else ""]
	var next_revision:=int(data.get("revision",-1))
	if next_revision!=revision:
		revision=next_revision
		_decorate(data.get("layout",{}))
	var self_data:Dictionary=data.get("self",{}).duplicate()
	self_data["name"]=local_name
	self_data["class_id"]=calling
	var visible_ids:Dictionary={}
	for entry in [self_data]+occupants:
		var id:=str(entry.get("id",""))
		if id.is_empty():continue
		visible_ids[id]=true
		if not figures.has(id):
			var figure:=Actor.new()
			figure.presence_only=true
			figure.configure(str(entry.get("name","Guest")),str(entry.get("class_id","hammer")))
			room.add_child(figure)
			figures[id]=figure
		figures[id].apply_snapshot(entry)
		if id==str(self_data.get("id","")):
			figures[id].plate.modulate=Color("f2d281")
	for id in figures.keys():
		if not visible_ids.has(id):
			figures[id].queue_free()
			figures.erase(id)

func leave()->void:
	if not leaving:
		leaving=true
		held=Vector2.ZERO
		requested.emit({"type":"home_leave"})

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:held=Vector2.ZERO

func _input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		leave()

func _process(delta:float)->void:
	if leaving or room_id.is_empty():return
	elapsed+=delta
	if elapsed<.125:return
	elapsed=0.0
	var direction:=held
	if direction==Vector2.ZERO:
		direction=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
		if direction==Vector2.ZERO:direction=preload("res://scripts/gamepad.gd").move()
	direction=direction.limit_length(1.0)
	sequence+=1
	requested.emit({"type":"home_input","seq":sequence,"dx":direction.x,"dz":direction.y})
