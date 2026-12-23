extends SceneTree
## Real loopback transport and isolated local save. No hosted account or existing character.
const Main:=preload("res://main.tscn")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Lite:=preload("res://scripts/lite.gd")
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func wait_for(predicate:Callable,seconds:float)->bool:
	var end:=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<end:
		if predicate.call():
			return true
		await create_timer(.05).timeout
	return predicate.call()
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("ren09.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.title_screen.visible=false
	game.hud.select_panel.visible=false
	game.hud.pause_menu.visible=false
	game.hud.close_menu_pages()
	paused=false
	var presence:Node=game.shared_presence
	presence.socket.close()
	presence._clear()
	presence.regional_suspended=false
	presence.retry_remaining=-1.0
	game.player.level=14
	game.player.refresh_stats()
	game.flags["willowmere_journey"]={"phase":3,"defeated":[],"sluices":["west","east"],"choice":"share","patrol":false,"patrols":0}
	game.flags.chorlings=["lilychime"]
	game.flags.companion="lilychime"
	game.dungeon._move(Fen.SHARED_DOCK)
	var root_group:Node3D=world.region_stream.live.willowmere_fen.root
	var local:Array=root_group.get_children().filter(func(e):return e.has_meta("fen_spawn"))
	check(local.size()==5 and presence._map_id()=="willowmere","Solo Fen default")
	var coins:int=game.flags.coins
	var xp:int=game.player.xp
	game.interact()
	check(presence.fen_requested,"Actual dock opt-in")
	var online:=await wait_for(func():return presence.fen_active() and is_instance_valid(presence.living_view) and presence.living_view.actors.size()==3 and presence.peers.size()>=1,12.0)
	check(online,"Live Fen handshake and ecology")
	if online:
		check(presence.dungeons_enabled and presence.companion_visual_enabled,"Negotiated features")
		check(presence.chorling_authority,"New shared companion protocol negotiated")
		var roster_ready:=await wait_for(func():return presence.shared_chorlings.get("roster",[]).size()==9,3.0)
		check(roster_ready,"Nine server roster entries")
		check(presence.shared_companion()=="" and game.flags.companion=="lilychime","Solo friend cannot auto-equip shared")
		game.hud.windows.open("companions")
		check(game.hud.windows.body.get_child_count()>10,"Shared roster menu renders")
		game.hud.windows.close()
		presence.equip_shared_chorling("lilychime")
		await create_timer(.2).timeout
		check(presence.shared_companion()=="","Unowned local companion rejected")
		presence.equip_shared_chorling("drizzlet")
		var equipped:=await wait_for(func():return presence.shared_companion()=="drizzlet",3.0)
		check(equipped and game.flags.companion=="lilychime","Starter equip stays separate")
		await create_timer(.2).timeout
		check(game.chorlings.drizzlet.visible and not game.chorlings.lilychime.visible,"Local view reflects server selection")
		check(game.command_chorling()==false or presence.shared_companion()=="drizzlet","Command respects selected friend")
		check(local.all(func(e):return not e.alive and not e.visible and not e in game.enemies),"Local enemies suspended while server owns ecology")
		check(presence.living_view.data.get("region","")=="willowmere_fen","Field notes regional state")
		check(presence.peers.values().any(func(a):return a.companion_id=="mossbell" and is_instance_valid(a.companion_sprite)),"Actual remote companion sprite")
		check(game.quest_info()[0]=="Shared Fen expedition","Shared quest objective")
		presence._apply_server_reward({"scope":"verified_character","source":"fen_wick","earned":{"xp":99,"coins":99},"receipt_id":"qa-only"})
		check(game.flags.coins==coins and game.player.xp==xp,"Shared reward never edits solo balance")
		check(not game.dungeon.enter("siltvault"),"Local dungeon blocked in shared mode")
		# No teleport to exit during live authority. Use the actual toggle to close socket.
		game.player.global_position=Fen.SHARED_DOCK
		game.interact()
		check(not presence.fen_requested and not presence.fen_active(),"Actual dock leaves shared mode")
		check(local.all(func(e):return e.alive and e.visible and e in game.enemies),"Solo enemies restored without duplicates")
	# Simulate old server redirect. It must never move the local player to Chimecross.
	presence.fen_requested=true
	presence.joined_map="willowmere_fen"
	game.player.global_position=Fen.SHARED_DOCK
	presence._receive({"type":"welcome","map":"chimecross","id":"legacy","features":[],"spawn":{"x":.6,"z":1.8}})
	check(not presence.connected and presence.regional_suspended and presence.unsupported_region=="willowmere_fen" and Fen.holds(game.player.global_position),"Old server fallback retains local position")
	presence.fen_requested=false
	presence.regional_suspended=false
	presence._clear()
	check(game.flags.willowmere_journey.phase==3 and game.flags.willowmere_journey.choice=="share","Solo chapter unchanged")
	check(game.save_game() and game.load_game() and game.flags.companion=="lilychime","Safe save/load")
	print("REN09_NATIVE failures=",failures)
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
