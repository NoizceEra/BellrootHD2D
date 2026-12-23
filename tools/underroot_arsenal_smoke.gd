extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const A=preload("res://scripts/underroot/arsenal.gd")
const P=preload("res://scripts/underroot/attack_patterns.gd")
const L=preload("res://scripts/lebellia.gd")
const Progress=preload("res://scripts/underroot/deep_progress.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const Skills=preload("res://scripts/skills.gd")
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
	g.player.global_position=R.arrival(source,target)
	check("route "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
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
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	var ledger:=Progress.new()
	var kits:=["bellstaff","bow","blades","hammer","windhook"]
	for id in A.GEAR:
		check("catalog "+id,C.ITEMS.has(id) and C.RECIPES.has(id))
		for kit in kits:
			ledger.reset()
			check("unowned denied",not ledger.equip(id,kit))
			for mat in C.RECIPES[id]:ledger.bag[mat]=C.RECIPES[id][mat]
			check("actual craft "+id,ledger.craft(id))
			check("kit guard "+id+" "+kit,ledger.equip(id,kit)==A.compatible(id,kit))
			if A.compatible(id,kit):
				check("slot correct",ledger.active_gear(kit).get(A.GEAR[id].slot)==id)
				for stat in ["power","ward","haste","cost"]:
					check("bounded "+stat,absf(ledger.gear_bonus(kit,stat))<=.12)
				ledger.bag.erase(id)
				check("ownership revoked",ledger.active_gear(kit).is_empty())
			ledger.reset()
			check("reset",ledger.equipped.is_empty())
	var line:=P.spec("bonewatch")
	var disc:=P.spec("root_husk")
	var ring:=P.spec("brass_revenant")
	check("line hit",P.contains(line,Vector3.ZERO,Vector3.FORWARD,Vector3(0,0,2)))
	check("line dodge",not P.contains(line,Vector3.ZERO,Vector3.FORWARD,Vector3(1,0,0)))
	check("disc hit",P.contains(disc,Vector3.ZERO,Vector3.FORWARD,Vector3(1,0,0)))
	check("disc dodge",not P.contains(disc,Vector3.ZERO,Vector3.FORWARD,Vector3(2,0,0)))
	check("ring center safe",not P.contains(ring,Vector3.ZERO,Vector3.FORWARD,Vector3.ZERO))
	check("ring band hit",P.contains(ring,Vector3.ZERO,Vector3.FORWARD,Vector3(2,0,0)))
	check("ring outside safe",not P.contains(ring,Vector3.ZERO,Vector3.FORWARD,Vector3(4,0,0)))
	check("boss phase shapes",P.spec("vault_custodian",false).shape=="line" and P.spec("vault_custodian",true).shape=="ring")
	if R.enabled():
		g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("charter",g.accept_underroot_charter())
		check("entry",g.underroot_route(R.IDS[0]))
		await go("underroot_refuge")
		await go("underroot_hushbell")
		await go("underroot_accord")
		var centre:Vector3=R.CENTERS.underroot_accord
		g.player.global_position=centre+C.SITES.underroot_accord.forge.at
		g.deep_progress.done.lantern_craft=true
		var before:Dictionary=g.flags.duplicate(true)
		var weapons:={"bellstaff":"siltbound_staff","bow":"ratchet_bow","blades":"rootglass_sabre","hammer":"hollow_maul","windhook":"rootglass_hook"}
		for kit in kits:
			g.flags.gear={"weapon":"w_%s0" % Skills.KITS[kit].weapon,"armour":"a_%s0" % Skills.KITS[kit].armour}
			g.player.set_class(kit)
			g.deep_progress.equipped.clear()
			check("correct kit weapon",g.player.weapon()==Skills.KITS[kit].weapon)
			var power:float=g.player.power()
			var base:Image=g.player.frame_tex(0,0).get_image()
			var id:String=weapons[kit]
			for mat in C.RECIPES[id]:g.deep_progress.bag[mat]=C.RECIPES[id][mat]
			check("craft "+kit,g.underroot_craft(id))
			check("equip "+kit,g.underroot_equip(id))
			check("power increase "+kit,g.player.power()>power)
			check("visual "+kit,g.player.frame_tex(0,0).get_image().get_data()!=base.get_data())
			check("existing ability "+kit,not g.player.ability(0).is_empty())
			check("unequip "+kit,g.underroot_unequip("weapon"))
			check("restore "+kit,is_equal_approx(g.player.power(),power))
		# Test fixture uses the actual starting item IDs and restores the original gear.
		g.flags.gear=before.gear.duplicate(true)
		g.player.set_class("blades")
		var base_armor:Image=g.player.frame_tex(0,0).get_image()
		g.deep_progress.bag.veilcoat=1
		check("workbench actual open",g.underroot_interact() and g.hud.windows.mode=="underroot_workbench")
		var button:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Equip Veilweaver Coat":button=n
		check("real equip button",is_instance_valid(button) and not button.disabled)
		if is_instance_valid(button):button.pressed.emit()
		check("armor equipped",g.deep_progress.equipped.get("armor","")=="veilcoat")
		check("armor visual",g.player.frame_tex(0,0).get_image().get_data()!=base_armor.get_data())
		for id in C.RECIPES:check("item icon "+id,A.icon(id)!=null)
		g.hud.close_menus()
		check("normal economy untouched",g.flags.bag==before.bag and g.flags.gear==before.gear and g.flags.coins==before.coins)
		var equipped_power:float=g.player.power()
		g.player.global_position=centre
		check("remote equip denied",not g.underroot_equip("rootglass_sabre"))
		g.player.global_position=L.RETURN
		check("mainland gear inactive",not g.underroot_gear_active())
		g.player.global_position=centre+C.SITES.underroot_accord.forge.at
		g.deep_progress.equipped.clear()
		await go("underroot_archive")
		var foes:Array=g.enemies.filter(func(e):return e.get_meta("deep_foe","")=="brass_revenant")
		if "--qa-underroot-deep-combat" in OS.get_cmdline_user_args():
			check("real foe",foes.size()==1)
			if not foes.is_empty():
				var e:Node=foes[0]
				e.set_physics_process(false)
				var origin:Vector3=e.global_position
				for kit in kits:
					g.flags.gear={"weapon":"w_%s0" % Skills.KITS[kit].weapon,"armour":"a_%s0" % Skills.KITS[kit].armour}
					g.player.set_class(kit)
					g.deep_progress.equipped.clear()
					check("owned kit weapon",g.deep_progress.equip(weapons[kit],kit))
					g.player.global_position=origin+Vector3(0,0,1.5)
					e.hp=e.max_hp
					e.statuses.clear()
					g.combat.cast(g.player,g.player.ability(0),e)
					await create_timer(.65).timeout
					check("actual kit damage "+kit,e.hp<e.max_hp)
					e.global_position=origin
				# Every authored first/second advancement, with actual loadout and base casts.
				var paths=preload("res://scripts/paths.gd")
				var old_builds:Dictionary=g.player.builds.duplicate(true)
				var old_level:int=g.player.level
				var old_max:float=e.max_hp
				e.max_hp=100000.0
				var tested_paths:=0
				var matchup_count:=0
				var targets:Array=[e]
				# Isolated fixture opponents use the actual authored archetype bodies
				# and damage pipeline; only one is alive per trial.
				for foe_id in ["bonewatch","root_husk","sporeling","root_crawler","lantern_moth"]:
					var opponent:=preload("res://scripts/enemy.gd").new()
					opponent.game=g
					g.world.region_stream.live.underroot_archive.root.add_child(opponent)
					opponent.init_deep(foe_id,origin)
					opponent.set_physics_process(false)
					opponent.max_hp=100000.0
					opponent.alive=false
					opponent.collision_layer=0
					opponent.collision_mask=0
					g.enemies.append(opponent)
					targets.append(opponent)
				var prior_scale:=Engine.time_scale
				Engine.time_scale=3.0
				for kit in kits:
					for first in paths.LIST[kit]:
						var candidates:Array=[first]
						candidates.append_array(first.then)
						for row in candidates:
							var label:String=kit+"/"+row.id
							g.player.builds={}
							g.flags.gear={"weapon":"w_%s0" % Skills.KITS[kit].weapon,"armour":"a_%s0" % Skills.KITS[kit].armour}
							g.player.set_class(kit)
							g.deep_progress.equipped.clear()
							g.player.level=paths.LEVEL
							var build:Dictionary=g.player.build()
							check("first tier attributes "+label,Skills.add_attr(build,paths.LEVEL,first.attr,paths.NEED))
							check("first tier chosen "+label,paths.take(kit,build,paths.LEVEL,first.id))
							if row.id!=first.id:
								g.player.level=paths.LEVEL2
								check("second tier attributes "+label,Skills.add_attr(build,paths.LEVEL2,row.attr,maxi(0,paths.NEED2-Skills.attr(build,row.attr))))
								check("second tier chosen "+label,paths.take(kit,build,paths.LEVEL2,row.id))
							g.player.refresh_stats()
							g.player.mana=g.player.max_mana
							for granted in paths.skill_ids(kit,row.id):
								check("advancement art granted "+granted,granted in build.granted)
								check("advancement art equipped "+granted,Skills.equip(build,g.player.level,granted,4))
								var ability:Dictionary=g.player.ability(4)
								check("advancement art resolves "+granted,not ability.is_empty() and ability.has("kind") and ability.has("cost") and ability.has("cd"))
							for opponent in targets:
								for other in targets:other.alive=other==opponent
								g.player.global_position=origin+Vector3(0,0,1.5)
								opponent.global_position=origin
								opponent.hp=opponent.max_hp
								opponent.statuses.clear()
								g.combat.cast(g.player,g.player.ability(0),opponent)
								await create_timer(.65).timeout
								check("advanced calling damages actual foe "+label+"/"+str(opponent.get_meta("deep_foe")),opponent.hp<opponent.max_hp)
								matchup_count+=1
							tested_paths+=1
				Engine.time_scale=prior_scale
				for opponent in targets.slice(1):
					g.enemies.erase(opponent)
					opponent.queue_free()
				e.alive=true
				check("all 45 advancement branches",tested_paths==45)
				check("all 270 base damage matchups",matchup_count==270)
				g.player.builds=old_builds
				g.player.level=old_level
				e.max_hp=old_max
				g.deep_progress.equipped.clear()
				g.flags.gear=before.gear.duplicate(true)
				g.player.set_class("blades")
				g.player.refresh_stats()
				e.global_position=origin
				e.hp=e.max_hp
				e.statuses.clear()
				g.player.global_position=origin+Vector3(2,0,0)
				g.player.hp=g.player.max_hp
				g.player.since_hurt=0.0
				var hp:float=g.player.hp
				g.combat.deep_attack(e,origin,ring)
				await create_timer(1.45).timeout
				check("actual ring hits",g.player.hp<hp)
				g.player.global_position=origin
				g.player.hp=g.player.max_hp
				g.player.since_hurt=0.0
				hp=g.player.hp
				g.combat.deep_attack(e,origin,ring)
				await create_timer(1.45).timeout
				check("actual ring center safe",is_equal_approx(g.player.hp,hp))
				g.player.global_position=origin+Vector3(2,0,0)
				g.combat.deep_attack(e,origin,ring)
				e.alive=false
				await create_timer(1.45).timeout
				check("dead source canceled",is_equal_approx(g.player.hp,hp))
				e.queue_free()
				g.enemies.erase(e)
		var atlas:=Image.load_from_file(ProjectSettings.globalize_path("res://art/underroot/deep/custodian.png"))
		check("boss atlas dimensions",atlas.get_size()==Vector2i(1440,768))
		for i in 8:
			for j in 15:check("boss frame "+str(i)+"/"+str(j),atlas.get_region(Rect2i(j*96,i*96,96,96)).get_used_rect().has_area())
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture="):
				g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
				await go("underroot_annex")
				await go("underroot_vault")
				g.player.global_position=R.CENTERS.underroot_vault+Vector3(11,0,0)
				var boss:=preload("res://scripts/enemy.gd").new()
				boss.game=g
				g.world.region_stream.live.underroot_vault.root.add_child(boss)
				boss.init_deep("vault_custodian",g.player.global_position+Vector3(0,0,-3))
				boss.set_physics_process(false)
				g.world._follow(1.0)
				for i in 20:await process_frame
				await RenderingServer.frame_post_draw
				check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
	else:
		check("default equipment denied",not g.underroot_equip("rootglass_sabre") and not g.underroot_gear_active())
	print("ARSENAL_INTEGRATION %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
