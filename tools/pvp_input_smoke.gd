extends SceneTree
const InputRoute=preload("res://scripts/world_pvp_input.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var checks:=0
	var failures:=0
	for row in [
		[false,0,true,true,100,1000,0,0,100,0,0,false,""],
		[true,0,true,true,100,1000,0,0,100,0,0,true,"duel_strike"],
		[true,1,true,true,100,1000,0,0,30,0,0,true,"duel_signature"],
		[true,2,true,true,100,1000,0,0,25,0,0,true,"duel_guard"],
		[true,3,true,true,100,1000,0,0,100,0,0,true,""],
		[true,0,true,false,100,1000,0,0,100,0,0,true,""],
		[true,0,false,true,100,1000,0,0,100,0,0,true,""],
		[true,0,true,true,0,1000,0,0,100,0,0,true,""],
		[true,0,true,true,100,1000,1500,0,100,0,0,true,""],
		[true,0,true,true,100,1000,0,1500,100,0,0,true,""],
		[true,1,true,true,100,1000,0,0,29,0,0,true,""],
		[true,1,true,true,100,1000,0,0,100,1500,0,true,""],
		[true,2,true,true,100,1000,0,0,24,0,0,true,""],
		[true,2,true,true,100,1000,0,0,100,0,1500,true,""]]:
		var r:=InputRoute.route(row[0],row[1],row[2],row[3],row[4],row[5],row[6],row[7],row[8],row[9],row[10])
		checks+=1
		if r.consumed!=row[11] or r.action!=row[12]:failures+=1;print("FAIL ",row)
	print("PVP_INPUT ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
