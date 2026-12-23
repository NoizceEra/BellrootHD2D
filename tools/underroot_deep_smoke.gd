extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const Progress=preload("res://scripts/underroot/deep_progress.gd")
const Lebellia=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
var g:Node
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	var pos:=R.arrival(source,target)
	check("valid outbound "+source+" "+target,pos.is_finite())
	g.player.global_position=pos
	check("route "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
	check("actual streamed "+target,g.world.region_stream.current==target and g.world.region_stream.live.has(target))
	check("reciprocal arrival "+target,R.next_at(g.player.global_position)==source)
	check("source unloaded",not g.world.region_stream.live.has(source))
func visit(id:String,site:String)->void:
	g.player.global_position=R.CENTERS[id]+C.SITES[id][site].at
	check("interact "+site,g.underroot_interact())
	g.hud.close_menus()
func cleanup(main:Node)->void:
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=Lebellia.npc("watch")
	g.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	for id in R.IDS:
		for side in R.LINKS[id]:
			var target:String=R.LINKS[id][side]
			check("gate "+id+" "+side,R.next_at(R.port(id,side))==target)
			if target not in ["lebellia","lebellia_trade"]:
				check("reciprocal graph",R.arrival(target,id).is_finite() and R.next_at(R.arrival(target,id))==id)
	check("nonfinite denied",R.at(Vector3.INF)=="")
	var isolated:=Progress.new()
	for item in C.RECIPES:
		isolated.reset()
		check("unfunded craft denied",not isolated.craft(item))
		for mat in C.RECIPES[item]:
			check("valid material "+mat,C.ITEMS.has(mat) and C.ITEMS[mat].kind=="material")
			isolated.bag[mat]=C.RECIPES[item][mat]
		check("craft "+item,isolated.craft(item) and isolated.bag[item]==1)
		for mat in C.RECIPES[item]:check("conservation",isolated.bag[mat]==0)
		check("repeat denied",not isolated.craft(item))
	if not R.enabled():
		check("default entry denied",not g.underroot_route(R.IDS[0]))
		check("default workbench denied",not g.underroot_craft("accord_lantern"))
		print("DEEP_DEFAULT: %d checks, %d failures" % [checks,failures])
		await cleanup(main)
		quit(0 if failures==0 else 1)
		return
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("landing",g.underroot_route(R.IDS[0]))
	await physics_frame
	await go("underroot_refuge")
	check("skip branch denied",not g.underroot_route("underroot_archive"))
	await go("underroot_hushbell")
	await go("underroot_accord")
	var group:Node=g.world.region_stream.live["underroot_accord"].root
	check("salamander visible",group.find_children("SalamanderMarl","Sprite3D",true,false).size()==1)
	check("rat visible",group.find_children("RatRook","Sprite3D",true,false).size()==1)
	var marl:Sprite3D=group.find_children("SalamanderMarl","Sprite3D",true,false)[0]
	check("real Salamander sprite nonempty",marl.texture.get_image().get_used_rect().size.length()>0)
	g.player.global_position=R.port("underroot_accord","trade")
	check("shortcut locked",not g.underroot_route("lebellia_trade"))
	var before:Dictionary=g.flags.duplicate(true)
	var xp:int=g.player.xp
	visit("underroot_accord","rook")
	check("out of order denied",not g.deep_progress.done.has("rat_testimony"))
	visit("underroot_accord","marl")
	visit("underroot_accord","rook")
	check("two testimonies",g.deep_progress.done.size()==2)
	check("remote craft denied",not g.underroot_craft("accord_lantern"))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=R.CENTERS["underroot_accord"]+Vector3(0,0,0)
			g.world._follow(1.0)
			for i in 15:await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			check("capture",img.save_png(arg.trim_prefix("--capture="))==OK)
			print("DEEP_CAPTURE %s %d checks, %d failures" % [str(img.get_size()),checks,failures])
			await cleanup(main)
			quit(0 if failures==0 else 1)
			return
	await go("underroot_archive")
	visit("underroot_archive","machine")
	check("machine locked until lantern",not g.deep_progress.done.has("machine_record"))
	visit("underroot_archive","salvage")
	check("salvage",g.deep_progress.bag.brass_fragment==3)
	var combat_enabled:bool="--qa-underroot-deep-combat" in OS.get_cmdline_user_args()
	var deep:Array=g.enemies.filter(func(e):return e.has_meta("deep_foe"))
	check("archive combat gate",deep.size()==(1 if combat_enabled else 0))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--archive-capture="):
			g.player.global_position=R.CENTERS["underroot_archive"]+Vector3(4,0,0)
			g.world._follow(1.0)
			for i in 15:await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			check("archive capture",img.save_png(arg.trim_prefix("--archive-capture="))==OK)
			print("DEEP_ARCHIVE_CAPTURE %s %d checks, %d failures" % [str(img.get_size()),checks,failures])
			await cleanup(main)
			quit(0 if failures==0 else 1)
			return
	if combat_enabled:
		var e:Node=deep[0]
		g.player.global_position=e.global_position+Vector3(0,0,1.8)
		g.combat.cast(g.player,g.player.ability(0),e)
		await create_timer(.6).timeout
		check("actual class ability damages automaton",e.hp<e.max_hp)
		e.take_damage(1000.0,"none",g.player)
		check("actual automaton defeat",not e.alive and g.deep_progress.defeated.has("brass_revenant"))
		check("temporary spring coil",g.deep_progress.bag.spring_coil==3)
		check("repeat kill denied",not g.deep_progress.record_defeat("brass_revenant"))
	await go("underroot_lumenwater")
	deep=g.enemies.filter(func(e):return e.has_meta("deep_foe"))
	check("field combat gate",deep.size()==(5 if combat_enabled else 0))
	if combat_enabled:
		for e in deep:
			g.player.global_position=e.global_position+Vector3(0,0,1.5)
			e.take_damage(1000.0,"none",g.player)
			check("field foe defeated "+str(e.get_meta("deep_foe")),not e.alive)
		check("temporary undead materials",g.deep_progress.bag.get("bone_dust",0)==1 and g.deep_progress.bag.get("memory_thread",0)==1)
	visit("underroot_lumenwater","spring")
	check("gather once",g.deep_progress.bag.reed_fibre==3)
	visit("underroot_lumenwater","spring")
	check("no duplicate gather",g.deep_progress.bag.reed_fibre==3)
	await go("underroot_refuge")
	check("all deep enemies unloaded",g.enemies.filter(func(e):return e.has_meta("deep_foe")).is_empty())
	await go("underroot_hushbell")
	await go("underroot_accord")
	g.player.global_position=R.CENTERS["underroot_accord"]+C.SITES["underroot_accord"].forge.at
	check("actual workbench interact",g.underroot_interact())
	check("quest lantern crafted",g.deep_progress.bag.get("accord_lantern",0)==1 and g.deep_progress.done.has("lantern_craft"))
	check("actual workbench UI",g.hud.windows.mode=="underroot_workbench")
	var b:Button
	for n in g.hud.windows.find_children("*","Button",true,false):
		if n.text=="Craft Rootglass Sabre":b=n
	check("craft button",is_instance_valid(b) and not b.disabled)
	if is_instance_valid(b):b.pressed.emit()
	check("actual weapon craft",g.deep_progress.bag.get("rootglass_sabre",0)==1)
	check("weapon materials conserved",g.deep_progress.bag.rootglass==0 and g.deep_progress.bag.brass_fragment==2)
	check("repeat craft denied",not g.underroot_craft("rootglass_sabre"))
	g.hud.close_menus()
	await go("underroot_archive")
	check("no repeated automaton spawn",g.enemies.filter(func(e):return e.has_meta("deep_foe")).is_empty())
	visit("underroot_archive","machine")
	check("machine testimony",g.deep_progress.done.has("machine_record"))
	await go("underroot_accord")
	visit("underroot_accord","marl")
	check("six quests completed",g.deep_progress.done.size()==6)
	g.player.global_position=R.port("underroot_accord","trade")
	check("new shortcut to Lebellia",g.underroot_route("lebellia_trade") and g.player.global_position==R.TRADE_GATE)
	await physics_frame
	await physics_frame
	check("Lebellia stream",g.world.region_stream.current=="lebellia")
	var before_walk:Vector3=g.player.global_position
	g.player.forced_input=Vector2.RIGHT
	for i in 30:await physics_frame
	g.player.forced_input=Vector2.ZERO
	check("actual city endpoint walkable",g.player.global_position.distance_to(before_walk)>0.8)
	g.player.global_position=R.TRADE_GATE
	check("reciprocal alternate entry",g.underroot_interact() and R.at(g.player.global_position)=="underroot_accord")
	check("shortcut retains quest ledger",g.deep_progress.done.size()==6)
	check("main game economy unchanged",g.flags.bag==before.bag and g.flags.gear==before.gear and g.flags.coins==before.coins and g.player.xp==xp)
	check("saved safely",g.save_game())
	var saved:=Store.read(g.save_path)
	check("mainland checkpoint",saved.pos==[Lebellia.RETURN.x,Lebellia.RETURN.z])
	check("temporary content not saved",not saved.flags.has("deep_progress"))
	check("reload",g.load_game())
	check("temporary state cleared",g.deep_progress.done.is_empty() and g.deep_progress.bag.is_empty())
	print("DEEP_INTEGRATION: %d checks, %d failures" % [checks,failures])
	await cleanup(main)
	quit(0 if failures==0 else 1)
