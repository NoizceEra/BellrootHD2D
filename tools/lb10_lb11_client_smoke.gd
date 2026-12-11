extends SceneTree
const View:=preload("res://scripts/world_living_view.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
 checks+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
 var v:=View.new()
 root.add_child(v)
 await process_frame
 var packets:Array=[]
 v.requested.connect(func(packet:Dictionary):packets.append(packet))
 v.set_player(Vector3(0,0,0))
 v.apply_world({"type":"living_state","region":"chimecross","name":"Chimecross","phase":"active","event":"Civic trail","remaining_ms":1000,
 "sites":[],"field_guide":{"period":"day","weather":"clear","guide":"Wren","nearby":true,
 "calendar":{"server_ms":1000,
 "activity":{"eligible":true,"completed":false,"stage":0,"festival_id":"festival:season-week-1","participants":1,
 "stops":[{"id":"welcome","x":0.0,"z":0.0},{"id":"garden","x":5.0,"z":0.0},{"id":"stories","x":10.0,"z":0.0}]},
 "festival":{"name":"Seedwake Lanterns","focus":"Restoration","faction":"lantern_concord","end_ms":700000,"next_name":"Highbough Gathering"},
 "caravan":{"boarding_enabled":true,"boarding":true,"anchor":{"x":0.0,"z":0.0},"visual":{"scenic_only":true,"phase":"travelling","start":{"x":0.0,"z":0.0},"end":{"x":6.0,"z":0.0},"start_ms":500,"end_ms":1500}}}}})
 v._refresh()
 check(v.festival_button.visible and not v.festival_button.disabled,"Civic activity visible when within server-authoritative station")
 v.festival_button.pressed.emit()
 check(packets.size()==1 and packets[0].type=="living_festival" and packets[0].step==0,"Activity button sends stage only, never damage or reward")
 check(v.board_caravan.visible and not v.board_caravan.disabled,"Boarding available only at the authored departure point")
 v.board_caravan.pressed.emit()
 check(packets.size()==2 and packets[1]=={"type":"living_caravan_board"},"Boarding requests no client position, currency or reward")
 v._update_caravan()
 check(v.caravan_model!=null and v.caravan_model.visible,"Caravan has animated procedural 3D cart")
 check(v.caravan_model.position.x>0.0 and v.caravan_model.position.x<=6.0,"Caravan interpolates within its approved track")
 v.set_player(Vector3(100,0,0))
 v._refresh()
 check(v.festival_button.disabled and v.board_caravan.disabled,"Civic actions disable outside server-authored positions")
 v.data.field_guide.calendar.erase("activity")
 v.data.field_guide.calendar.caravan.visual=null
 v.data.field_guide.calendar.caravan.boarding_enabled=false
 v._refresh()
 v._update_caravan()
 check(not v.festival_button.visible and not v.board_caravan.visible and not v.caravan_model.visible,"Disabled preview hides controls and visual")
 print("LB10_LB11_CLIENT_SMOKE ",checks," checks, ",failures," failures")
 v.queue_free()
 await process_frame
 quit(1 if failures>0 else 0)
