extends SceneTree
const View=preload("res://scripts/world_settlement_view.gd")
var packets:Array[Dictionary]=[]
func _initialize()->void:call_deferred("_run")
func check(ok:bool,why:String)->bool:
	if not ok:
		push_error("LW01_VIEW_FAIL: "+why)
		quit(1)
	return ok
func state(n:int,rev:int)->Dictionary:
	return {"project_id":View.PROJECT,"points":n,"revision":rev,"stage":floori(n/20.0)}
func _run()->void:
	root.size=Vector2i(390,844)
	var view:=View.new()
	root.add_child(view)
	view.requested.connect(func(packet:Dictionary):packets.append(packet))
	await process_frame
	view.set_context(true,Vector2(14,8))
	if not check(not view.toggle.visible,"no unsupported or stale state toggle"):return
	view.apply_state(state(0,0))
	view.set_context(true,Vector2(14,8))
	if not check(view.toggle.visible and view.stage_model==null,"unrestored marker"):return
	view.toggle.pressed.emit()
	if not check(view.is_open() and packets[-1].type=="settlement_get" and view.donate.disabled,"read-only refresh"):return
	view.apply_personal({"revision":0,"daily_remaining":10,"inventory":{"root_fibre":12,"iron_bloom":4},"can_contribute":true})
	if not check(not view.donate.disabled,"verified owned material donation"):return
	view.quantity.select(4)
	view.donate.pressed.emit()
	var first:Dictionary=packets[-1].duplicate(true)
	if not check(first.quantity==5 and first.expected_revision==0 and first.item_id=="root_fibre" and view.donate.disabled,"single pending request"):return
	view.donate.pressed.emit()
	if not check(packets[-1]==first,"pending double click denied"):return
	view.pending_at=Time.get_ticks_msec()-6000
	view.retry.pressed.emit()
	if not check(packets[-1]==first,"retry retains same UUID and payload"):return
	view.apply_result({"request_id":"unrelated","accepted":5})
	if not check(not view.pending.is_empty(),"unrelated receipt ignored"):return
	view.apply_state(state(20,2))
	view.apply_personal({"revision":0,"daily_remaining":10,"inventory":{"root_fibre":12},"can_contribute":true})
	view.apply_result({"request_id":first.request_id,"accepted":5})
	if not check(is_instance_valid(view.stage_model) and view.donate.disabled,"stage one and stale personal state"):return
	view.apply_state(state(40,4))
	await process_frame
	if not check(view.stage_model.find_children("*","MeshInstance3D",true,false).size()>0,"lantern model loaded"):return
	view.apply_state(state(20,2))
	if not check(int(view.state.points)==40,"stale snapshot ignored"):return
	view.apply_state(state(60,6))
	await process_frame
	if not check(view.stage_model.find_children("*","CollisionObject3D",true,false).is_empty() and view.donate.disabled,"final stage noncolliding"):return
	view.set_context(true,Vector2(30,30))
	if not check(not view.is_open() and not view.toggle.visible,"out of range closes panel"):return
	view.set_context(true,Vector2(14,8))
	view.open()
	view.apply_state({"project_id":View.PROJECT,"points":60,"revision":6,"stage":3,"season":{"name":"Seedwake","next_name":"Highbough","start_ms":1000}})
	view.apply_personal({"revision":6,"daily_remaining":0,"inventory":{},"can_contribute":true,"faction":{"name":"Lantern Concord","rank":"Ally","points":10}})
	if not check(view.kitchen.visible and not view.kitchen.disabled and "Seedwake" in view.steward.text and "Lantern Concord" in view.steward.text,"completed kitchen and server season/faction display"):return
	view.apply_state({"project_id":View.PROJECT,"points":60,"revision":6,"stage":3,"season":{"name":"Stillwater","next_name":"Seedwake","start_ms":0}})
	if not check("Seedwake" in view.steward.text,"older calendar rejected"):return
	await process_frame
	print("PORTRAIT logical=",root.get_visible_rect().size," panel=",view.panel.size," window=",root.size)
	if not check(view.panel.size.x<=root.get_visible_rect().size.x and view.panel.size.y<=root.get_visible_rect().size.y and view.donate.custom_minimum_size.y*root.size.x/root.get_visible_rect().size.x>=43.9,"portrait panel bounds/tap size"):return
	root.size=Vector2i(844,390)
	await process_frame
	await process_frame
	print("LANDSCAPE logical=",root.get_visible_rect().size," panel=",view.panel.size," window=",root.size)
	if not check(view.panel.size.x<=root.get_visible_rect().size.x and view.panel.size.y<=root.get_visible_rect().size.y and view.donate.custom_minimum_size.y*root.size.y/root.get_visible_rect().size.y>=43.9,"landscape panel bounds/tap size"):return
	view.free()
	print("LW01_VIEW_PASS: stage models, receipt retry, stale state, guest read-only, range and viewport bounds")
	quit(0)
