extends SceneTree
const E=preload("res://scripts/underroot/exterior_story.gd")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const R=preload("res://scripts/underroot/exterior_region.gd")
const Hero=preload("res://scripts/hero.gd")
const Registry=preload("res://scripts/region_registry.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	check(Registry.new().destination(E.center("briarwood_commons"))=="","default registry isolated")
	check(not F.enabled([]),"default flags disabled")
	check(E.ids()==["briarwood_commons","highwind_ridge"],"canonical region order")
	for choice in ["preserve","share"]:
		var flags:Dictionary={"quests":{"m24_lantern":{"n":1,"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],"underroot_charter":{"schema":"underroot-charter-v1","accepted":true},"underroot_unaa":{"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]},"underroot_act":{"schema":1,"stage":4,"choice":choice}}
		check(not E.eligible("briarwood_commons",flags),"prior chapter required")
		flags[F.KEY]={"schema":1,"records":F.ORDER.duplicate()}
		flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
		check(E.eligible("briarwood_commons",flags),"both choices eligible")
		check(not E.eligible("highwind_ridge",flags),"ridge locked")
		for malformed in [null,[],{"schema":1,"records":{}},{"schema":2,"records":{"briarwood_commons":["squirrel_steward"]}},{"schema":1,"records":{"highwind_ridge":["raven_keeper"]}},{"schema":1,"records":{"briarwood_commons":["squirrel_steward","squirrel_steward"]}}]:
			check(not E.valid(malformed,flags),"malformed record denied")
		for id in E.ids():
			check(E.eligible(id,flags),"region eligible")
			check(E.holds(id,E.arrival(id)) and E.holds(id,E.exit_at(id)),"gates inside geometry")
			check(E.propose(flags,id,E.order(id).back()).is_empty(),"skip refused")
			for site in E.region(id).sites:
				var old:=flags.duplicate(true)
				var proposed:=E.propose(flags,id,site.id)
				check(old==flags,"pure proposal")
				check(E.valid(proposed,flags),"proposal valid")
				flags[E.KEY]=proposed
				check(E.propose(flags,id,site.id).is_empty(),"no replay")
				check(E.site_at(id,E.point(id,site.at)).id==site.id,"site at exact position")
				check(E.site_at(id,E.point(id,site.at)+Vector3(2,0,0)).is_empty(),"bounded site")
			check(E.complete(flags,id),"completed region")
		flags.erase(W.KEY)
		check(not E.valid(flags[E.KEY],flags),"prerequisite loss rejected")
	for id in E.ids():
		var standard:=R.build(id,false)
		var lite:=R.build(id,true)
		root.add_child(standard)
		root.add_child(lite)
		check(standard.get_child_count()>lite.get_child_count(),"Lite scene reduction")
		for scene in [standard,lite]:
			check(scene.find_children("*","StaticBody3D",true,false).size()>=7,"physical floor, bounds and structures")
			for sprite in scene.find_children("*","Sprite3D",true,false):check(sprite.texture!=null,"loaded resident texture")
		standard.queue_free()
		lite.queue_free()
	for species in ["squirrel","raven","falcon"]:
		var id:String="woodland_"+species
		var atlas:=load("res://art/heroes/"+id+".png") as Texture2D
		check(atlas!=null and atlas.get_size()==Vector2(1200,640),"native atlas dimensions")
		if atlas==null:continue
		for direction in 8:
			for frame in 15:
				var pic:=Hero.sheet_frame(id,direction,frame) as AtlasTexture
				check(pic!=null and pic.atlas==atlas and pic.region==Rect2(frame*80,direction*80,80,80),"authored frame "+species)
	await process_frame
	await process_frame
	print("EXTERIOR_EXPANSION_CONTRACT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
