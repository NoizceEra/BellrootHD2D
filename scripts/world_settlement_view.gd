extends Node3D
## Render-only shared restoration. No local flag/bag writes, no collision.
signal requested(packet: Dictionary)
signal kitchen_requested
const STEWARD_LINES := ["The garden needs willing paws. Bring root fibre or iron bloom.","The seedlings have taken root. Help raise the lantern.","The lantern is lit. One final effort will restore the garden.","The garden is restored. The communal kitchen is open."]
const PROJECT := "chimecross_resting_garden"
const ANCHOR := Vector3(14,0,8)
const STAGES := ["Awaiting restoration","Planted garden beds","Communal lanterns","Harvest celebration"]
# Shared restoration stages remain in the boot pack; offline/title startup
# does not need to instantiate or decode them. Load the exact authored
# scene only when an accepted snapshot actually needs that stage.
const MODELS := [
	"res://art/living_world/models/resting_garden_stage_1.glb",
	"res://art/living_world/models/resting_garden_stage_2.glb",
	"res://art/living_world/models/resting_garden_stage_3.glb"]
const MATERIALS := {"root_fibre":"Root Fibre","iron_bloom":"Iron Bloom"}
var state:Dictionary={}
var personal:Dictionary={}
var pending:Dictionary={}
var stage_model:Node3D
var marker:Label3D
var overlay:CanvasLayer
var toggle:Button
var curtain:ColorRect
var panel:PanelContainer
var summary:Label
var notice:Label
var progress:ProgressBar
var material:OptionButton
var quantity:OptionButton
var donate:Button
var retry:Button
var nearby:=false
var refresh_at:=0
var pending_at:=0
var heading:Label
var kitchen:Button
var steward:Label
var panel_theme:Theme
var panel_style:StyleBoxFlat

func _ready()->void:
	marker=Label3D.new()
	marker.text="Shared Resting Garden"
	marker.position=ANCHOR+Vector3(0,2.35,0)
	marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marker.font_size=48
	marker.pixel_size=.009
	marker.modulate=Color("ffe0a1")
	marker.hide()
	add_child(marker)
	overlay=CanvasLayer.new()
	overlay.layer=27
	add_child(overlay)
	toggle=Button.new()
	toggle.text="Shared Garden"
	toggle.custom_minimum_size=Vector2(148,44)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	toggle.offset_left=-74
	toggle.offset_right=74
	toggle.offset_top=-124
	toggle.offset_bottom=-80
	toggle.pressed.connect(open)
	overlay.add_child(toggle)
	toggle.hide()
	curtain=ColorRect.new()
	curtain.color=Color(0,0,0,.66)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter=Control.MOUSE_FILTER_STOP
	overlay.add_child(curtain)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.add_child(center)
	panel=PanelContainer.new()
	var parchment:=StyleBoxFlat.new()
	panel_style=parchment
	panel_theme=Theme.new()
	panel.theme=panel_theme
	parchment.bg_color=Color("ead9ad")
	parchment.border_color=Color("90714b")
	parchment.set_border_width_all(3)
	parchment.set_corner_radius_all(10)
	parchment.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",parchment)
	center.add_child(panel)
	var layout:=VBoxContainer.new()
	layout.add_theme_constant_override("separation",8)
	panel.add_child(layout)
	var head:=Label.new()
	heading=head
	head.text="THE RESTING GARDEN"
	head.add_theme_color_override("font_color",Color("493524"))
	head.add_theme_font_size_override("font_size",20)
	layout.add_child(head)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	var body:=VBoxContainer.new()
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",8)
	scroll.add_child(body)
	summary=_label(body)
	steward=_label(body)
	progress=ProgressBar.new()
	progress.max_value=60
	progress.custom_minimum_size.y=22
	progress.show_percentage=false
	body.add_child(progress)
	var info:=_label(body)
	info.text="Shared restoration • 1 point per material. Up to 10 per account each UTC day. Solo supplies are separate."
	material=OptionButton.new()
	material.custom_minimum_size.y=44
	for id in MATERIALS:material.add_item(MATERIALS[id]);material.set_item_metadata(material.item_count-1,id)
	body.add_child(material)
	quantity=OptionButton.new()
	quantity.custom_minimum_size.y=44
	for n in range(1,11):quantity.add_item(str(n)+" material"+("s" if n>1 else ""),n)
	body.add_child(quantity)
	material.item_selected.connect(func(_i:int):_render())
	quantity.item_selected.connect(func(_i:int):_render())
	donate=_button(body,"Contribute",_donate)
	notice=_label(body)
	retry=_button(body,"Retry same contribution",_retry)
	kitchen=_button(body,"Open communal kitchen",func():
		if kitchen.disabled:return
		close()
		kitchen_requested.emit())
	kitchen.hide()
	var footer:=HBoxContainer.new()
	layout.add_child(footer)
	_button(footer,"Refresh",_refresh)
	_button(footer,"Close",close)
	get_viewport().size_changed.connect(func():_resize(scroll))
	_resize(scroll)
	curtain.hide()

func _label(parent:Node)->Label:
	var l:=Label.new()
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("493524"))
	parent.add_child(l)
	return l
func _button(parent:Node,text_value:String,fn:Callable)->Button:
	var b:=Button.new()
	b.text=text_value
	b.custom_minimum_size.y=44
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(fn)
	parent.add_child(b)
	return b
func _resize(scroll:ScrollContainer)->void:
	var size:=get_viewport().get_visible_rect().size
	var physical:=Vector2(get_window().size)
	var scale_factor:=clampf(maxf(size.x/maxf(1,physical.x),size.y/maxf(1,physical.y)),1.0,4.0)
	panel_theme.default_font_size=roundi(16*scale_factor)
	heading.add_theme_font_size_override("font_size",roundi(20*scale_factor))
	panel_style.set_content_margin_all(10*scale_factor)
	var w:=minf(380*scale_factor,size.x-24*scale_factor)
	var height:=minf(450*scale_factor,size.y-16*scale_factor)
	panel.custom_minimum_size=Vector2(w,height)
	scroll.custom_minimum_size=Vector2(maxf(100,w-24*scale_factor),maxf(50,height-140*scale_factor))
	for button in panel.find_children("*","BaseButton",true,false):
		button.custom_minimum_size.y=44*scale_factor
	toggle.add_theme_font_size_override("font_size",roundi(16*scale_factor))
	toggle.custom_minimum_size=Vector2(148,44)*scale_factor
	toggle.offset_left=-74*scale_factor
	toggle.offset_right=74*scale_factor
	toggle.offset_top=-124*scale_factor
	toggle.offset_bottom=-80*scale_factor
	# Container minimum sizes can shrink on rotation; reset the previous allocation.
	panel.reset_size()
func is_open()->bool:return is_instance_valid(curtain) and curtain.visible
func open()->void:
	if not nearby:return
	curtain.show()
	toggle.hide()
	notice.text="Loading shared project..."
	_refresh()
	_render()
func close()->void:
	curtain.hide()
	toggle.visible=nearby
func set_context(allowed:bool,here:Vector2)->void:
	var was_near:=nearby
	nearby=allowed and here.distance_to(Vector2(ANCHOR.x,ANCHOR.z))<=4.0
	if was_near!=nearby:_render()
	if not nearby and is_open():close()
	toggle.visible=nearby and not is_open() and not state.is_empty()
	if is_open() and pending.is_empty() and Time.get_ticks_msec()>=refresh_at:_refresh()
	if is_open() and not pending.is_empty():retry.visible=Time.get_ticks_msec()-pending_at>=5000
func apply_state(data:Dictionary)->void:
	if data.get("project_id")!=PROJECT:return
	var points:=int(data.get("points",-1))
	var revision:=int(data.get("revision",-1))
	var stage:=int(data.get("stage",-1))
	if points<0 or points>60 or stage!=floori(points/20.0) or revision<0 or revision>60:return
	if revision<int(state.get("revision",-1)):return
	var old_stage:=int(state.get("stage",-1))
	if revision==int(state.get("revision",-1)) and int(data.get("season",{}).get("start_ms",0))<int(state.get("season",{}).get("start_ms",0)):return
	state=data.duplicate(true)
	marker.show()
	marker.text="Shared Resting Garden • %d / 60" % points
	if stage!=old_stage or (stage>0 and not is_instance_valid(stage_model)):
		if is_instance_valid(stage_model):
			remove_child(stage_model)
			stage_model.queue_free()
		stage_model=null
		if stage>0:
			var path: String=MODELS[stage-1]
			var model: PackedScene=load(path) if ResourceLoader.exists(path,"PackedScene") else null
			if model!=null:
				stage_model=model.instantiate()
				add_child(stage_model)
				stage_model.position=ANCHOR
			else:
				# Authoritative project state still renders. A later valid
				# snapshot can retry a missing visual without changing it.
				push_warning("Shared garden stage scene unavailable: "+path)
	_render()
func apply_personal(data:Dictionary)->void:
	if int(data.get("revision",-1))!=int(state.get("revision",-2)):return
	personal=data.duplicate(true)
	_render()
func _refresh()->void:
	if not pending.is_empty() or Time.get_ticks_msec()<refresh_at-2000:return
	refresh_at=Time.get_ticks_msec()+3000
	requested.emit({"type":"settlement_get"})
func _uuid()->String:
	var hex:=Crypto.new().generate_random_bytes(16).hex_encode()
	return "%s-%s-4%s-8%s-%s" % [hex.substr(0,8),hex.substr(8,4),hex.substr(13,3),hex.substr(17,3),hex.substr(20,12)]
func _render()->void:
	if not is_instance_valid(summary):return
	var points:=int(state.get("points",0))
	var stage:=clampi(int(state.get("stage",0)),0,3)
	var valid_personal:bool=not personal.is_empty() and int(personal.get("revision",-1))==int(state.get("revision",-2))
	var remaining:=int(personal.get("daily_remaining",0)) if valid_personal else 0
	var inventory:Dictionary=personal.get("inventory",{}) if valid_personal else {}
	summary.text="%s\n%d / 60 restoration points\n" % [STAGES[stage],points]
	summary.text+=("Daily remaining: %d\nRoot Fibre: %d • Iron Bloom: %d" % [remaining,int(inventory.get("root_fibre",0)),int(inventory.get("iron_bloom",0))]) if valid_personal else "Read-only or refreshing shared inventory."
	progress.value=points
	steward.text="Garden steward: "+STEWARD_LINES[stage]
	var season:Dictionary=state.get("season",{})
	if not season.is_empty():steward.text+="\nSeason: %s | Next: %s" % [str(season.get("name","")),str(season.get("next_name",""))]
	var faction:Dictionary=personal.get("faction",{}) if valid_personal else {}
	if not faction.is_empty():steward.text+="\n%s ? %s (%d)" % [str(faction.get("name","")),str(faction.get("rank","")),int(faction.get("points",0))]
	kitchen.visible=stage==3
	kitchen.disabled=not valid_personal or not nearby or not bool(personal.get("can_contribute",false)) or not pending.is_empty()
	var item:=str(material.get_selected_metadata())
	var n:=quantity.get_selected_id()
	donate.disabled=not nearby or not valid_personal or not bool(personal.get("can_contribute",false)) or not pending.is_empty() or points+n>60 or n>remaining or n>int(inventory.get(item,0))
	donate.text="Contribute %d" % n
	retry.visible=not pending.is_empty() and Time.get_ticks_msec()-pending_at>=5000
func _donate()->void:
	_render()
	if donate.disabled:return
	pending={"type":"settlement_contribute","project_id":PROJECT,"item_id":str(material.get_selected_metadata()),"quantity":quantity.get_selected_id(),"expected_revision":int(state.revision),"request_id":_uuid()}
	pending_at=Time.get_ticks_msec()
	notice.text="Recording contribution..."
	requested.emit(pending.duplicate(true))
	_render()
func _retry()->void:
	if pending.is_empty() or not nearby or Time.get_ticks_msec()-pending_at<5000:return
	pending_at=Time.get_ticks_msec()
	requested.emit(pending.duplicate(true))
	_render()
func apply_result(data:Dictionary)->void:
	if pending.is_empty() or data.get("request_id")!=pending.get("request_id"):return
	pending.clear()
	notice.text="Contribution recorded: %d point(s)." % int(data.get("accepted",0))
	_render()
func apply_error(data:Dictionary)->void:
	var code:=str(data.get("code","settlement_unavailable"))
	if not pending.is_empty() and data.get("request_id")==pending.get("request_id"):
		if code not in ["settlement_storage_unavailable","settlement_cooldown"]:
			pending.clear()
			personal.clear()
			refresh_at=0
	notice.text=code.trim_prefix("settlement_").replace("_"," ").capitalize()+". Refresh or retry when available."
	_render()
