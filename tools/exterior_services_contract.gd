extends SceneTree
const S=preload("res://scripts/underroot/exterior_services.gd")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for ending in ["preserve","share"]:
		var flags:Dictionary={"quests":{"m24_lantern":{"n":1,"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],"underroot_charter":{"schema":"underroot-charter-v1","accepted":true},"underroot_unaa":{"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]},"underroot_act":{"schema":1,"stage":4,"choice":ending},"underroot_plains":{"schema":1,"records":F.ORDER.duplicate()},"underroot_windgrass":{"schema":1,"records":W.ORDER.duplicate()},"exterior_expansion":{"schema":1,"records":{"briarwood_commons":E.order("briarwood_commons"),"highwind_ridge":E.order("highwind_ridge")}}}
		for id in S.ids():
			check(S.eligible(flags,id),"eligible "+id)
			var sites:Array=S.spec(id).sites
			check(sites.size()==3,"three anchors")
			check(S.propose(flags,id,sites[1].id).is_empty(),"cannot skip")
			for site in sites:
				var at:=S.center(id)+S.local(site)
				check(S.site_at(id,at).id==site.id,"exact anchor")
				check(S.site_at(id,at+Vector3(2,0,0)).is_empty(),"range bound")
			for repeat in 3:
				for index in [0,1,2,0]:
					var old:=flags.duplicate(true)
					var proposal:=S.propose(flags,id,sites[index].id)
					check(S.valid(proposal,flags),"valid next stage")
					check(flags==old,"proposal is pure")
					flags[S.KEY]=proposal
					if index==1:check(S.propose(flags,id,sites[index].id).is_empty(),"no duplicate stage")
				check(S.row(flags,id).completed==repeat+1,"repeatable")
			check(S.rank(3)=="Trusted Helper","earned rank")
			var cap:=flags.duplicate(true)
			cap[S.KEY].regions[id]={"stage":0,"completed":999}
			check(S.valid(cap[S.KEY],cap),"valid cap")
			check(S.propose(cap,id,sites[0].id).is_empty(),"cap enforced")
			for bad in [true,-1,1.5,1000,"3"]:
				var forged:=flags.duplicate(true)
				forged[S.KEY].regions[id].completed=bad
				check(not S.valid(forged[S.KEY],forged),"invalid counter")
		var orphan:=flags.duplicate(true)
		orphan.erase(E.KEY)
		check(not S.valid(orphan[S.KEY],orphan),"missing prerequisites")
		check(not S.valid({"schema":1,"regions":{"unknown":{"stage":1,"completed":0}}},flags),"unknown region denied")
		check(not S.valid({"schema":1,"regions":{}},flags),"empty ledger denied")
	print("EXTERIOR_SERVICE_CONTRACT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
