extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Civic=preload("res://scripts/underroot/plains_settlement.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	g.save_path=OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share"}
	check(g.sfx.theme_for(F.NAME)=="plains_outer_watch" and g.sfx.theme_for(W.NAME)=="plains_windgrass","distinct region themes")
	var stream:AudioStream=g.sfx._regional_stream("plains_outer_watch")
	check(stream is AudioStreamOggVorbis and stream.loop and absf(stream.get_length()-32.0)<.1,"imported original 32-second looping track")
	for id in [F.ID,W.ID]:
		if id==W.ID:g.flags[F.KEY]={"schema":1,"records":F.ORDER.duplicate()}
		g.world.region_stream.registry.enable_underroot_preview()
		g.world.region_stream.ensure(id)
		for kind in ["rest","archive"]:
			var pos:Vector3=Civic.point(id,kind)
			g.dungeon._move(pos)
			await physics_frame
			check(g.plains_civic_action().get("kind","")==kind,"service at point "+id+kind)
			var prior_hp:float=g.player.max_hp*.25
			g.player.hp=prior_hp
			g.player.alive=false
			check(g.plains_civic_action().is_empty() and not g.plains_civic_interact(),"dead denial")
			g.player.alive=true
			# Temporarily position an existing alive actor in range with a target,
			# without advancing physics or damage. Restore immediately.
			var e:Node3D
			for foe in g.enemies:
				if foe.alive:e=foe;break
			check(is_instance_valid(e),"combat fixture actor")
			if is_instance_valid(e):
				var old:Vector3=e.global_position
				var old_target=e.target
				e.global_position=pos+Vector3(0,0,4)
				e.target=g.player
				check(g.in_combat() and g.plains_civic_action().is_empty() and not g.plains_civic_interact(),"combat denial")
				check(g.player.hp==prior_hp,"denied rest no healing")
				e.target=old_target
				e.global_position=old
			check(Civic.nearby(g.flags,pos+Vector3(0,0,1.36)).is_empty(),"outside radius")
		var entry:Dictionary=g.world.region_stream.live.get(id,{})
		var settlement:Node=entry.root.find_child("PlainsSettlement",true,false)
		for key in Civic.PEOPLE[id]:
			var sprite:Sprite3D=settlement.get_node("Resident_"+key)
			Civic.animate(entry.root,id,sprite.global_position+Vector3(2,0,0),true)
			check(str(sprite.get_meta("pose","")).ends_with(":0") and sprite.texture!=null,"reduced motion valid resident pose")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("PLAINS_CIVIC_CONTRACT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
