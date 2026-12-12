extends SceneTree
const View=preload("res://scripts/underroot/shared_encounter_view.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var r:="underroot_lumenwater"
	var inst:="instance-one"
	var wind:={"cast":1,"origin":{"x":752.0,"z":408.0},"axis":{"x":2.0,"z":0.0},"remaining":1.3}
	var row:={"id":"lantern_moth","x":752.0,"z":408.0,"hp":38,"max_hp":38,"windup":wind}
	var packet:={"type":"underroot_encounters","region":r,"instance":inst,"foes":[row],"events":[]}
	check("valid",v.apply(packet,r,inst))
	check("one actor",v.actors.size()==1)
	check("one warning",v.warnings.size()==1)
	check("bounded children",v.get_child_count()==2)
	var warning:Node=v.warnings.lantern_moth
	check("repeat valid",v.apply(packet,r,inst))
	check("reuse warning",v.warnings.lantern_moth==warning and v.get_child_count()==2)
	check("wrong instance",not v.apply(packet,r,"wrong"))
	check("wrong region",not v.apply(packet,"underroot_archive",inst))
	var bad:=packet.duplicate(true)
	bad.foes.append(row)
	check("duplicates",not v.apply(bad,r,inst))
	bad=packet.duplicate(true)
	bad.foes[0].x=9999
	check("out of region",not v.apply(bad,r,inst))
	bad=packet.duplicate(true)
	bad.foes[0].windup.remaining=99
	check("invalid remaining",not v.apply(bad,r,inst))
	check("invalid packets preserve",v.get_child_count()==2)
	var health:={"type":"underroot_encounter_vitals","region":r,"instance":inst,"hp":93,"max_hp":100,"shield":0,"downed":false,"recovery_ms":0}
	check("valid vitals",v.apply_health(health,r,inst))
	health.hp=-1
	check("negative HP rejected",not v.apply_health(health,r,inst))
	check("prior HP retained",v.health.hp==93)
	row.windup=null
	check("resolve",v.apply(packet,r,inst))
	check("clear warning",v.warnings.is_empty() and v.get_child_count()==1)
	packet.foes=[]
	check("empty removes actors",v.apply(packet,r,inst) and v.get_child_count()==0)
	v.clear()
	check("travel cleanup",v.health.is_empty() and v.actors.is_empty() and v.warnings.is_empty())
	v.free()
	print("SHARED_ENCOUNTER_VIEW %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
