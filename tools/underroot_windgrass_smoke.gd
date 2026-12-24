extends SceneTree
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const R=preload("res://scripts/underroot/windgrass_region.gd")
const FR=preload("res://scripts/underroot/great_plains_region.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for choice in ["preserve","share"]:
		var flags:Dictionary={"quests":{"m24_lantern":{"n":1,"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],"underroot_charter":{"schema":"underroot-charter-v1","accepted":true},"underroot_unaa":{"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]},"underroot_act":{"schema":1,"stage":4,"choice":choice}}
		check(not W.eligible(flags),"no early access")
		check(W.propose(flags,"courier").is_empty(),"no early records")
		for id in F.ORDER:flags[F.KEY]=F.propose(flags,id)
		check(W.eligible(flags),"first contact completed")
		for bad in [null,[],{"schema":1,"records":[]},{"schema":1,"records":["owl_watch"]},{"schema":1,"records":["courier","courier"]},{"schema":2,"records":["courier"]},{"schema":1,"records":["courier"],"extra":true}]:
			check(not W.valid(bad,flags),"malformed rejected")
		check(W.propose(flags,"waystation").is_empty(),"skip rejected")
		for id in W.ORDER:
			var before:=flags.duplicate(true)
			var next:=W.propose(flags,id)
			check(flags==before,"proposal pure")
			check(W.valid(next,flags),"ordered record valid")
			flags[W.KEY]=next
			check(W.propose(flags,id).is_empty(),"replay rejected")
			check(not W.speech(id,flags).is_empty(),"contact has dialogue")
			check(W.at_site(W.CENTER+W.SITES[id])==id,"authored site")
			check(W.at_site(W.CENTER+W.SITES[id]+Vector3(2,0,0))=="","proximity bounded")
		check(flags[W.KEY].records==W.ORDER,"route complete")
		check(W.goal(flags)==W.CENTER+Vector3(45,0,0),"eastern horizon goal")
		flags.erase(F.KEY)
		check(not W.valid(flags[W.KEY],flags),"dependency loss rejects record")
	var standard:=R.build(false)
	var lite:=R.build(true)
	var frontier:=FR.build(false)
	var frontier_lite:=FR.build(true)
	for scene in [standard,lite,frontier,frontier_lite]:
		root.add_child(scene)
		check(scene.get_child_count()>30,"scene populated")
		check(scene.find_children("*","StaticBody3D",true,false).size()>=5,"floor and boundaries")
		for sprite in scene.find_children("*","Sprite3D",true,false):
			check(sprite.texture!=null,"NPC sprite loaded")
	# Lite thins inside sub-nodes (lantern lights, grass instances, rows), so weigh the whole tree.
	check(_weight(lite)<_weight(standard),"Windgrass Lite cap")
	check(_weight(frontier_lite)<_weight(frontier),"frontier Lite cap")
	check(not W.holds(Vector3.INF),"finite bounds")
	check(not W.holds(F.CENTER) and not F.holds(W.CENTER),"regions distinct")
	var audio:=load("res://art/ambience/plains_windgrass.ogg") as AudioStream
	check(audio!=null and absf(audio.get_length()-32.0)<.1,"original music imported")
	for scene in [standard,lite,frontier,frontier_lite]:scene.queue_free()
	await process_frame
	print("WINDGRASS_CONTRACT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)

func _weight(scene: Node) -> int:
	var total := scene.find_children("*", "", true, false).size()
	for batch in scene.find_children("*", "MultiMeshInstance3D", true, false):
		total += batch.multimesh.instance_count
	return total
