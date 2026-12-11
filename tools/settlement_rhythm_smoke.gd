extends SceneTree
const R:=preload("res://scripts/willow_resident.gd")
func _initialize()->void:
	var points:Array[Vector3]=[Vector3.ZERO,Vector3(3,0,0)]
	var ok:=true
	ok=ok and R.position_at(points,0)==points[0]
	ok=ok and R.position_at(points,3)==points[0]
	ok=ok and R.position_at(points,12)==points[1]
	ok=ok and R.position_at(points,24)==points[0]
	ok=ok and R.position_at(points,-24)==points[0]
	ok=ok and R.position_at(points,9).x>0.0
	ok=ok and R.position_at(points,9).x<3.0
	ok=ok and R.position_at(points,8.0,16.0,.6)==points[1]
	var story:=preload("res://scripts/lebellia_story.gd")
	var fresh:Dictionary={}
	var finished:Dictionary={"quests":{"m24_lantern":{"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"]}
	ok=ok and story.underroot_brief(fresh).contains("closed")
	ok=ok and story.underroot_brief(finished).contains("no new passage")
	ok=ok and story.underroot_brief({"quests":finished.quests}).contains("closed")
	var a:=R.new()
	var b:=R.new()
	a.route=points
	b.route=points
	a.configure_ecosystem(0)
	b.configure_ecosystem(1)
	ok=ok and a.cadence!=b.cadence and a.dwell!=b.dwell
	a.free()
	b.free()
	print("SETTLEMENT_RHYTHM_PASS" if ok else "SETTLEMENT_RHYTHM_FAIL")
	quit(0 if ok else 1)
