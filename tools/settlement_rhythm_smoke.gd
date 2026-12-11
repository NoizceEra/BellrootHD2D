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
	var profile:=R.profile_for("merchant")
	ok=ok and profile!=R.profile_for("gatherer")
	ok=ok and R.occupation_position_at(points,0.0,profile)==points[0]
	ok=ok and R.occupation_position_at(points,profile.x*.5,profile).x>0.0
	ok=ok and R.occupation_position_at(points,profile.x*.65,profile)==points[1]
	ok=ok and R.occupation_position_at(points,profile.x,profile)==points[0]
	ok=ok and R.occupation_position_at(points,-profile.x,profile)==points[0]
	for role in ["merchant","brewer","farmer","gatherer","tinker","turtle_talla","turtle_bracken","owl_archivist"]:
		var p:=R.profile_for(role)
		var previous:=R.occupation_position_at(points,0.0,p)
		for i in range(1,241):
			var at:=R.occupation_position_at(points,p.x*float(i)/240.0,p)
			ok=ok and at.x>=0.0 and at.x<=3.0 and absf(at.z)<.00001
			ok=ok and previous.distance_to(at)<.25
			previous=at
		ok=ok and previous==points[0]
	a.configure_ecosystem(0,"merchant")
	b.configure_ecosystem(1,"gatherer")
	ok=ok and a.occupation_profile!=b.occupation_profile and a.occupation_offset!=b.occupation_offset
	a.free()
	b.free()
	print("SETTLEMENT_RHYTHM_PASS" if ok else "SETTLEMENT_RHYTHM_FAIL")
	quit(0 if ok else 1)
