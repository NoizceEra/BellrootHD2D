extends SceneTree
## Standalone native QA preview. Reads only an explicitly specified synthetic save.
const Journey=preload("res://scripts/underroot/journey.gd")
const Landing=preload("res://scripts/underroot/landing.gd")
const Store=preload("res://scripts/save_store.gd")
var session:Node3D
var title:Label
var info:Label
var route:Button
var talk:Button
var shift_button:Button
var touch:={}
var last_area:=""
var capture:=""
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if OS.has_feature("web") or not "--qa-underroot-journey" in args:
		push_error("Explicit native preview flag required")
		quit(2)
		return
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		quit(2)
		return
	var save:=Store.read(scratch.path_join("underroot-wave03.json"))
	if save.is_empty():
		push_error("Valid isolated charter fixture required")
		quit(2)
		return
	session=Journey.new()
	root.add_child(session)
	var lite:bool="--lite" in args
	if not session.start(save.flags,lite):
		quit(2)
		return
	var camera_root:=Node3D.new()
	root.add_child(camera_root)
	var cam:=Landing.decorate_view(camera_root,lite)
	cam.size=35.0
	cam.h_offset=-6.2
	var ui:=CanvasLayer.new()
	root.add_child(ui)
	var panel:=PanelContainer.new()
	panel.position=Vector2(16,16)
	panel.custom_minimum_size=Vector2(330,0)
	ui.add_child(panel)
	var col:=VBoxContainer.new()
	panel.add_child(col)
	title=Label.new()
	title.add_theme_font_size_override("font_size",24)
	col.add_child(title)
	info=Label.new()
	info.custom_minimum_size.x=305
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	col.add_child(info)
	route=Button.new()
	route.custom_minimum_size.y=44
	col.add_child(route)
	route.pressed.connect(func():
		var target:String=session.available_route()
		if session.travel(session.area,target,session.revision):refresh())
	talk=Button.new()
	talk.text="Speak to resident"
	talk.custom_minimum_size.y=44
	col.add_child(talk)
	talk.pressed.connect(func():
		var speech:String=session.inspect_marker() if session.area=="lumenwater" else session.talk()
		if not speech.is_empty():info.text=speech+" | Field notes: "+str(session.field_notes.size())+"/3")
	shift_button=Button.new()
	shift_button.text="Preview alternate resident shift"
	shift_button.custom_minimum_size.y=44
	col.add_child(shift_button)
	shift_button.pressed.connect(func():session.change_shift();refresh())
	var mute:=Button.new()
	mute.text="Mute ambience"
	mute.custom_minimum_size.y=44
	col.add_child(mute)
	mute.pressed.connect(func():
		session.set_muted(not session.muted)
		mute.text="Unmute ambience" if session.muted else "Mute ambience")
	var row:=HBoxContainer.new()
	col.add_child(row)
	for item in [["Left",Vector2.LEFT],["Right",Vector2.RIGHT],["Up",Vector2.UP],["Down",Vector2.DOWN]]:
		var b:=Button.new()
		b.text=item[0]
		b.custom_minimum_size=Vector2(66,44)
		row.add_child(b)
		var dir:Vector2=item[1]
		touch[dir]=false
		b.button_down.connect(func():touch[dir]=true)
		b.button_up.connect(func():touch[dir]=false)
	for arg in args:
		if arg.begins_with("--capture="):capture=arg.trim_prefix("--capture=")
	if "--refuge-capture" in args or "--trail-capture" in args:
		session.actor.position=Journey.EAST
		session.travel("landing","refuge",session.revision)
	if "--trail-capture" in args:
		session.actor.position=Journey.EAST
		session.travel("refuge","lumenwater",session.revision)
	refresh()
	physics_frame.connect(step)
	if not capture.is_empty():
		if session.sound.stream==null or not session.sound.playing:
			push_error("Preview playback unavailable")
			quit(1)
			return
		session.set_muted(true)
		if not session.sound.stream_paused or session.sound.volume_db> -80.0:
			quit(1)
			return
		session.set_muted(false)
		print("UNDERROOT_AUDIO_PLAYBACK_MUTE_PASS")
		for i in 5:await process_frame
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		var err:=img.save_png(capture)
		print("UNDERROOT_JOURNEY_CAPTURE ",img.get_size()," ",err)
		session.close_preview()
		await create_timer(.15).timeout
		quit(0 if err==OK else 1)
func refresh()->void:
	title.text=Journey.TITLES[session.area]
	info.text="Native preview · WASD or directional buttons. Walk to a gate. Journal: "+", ".join(session.journal)
	last_area=session.area
func step()->void:
	if not is_instance_valid(session):return
	var d:=Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):d.x-=1
	if Input.is_physical_key_pressed(KEY_D):d.x+=1
	if Input.is_physical_key_pressed(KEY_W):d.y-=1
	if Input.is_physical_key_pressed(KEY_S):d.y+=1
	for dir in touch:
		if touch[dir]:d+=dir
	session.walk(d,1.0/Engine.physics_ticks_per_second)
	var target:String=session.available_route()
	route.disabled=target.is_empty()
	route.text="Travel to "+str(Journey.TITLES.get(target,"gate")) if not target.is_empty() else "Approach a survey gate"
	talk.text="Inspect waymarker" if session.area=="lumenwater" else "Speak to resident"
	talk.disabled=false if session.area=="lumenwater" else session.talk().is_empty()
	shift_button.disabled=session.area!="refuge"
	if last_area!=session.area:refresh()
