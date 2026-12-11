extends Node3D
## Render-only markers and ecology; interaction authority remains on server.
signal requested(packet: Dictionary)
const Actor := preload("res://scripts/online_visual.gd")
var actors := {}
var sites := {}
var data := {}
var resources := {}
var overlay: CanvasLayer
var panel: PanelContainer
var field_toggle: Button
var refresh_elapsed:=0.0
var heading: Label
var event_label: Label
var focus_label: Label
var gather: Button
var attune: Button
var strike: Button
var skill: Button
var support: Button
var tactic: Button
var guide_label: Label
var lore_button: Button
var tip_button: Button
var guide_dialog: AcceptDialog
var bestiary_button: Button
var calendar_button: Button
var festival_button: Button
var board_caravan: Button
var skill_slot:=0
var support_action:=""
var route: Button
var route_marker: Node3D
var caravan_model: Node3D
var user_hidden := false
var suppressed := false
var self_pos := Vector2.ZERO
var target_id := ""
var site_id := ""
var received := 0
var age := 0.0
var pulse_markers := {}

func _ready() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 19
	add_child(overlay)
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -260
	panel.offset_right = -12
	panel.offset_top = 94
	var style := StyleBoxFlat.new()
	style.bg_color = Color("192b28ed")
	style.border_color = Color("ad9d6a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel",style)
	overlay.add_child(panel)
	field_toggle=Button.new()
	field_toggle.text="Field Notes"
	field_toggle.custom_minimum_size=Vector2(124,38)
	field_toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	field_toggle.offset_left=-146
	field_toggle.offset_right=-12
	field_toggle.offset_top=90
	field_toggle.offset_bottom=128
	field_toggle.pressed.connect(toggle_panel)
	overlay.add_child(field_toggle)
	field_toggle.hide()
	panel.offset_top=134
	get_viewport().size_changed.connect(_resize_panel)
	var body := VBoxContainer.new()
	panel.add_child(body)
	heading=Label.new()
	heading.add_theme_color_override("font_color",Color("efd18c"))
	body.add_child(heading)
	event_label=Label.new()
	event_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(event_label)
	focus_label=Label.new()
	focus_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(focus_label)
	var row := HBoxContainer.new()
	body.add_child(row)
	gather=_button(row,"Gather",func(): requested.emit({"type":"living_gather","site_id":site_id}))
	attune=_button(row,"Attune",func(): requested.emit({"type":"living_attune","site_id":site_id}))
	strike=_button(row,"Strike",func(): requested.emit({"type":"living_strike","target_id":target_id}))
	var arts:=HBoxContainer.new()
	body.add_child(arts)
	skill=_button(arts,"Art",func(): requested.emit({"type":"living_skill","target_id":target_id,"slot":skill_slot}))
	support=_button(arts,"Support",func(): requested.emit({"type":"living_support","target_id":target_id,"action":support_action}))
	tactic=_button(body,"Tactical art",func(): requested.emit({"type":"living_support","target_id":target_id,"action":"tactic"}))
	tactic.hide()
	route=_button(body,"Waystone route",func(): requested.emit({"type":"living_travel","region":str(data.get("route",{}).get("target",""))}))
	guide_label=Label.new()
	guide_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(guide_label)
	var guide_row:=HBoxContainer.new()
	body.add_child(guide_row)
	lore_button=_button(guide_row,"Local lore",func(): requested.emit({"type":"living_guide","topic":"lore"}))
	tip_button=_button(guide_row,"Trail tips",func(): requested.emit({"type":"living_guide","topic":"tip"}))
	bestiary_button=_button(body,"Regional bestiary",_show_bestiary)
	bestiary_button.hide()
	calendar_button=_button(body,"Caravans & festivals",_show_calendar)
	calendar_button.hide()
	festival_button=_button(body,"Civic trail",_festival_participate)
	festival_button.hide()
	board_caravan=_button(body,"Board Lantern Caravan",_caravan_board)
	board_caravan.hide()
	guide_dialog=AcceptDialog.new()
	overlay.add_child(guide_dialog)
	guide_label.hide()
	lore_button.hide()
	tip_button.hide()
	panel.hide()
	var size:=get_viewport().get_visible_rect().size
	user_hidden=size.x<size.y
	_resize_panel()

func _resize_panel() -> void:
	var size:=get_viewport().get_visible_rect().size
	panel.offset_left=-minf(300.0,maxf(220.0,size.x-24.0))
	panel.offset_right=-12.0

func _sync_visibility() -> void:
	panel.visible=not user_hidden and not suppressed and not data.is_empty()
	field_toggle.visible=not suppressed and not data.is_empty()
	field_toggle.text="Field Notes +" if user_hidden else "Field Notes -"

func _button(host: Node,label: String,action: Callable) -> Button:
	var b := Button.new()
	b.text=label
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_size_override("font_size",14)
	b.custom_minimum_size.y=36
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	host.add_child(b)
	return b

func _material(tint: Color,glow := false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=0.75
	mat.emission_enabled=glow
	mat.emission=tint*0.65
	return mat

func _shape(host: Node3D,mesh: Mesh,at: Vector3,tint: Color,glow := false) -> MeshInstance3D:
	var obj:=MeshInstance3D.new()
	obj.mesh=mesh
	obj.material_override=_material(tint,glow)
	obj.position=at
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(obj)
	return obj

func _make_site(info: Dictionary) -> Node3D:
	var marker:=Node3D.new()
	add_child(marker)
	marker.position=Vector3(float(info.x),0,float(info.z))
	var stone:=CylinderMesh.new()
	stone.top_radius=.48
	stone.bottom_radius=.6
	stone.height=.22
	stone.radial_segments=8
	_shape(marker,stone,Vector3(0,.12,0),Color("686957"))
	var crystal:=PrismMesh.new()
	crystal.size=Vector3(.42,.72,.42)
	var tint:=Color("9ee0bc") if str(info.item)=="root_fibre" else (Color("8fd9ee") if str(info.item)=="driftglass" else Color("e9bd75"))
	_shape(marker,crystal,Vector3(0,.62,0),tint,true)
	for i in range(3):
		var sprout:=PrismMesh.new()
		sprout.size=Vector3(.16,.32,.18)
		var angle:=float(i)*TAU/3.0
		_shape(marker,sprout,Vector3(cos(angle)*.31,.3,sin(angle)*.31),tint.darkened(.22),false)
	var ring:=TorusMesh.new()
	ring.inner_radius=.64
	ring.outer_radius=.71
	var halo:=_shape(marker,ring,Vector3(0,.16,0),tint,true)
	halo.name="Halo"
	var label:=Label3D.new()
	label.name="Nameplate"
	label.text=str(info.name)
	label.font=preload("res://art/fonts/Briarhand-Bold.ttf")
	label.font_size=26
	label.pixel_size=.005
	label.outline_size=8
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y=1.35
	marker.add_child(label)
	return marker

func _make_caravan()->Node3D:
	var cart:=Node3D.new()
	cart.name="SharedLanternCaravanPreview"
	add_child(cart)
	var wood:=Color("987b55")
	var bed:=BoxMesh.new()
	bed.size=Vector3(1.2,.26,.72)
	_shape(cart,bed,Vector3(0,.55,0),wood)
	var canopy:=BoxMesh.new()
	canopy.size=Vector3(1.45,.13,1.05)
	_shape(cart,canopy,Vector3(0,1.43,0),Color("b69d76"))
	for x in [-.45,.45]:
		for z in [-.46,.46]:
			var wheel:=CylinderMesh.new()
			wheel.top_radius=.26
			wheel.bottom_radius=.26
			wheel.height=.1
			var mesh:=_shape(cart,wheel,Vector3(x,.31,z),Color("5c4938"))
			mesh.rotation_degrees.x=90.0
	for x in [-.52,.52]:
		var post:=BoxMesh.new()
		post.size=Vector3(.075,.9,.075)
		_shape(cart,post,Vector3(x,1.0,0),wood)
	var lantern:=SphereMesh.new()
	lantern.radius=.18
	lantern.height=.36
	_shape(cart,lantern,Vector3(0,1.15,0),Color("ffdb9d"),true)
	var label:=Label3D.new()
	label.text="LANTERN CARAVAN / SCENIC"
	label.font_size=25
	label.pixel_size=.005
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y=1.95
	cart.add_child(label)
	return cart

func _update_caravan()->void:
	var guide:Variant=data.get("field_guide",{})
	var calendar:Variant=guide.get("calendar",{}) if guide is Dictionary else {}
	var caravan:Variant=calendar.get("caravan",{}) if calendar is Dictionary else {}
	var visual:Variant=caravan.get("visual",null) if caravan is Dictionary else null
	if not visual is Dictionary or not visual.get("scenic_only",false):
		if caravan_model!=null:caravan_model.hide()
		return
	if caravan_model==null:caravan_model=_make_caravan()
	caravan_model.show()
	var start:Dictionary=visual.get("start",{})
	var finish:Dictionary=visual.get("end",{})
	var now:int=int(calendar.get("server_ms",0))+maxi(0,Time.get_ticks_msec()-received)
	var a:int=int(visual.get("start_ms",0))
	var b:int=int(visual.get("end_ms",0))
	var fraction:float=0.0 if str(visual.get("phase",""))=="boarding" or b<=a else clampf(float(now-a)/float(b-a),0.0,1.0)
	var x:float=lerpf(float(start.get("x",0)),float(finish.get("x",0)),fraction)
	var z:float=lerpf(float(start.get("z",0)),float(finish.get("z",0)),fraction)
	caravan_model.position=Vector3(x,0,z)
	caravan_model.rotation.y=atan2(float(finish.get("x",0))-float(start.get("x",0)),float(finish.get("z",0))-float(start.get("z",0)))
	caravan_model.position.y=.06+sin(age*1.8)*.025

func _make_route(info: Dictionary) -> Node3D:
	var marker:=Node3D.new()
	add_child(marker)
	marker.position=Vector3(float(info.x),0,float(info.z))
	var base:=BoxMesh.new()
	base.size=Vector3(1.1,.16,.7)
	_shape(marker,base,Vector3(0,.08,0),Color("6a6558"))
	var post:=BoxMesh.new()
	post.size=Vector3(.22,1.2,.22)
	_shape(marker,post,Vector3(-.46,.65,0),Color("8f8068"))
	_shape(marker,post,Vector3(.46,.65,0),Color("8f8068"))
	var lintel:=BoxMesh.new()
	lintel.size=Vector3(1.2,.24,.34)
	_shape(marker,lintel,Vector3(0,1.26,0),Color("c4aa76"))
	var arch:=TorusMesh.new()
	arch.inner_radius=.42
	arch.outer_radius=.49
	var ring:=_shape(marker,arch,Vector3(0,.67,0),Color("b6e2c5"),true)
	ring.rotation_degrees.x=90
	var label:=Label3D.new()
	label.text="WAYSTONE / "+str(info.target).to_upper()
	label.font=preload("res://art/fonts/Briarhand-Bold.ttf")
	label.font_size=26
	label.pixel_size=.005
	label.outline_size=8
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y=1.65
	marker.add_child(label)
	return marker

func apply_world(info: Dictionary) -> void:
	data=info.duplicate(true)
	received=Time.get_ticks_msec()
	_sync_visibility()
	if data.get("route") is Dictionary and route_marker==null:
		var r: Dictionary=data.route
		route_marker=_make_route(r)
	for site in data.get("sites",[]):
		var id:=str(site.id)
		if not sites.has(id):
			sites[id]=_make_site(site)
		var marker: Node3D=sites[id]
		marker.get_node("Nameplate").text=str(site.name)+(" / Resting" if site.get("claimed",false) else "")
		marker.get_node("Halo").visible=not site.get("claimed",false)
	_refresh()

func apply_enemy(info: Dictionary) -> void:
	var id:=str(info.get("enemy_id",info.get("id","")))
	if id.is_empty():
		return
	if not actors.has(id):
		var a:=Actor.new()
		var art:=str(info.get("art","imp"))
		var variant: String={"fen_wick":"fen_rainwick","fen_burl":"fen_echoburl","fen_elder":"fen_lanternsnail"}.get(id,"")
		a.configure(str(info.get("name","Creature")),art,true,variant)
		add_child(a)
		actors[id]=a
	actors[id].set_meta("pattern",str(info.get("pattern","guardian")))
	actors[id].apply_snapshot(info)
	actors[id].visible=int(info.get("hp",0))>0
	if info.get("pulse") is Dictionary:
		if not pulse_markers.has(id):
			var ring:=TorusMesh.new()
			ring.inner_radius=.94
			ring.outer_radius=1.0
			pulse_markers[id]=_shape(self,ring,Vector3.ZERO,Color("ed9864"),true)
		var warning: MeshInstance3D=pulse_markers[id]
		warning.position=Vector3(float(info.x),.12,float(info.z))
		var radius:=float(info.pulse.get("radius",2.8))
		warning.scale=Vector3(radius,1,radius)
		warning.show()
	elif pulse_markers.has(id):
		pulse_markers[id].hide()

func apply_resources(info: Dictionary) -> void:
	var copy:=info.duplicate(true)
	copy["received"]=Time.get_ticks_msec()
	resources[str(info.get("enemy_id",""))]=copy

func _show_bestiary() -> void:
	var guide: Dictionary=data.get("field_guide",{})
	var lines: Array[String]=[]
	for creature in guide.get("creatures",[]):
		lines.append("%s | %d HP | %s\nLoot: %s" % [str(creature.name),int(creature.hp),str(creature.pattern).capitalize(),str(creature.material).replace("_"," ").capitalize()])
	show_guide("Regional bestiary","\n\n".join(lines))

func _show_calendar()->void:
	var guide:Dictionary=data.get("field_guide",{})
	var calendar:Variant=guide.get("calendar",null)
	if not calendar is Dictionary:return
	var festival:Dictionary=calendar.get("festival",{})
	var elapsed:=maxi(0,Time.get_ticks_msec()-received)
	var now:=int(calendar.get("server_ms",0))+elapsed
	var seconds:=maxi(0,int((int(festival.get("end_ms",0))-now)/1000.0))
	var lines:Array[String]=[str(festival.get("name","Seasonal festival")),str(festival.get("focus",""))+" | "+str(festival.get("faction","")).replace("_"," ").capitalize(),"Ends in %d days, %d hours" % [int(seconds/86400.0),int(seconds/3600.0)%24],"Next: "+str(festival.get("next_name","")),"Calendar preview; no exclusive rewards."]
	var caravan:Variant=calendar.get("caravan",null)
	if caravan is Dictionary:
		lines.append("")
		lines.append("Lantern Caravan — "+str(caravan.get("from","")).capitalize()+" to "+str(caravan.get("to","")).capitalize())
		var boarding:bool=caravan.get("boarding",false)==true and now<int(caravan.get("departure_ms",0))
		var until:=int(caravan.get("departure_ms",0)) if boarding else int(caravan.get("arrival_ms",0))
		var left:=maxi(0,int((until-now)/1000.0))
		lines.append(("Boarding window: " if boarding else "Next arrival: ")+"%d:%02d" % [int(left/60.0),left%60])
		lines.append("Board near the steward only during an advertised boarding window." if caravan.get("boarding_enabled",false) else "Scenic preview only; existing waystone travel remains available.")
	var activity:Variant=calendar.get("activity",null)
	if activity is Dictionary:
		lines.append("")
		lines.append("Civic trail: %d/3 • %d participants" % [int(activity.get("stage",0)),int(activity.get("participants",0))])
		lines.append("Server-checked, no rewards; progress lasts for the current server instance only.")
	show_guide("Living World calendar","\n".join(lines))

func _caravan_board()->void:
	var guide:Variant=data.get("field_guide",{})
	var calendar:Variant=guide.get("calendar",{}) if guide is Dictionary else {}
	var caravan:Variant=calendar.get("caravan",null) if calendar is Dictionary else null
	if not caravan is Dictionary or not caravan.get("boarding_enabled",false) or not caravan.get("boarding",false):return
	var anchor:Variant=caravan.get("anchor",{})
	if not anchor is Dictionary or self_pos.distance_to(Vector2(float(anchor.get("x",0)),float(anchor.get("z",0))))>3.0:return
	requested.emit({"type":"living_caravan_board"})

func _festival_participate()->void:
	var calendar:Variant=data.get("field_guide",{}).get("calendar",{})
	if not calendar is Dictionary:return
	var activity:Variant=calendar.get("activity",null)
	if not activity is Dictionary or not activity.get("eligible",false) or activity.get("completed",false):return
	var step:int=int(activity.get("stage",0))
	var stops:Variant=activity.get("stops",[])
	if not stops is Array or step<0 or step>=stops.size():return
	var pos:Variant=stops[step]
	if not pos is Dictionary or self_pos.distance_to(Vector2(float(pos.get("x",0)),float(pos.get("z",0))))>2.75:return
	requested.emit({"type":"living_festival","festival_id":str(activity.get("festival_id","")),"step":step})

func show_guide(speaker: String, message: String) -> void:
	guide_dialog.title=speaker
	guide_dialog.dialog_text=message
	guide_dialog.popup_centered(Vector2i(320,160))

func set_player(p: Vector3) -> void:
	self_pos=Vector2(p.x,p.z)

func toggle_panel() -> void:
	user_hidden=not user_hidden
	_sync_visibility()

func suppress(value: bool) -> void:
	if suppressed==value:
		return
	suppressed=value
	_sync_visibility()
	visible=not suppressed

func _process(delta: float) -> void:
	age+=delta
	_update_caravan()
	for marker in sites.values():
		marker.get_node("Halo").scale=Vector3.ONE*(1.0+.065*sin(age*2.5))
	refresh_elapsed+=delta
	if refresh_elapsed>=0.1:
		refresh_elapsed=0.0
		if not data.is_empty():
			_refresh()

func _refresh() -> void:
	if data.is_empty():
		return
	var remaining:=int(maxi(0,int(data.get("remaining_ms",0))-(Time.get_ticks_msec()-received))/1000.0)
	var civic:bool=str(data.get("region",""))=="lebellia"
	heading.text=str(data.get("name","Region")).to_upper()+" / FIELD NOTES"
	event_label.text="%s\n%s  %d/%d  •  %d:%02d" % [str(data.get("event","")),str(data.get("phase","")).capitalize(),int(data.get("contributions",0)),int(data.get("goal",2)),int(remaining/60.0),remaining%60]
	var guide: Dictionary=data.get("field_guide",{})
	guide_label.visible=not guide.is_empty()
	lore_button.visible=guide_label.visible and not civic
	tip_button.visible=guide_label.visible and not civic
	bestiary_button.visible=guide_label.visible and not civic
	calendar_button.visible=guide_label.visible and guide.get("calendar") is Dictionary
	var calendar:Variant=guide.get("calendar",{})
	var activity:Variant=calendar.get("activity",null) if calendar is Dictionary else null
	festival_button.visible=activity is Dictionary
	var caravan:Variant=calendar.get("caravan",null) if calendar is Dictionary else null
	board_caravan.visible=caravan is Dictionary and caravan.get("boarding_enabled",false)
	if board_caravan.visible:
		var anchor:Variant=caravan.get("anchor",{})
		board_caravan.disabled=not caravan.get("boarding",false) or not anchor is Dictionary or (self_pos.distance_to(Vector2(float(anchor.get("x",0)),float(anchor.get("z",0))))>3.0 if anchor is Dictionary else true)
		board_caravan.text="Board Lantern Caravan" if not board_caravan.disabled else "Caravan • Wait for boarding"
	if activity is Dictionary:
		var stage:int=clampi(int(activity.get("stage",0)),0,3)
		var stops:Variant=activity.get("stops",[])
		var next:Variant=stops[stage] if stops is Array and stage<stops.size() else null
		festival_button.text="Civic trail: complete" if activity.get("completed",false) else "Civic trail %d/3"%stage
		festival_button.disabled=not activity.get("eligible",false) or not next is Dictionary or (self_pos.distance_to(Vector2(float(next.get("x",0)),float(next.get("z",0))))>2.75 if next is Dictionary else true)
	if guide_label.visible:
		guide_label.add_theme_color_override("font_color",Color("a5c3e2") if guide.get("period","")=="night" else Color("e6cb8d"))
		guide_label.text="%s / %s\n%s: %s" % [str(guide.get("period","")).capitalize(),str(guide.get("weather","")).capitalize(),str(guide.get("guide","Guide")),"Nearby" if guide.get("nearby",false) else "At arrival"]
		lore_button.disabled=not guide.get("nearby",false)
		tip_button.disabled=lore_button.disabled
	site_id=""
	var closest:=3.0
	var site_name:="No gathering site nearby"
	var claimed:=false
	for s in data.get("sites",[]):
		var distance:=self_pos.distance_to(Vector2(float(s.x),float(s.z)))
		if distance<=closest:
			closest=distance
			site_id=str(s.id)
			site_name=str(s.name)
			claimed=bool(s.get("claimed",false))
	target_id=""
	var closest_enemy:=4.5
	var enemy_name:=""
	for id in actors:
		var a: Node3D=actors[id]
		var distance:=self_pos.distance_to(Vector2(a.target_position.x,a.target_position.z))
		if a.visible and distance<=closest_enemy:
			closest_enemy=distance
			target_id=id
			enemy_name=str(a.label_name)+" %d/%d HP / %s" % [a.hp,a.max_hp,str(a.get_meta("pattern","guardian")).capitalize()]
	focus_label.text="Civic trail: visit Lantern Gardens, Heartroot Plaza, then South Commons." if civic else site_name+("\n"+enemy_name if not enemy_name.is_empty() else "")
	gather.visible=not civic
	attune.visible=not civic
	strike.visible=not civic
	gather.disabled=site_id.is_empty() or claimed
	attune.text="Retry" if data.get("reward_retry",false) else "Attune"
	attune.disabled=site_id.is_empty() or (data.get("phase","")!="active" and not data.get("reward_retry",false))
	var r: Variant=data.get("route")
	route.visible=r is Dictionary
	if r is Dictionary:
		route.text="Travel to "+str(r.target).capitalize()
		route.disabled=self_pos.distance_to(Vector2(float(r.x),float(r.z)))>3.0
	var res: Dictionary=resources.get(target_id,{})
	var elapsed:=Time.get_ticks_msec()-int(res.get("received",0))
	var cooldown:=maxi(0,int(res.get("global_ms",0))-elapsed)
	var downed:=bool(res.get("vitals",{}).get("downed",false))
	strike.disabled=target_id.is_empty() or downed or cooldown>0
	skill.visible=false
	support.visible=false
	tactic.visible=false
	if not target_id.is_empty() and not res.is_empty():
		var v: Dictionary=res.get("vitals",{})
		var energy:=mini(int(res.get("max_energy",100)),int(res.get("energy",0))+floori(float(elapsed)*float(res.get("regen_per_second",5))/1000.0))
		var art: Dictionary=res.get("tactic",{})
		if not art.is_empty():
			tactic.visible=true
			tactic.tooltip_text="Requires a prior strike. Ward shields; Mark empowers the next hit; Twinstep follows a recent hit; Rootbreak and Gale Anchor alter an incoming pulse."
			var wait:=maxi(0,int(art.get("remaining_ms",0))-elapsed)
			tactic.text=str(art.name)+(" / %.1fs"%(float(wait)/1000.0) if wait>0 else " / %d E"%int(art.cost))
			tactic.disabled=downed or cooldown>0 or wait>0 or energy<int(art.cost)
		focus_label.text+="\nYou: %d HP / %d energy" % [int(v.get("hp",100)),energy]
		for ability in res.get("skills",[]):
			if int(ability.get("slot",0))==0:
				continue
			skill.visible=true
			skill_slot=int(ability.slot)
			skill.text=str(ability.name)
			var slots: Array=res.get("slot_ms",[])
			var slot_left:=int(slots[skill_slot]) if skill_slot<slots.size() else 0
			skill.disabled=downed or cooldown>0 or slot_left>elapsed or energy<int(ability.cost)
			break
		for ability in res.get("support",[]):
			if str(ability.id)=="revive":
				continue
			support.visible=true
			support_action=str(ability.id)
			support.text=str(ability.name)
			support.disabled=downed or cooldown>0 or int(res.get("support_ms",{}).get(support_action,0))>elapsed or energy<int(ability.cost)
			break
