extends SceneTree
const View=preload("res://scripts/world_pvp_match_view.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var v=View.new()
	root.add_child(v)
	var checks:=0
	var failures:=0
	var roster=[{"name":"Moss","hp":100,"team":0},{"name":"Fern","hp":0,"team":1}]
	v.apply({"type":"duel_start","remaining_ms":93000,"team":0,"roster":roster})
	for ok in [v.visible,v.active,"Moss" in v.roster_label.text,"Ally" in v.roster_label.text,"Rival" in v.roster_label.text,"Out" in v.roster_label.text,"01:33" in v.clock_label.text]:
		checks+=1
		if not ok:failures+=1
	v.apply({"type":"duel_state","remaining_ms":30000,"team":1,"roster":roster})
	for ok in ["00:30" in v.clock_label.text,"Ally · Fern" in v.roster_label.text]:
		checks+=1
		if not ok:failures+=1
	v.apply({"type":"duel_end"})
	checks+=1
	if v.visible or v.active:failures+=1
	print("PVP_MATCH_VIEW ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
