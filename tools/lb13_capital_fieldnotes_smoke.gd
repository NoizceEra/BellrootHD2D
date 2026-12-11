extends SceneTree
const View:=preload("res://scripts/world_living_view.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
 var v:=View.new()
 root.add_child(v)
 await process_frame
 var packets:Array=[]
 v.requested.connect(func(packet:Dictionary):packets.append(packet))
 v.set_player(Vector3(382,0,32))
 var stops:=[{"id":"lantern_garden","x":382.0,"z":32.0},{"id":"heartroot_plaza","x":420.0,"z":14.0},{"id":"south_commons","x":420.0,"z":52.0}]
 v.apply_world({"type":"living_state","region":"lebellia","name":"Lebellia","phase":"active","event":"Stillwater Stories",
  "contributions":0,"goal":3,"remaining_ms":70000,"sites":[],"route":null,
  "field_guide":{"period":"day","weather":"clear","guide":"Lantern Stewards","nearby":true,
  "calendar":{"server_ms":1000,"festival":{"name":"Stillwater Stories","end_ms":71000},
  "activity":{"festival_id":"festival:season-week-123","stage":0,"eligible":true,"completed":false,
  "persistence":"server_durable","stops":stops},"caravan":null}}})
 v._refresh()
 check(v.festival_button.visible and not v.festival_button.disabled,"Capital festival station active at authored location")
 check(not v.gather.visible and not v.attune.visible and not v.strike.visible,"Capital does not display ecology or combat controls")
 check(not v.bestiary_button.visible and not v.lore_button.visible and not v.tip_button.visible,"Capital hides regional combat lore actions")
 check(v.focus_label.text.begins_with("Civic trail:"),"Capital has an appropriate festival objective")
 v.festival_button.pressed.emit()
 check(packets.size()==1 and packets[0]=={"type":"living_festival","festival_id":"festival:season-week-123","step":0},"Capital emits strict stage request with no rewards or coordinates")
 v.set_player(Vector3(440,0,55))
 v._refresh()
 check(v.festival_button.disabled,"Out-of-range civic activity is unavailable")
 v.data.field_guide.calendar.activity.stage=3
 v.data.field_guide.calendar.activity.completed=true
 v._refresh()
 check(v.festival_button.disabled and v.festival_button.text=="Civic trail: complete","Completed festival remains read-only")
 v.data.region="chimecross"
 v.data.field_guide.calendar.erase("activity")
 v._refresh()
 check(v.gather.visible and v.attune.visible and v.strike.visible,"Ordinary regional controls recover after capital view")
 print("LB13_CAPITAL_CLIENT_SMOKE ",checks," checks, ",failures," failures")
 v.queue_free()
 await process_frame
 quit(1 if failures>0 else 0)
