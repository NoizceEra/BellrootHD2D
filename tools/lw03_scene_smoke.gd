extends SceneTree
const Main:=preload("res://main.tscn")
const LW:=preload("res://scripts/living_world.gd")
const Lite:=preload("res://scripts/lite.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("lw03-scene.json")
	game.new_game("hammer")
	game.started=true
	game.hud.close_menus()
	if game.world.arrival.locked():game.world.arrival.finish()
	game.flags.inspected_sites.append("orchard_marker")
	var anchor:=LW.secret_anchor("garden_bell")
	game.player.global_position=anchor+Vector3(8,0,0)
	check(not game.secret_available("garden_bell"),"Remote answer denied")
	game.player.global_position=anchor
	check(game.secret_available("garden_bell"),"At inspected landmark")
	var prior:Dictionary=game.flags.duplicate(true)
	var path:String=game.save_path
	var blocker:=FileAccess.open(qa.path_join("lw03-blocker"),FileAccess.WRITE)
	blocker.store_string("not a directory")
	blocker.close()
	game.save_path=qa.path_join("lw03-blocker/save.json")
	check(not game.answer_secret("garden_bell","rest") and game.flags==prior,"Failed save rolls discovery back")
	game.save_path=path
	game.hud.windows.open("journal","",5)
	var answer:Button=null
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="A season of rest":answer=child
	check(answer!=null and not answer.disabled,"Journal has usable riddle answer")
	if answer!=null and not answer.disabled:answer.pressed.emit()
	check(LW.secret_solved(game.flags,"garden_bell"),"Journal button records correct answer")
	check(game.save_game() and game.load_game() and LW.secret_solved(game.flags,"garden_bell"),"Discovery reloads")
	game.hud.windows.close()
	var presence:Node=game.shared_presence
	presence.joined_map=presence._map_id()
	presence.connected=true
	presence.server_input_mode=true
	presence.awaiting_character=false
	presence.chorling_authority=true
	presence.chorling_forms_enabled=true
	var local_before:Dictionary=game.flags.duplicate(true)
	var state:Dictionary={"ready":true,"scope":"verified_character","active":"mossbell","roster":[{"id":"mossbell","name":"Mossmend","owned":true,"mastery":2,"effect":"mend","cost":12,"cooldown_ms":10000,"awakening_preview":{"name":"Bloomkeeper","available":true,"selected":true}}]}
	presence._shared_chorling_state(state)
	check(presence.shared_chorling_awakened("mossbell") and not presence.shared_chorling_awakened("lilychime"),"Verified selected form projects only active entitlement")
	game.hud.windows.open("companions")
	var revert:Button=null
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="Return to classic":revert=child
	check(revert!=null and not revert.disabled,"Shared form has reversible selection UI")
	presence.chorling_forms_enabled=false
	game.hud.windows.redraw()
	check(not presence.shared_chorling_awakened("mossbell"),"Legacy feature flag disables cosmetic form")
	check(game.flags==local_before,"Shared state never changes local save")
	game.hud.windows.close()
	presence.shared_collection={"scope":"verified_character","ready":true,"gear":[{"id":"w_hammer1","name":"Root Maul","kind":"weapon"}],"companions":[{"id":"mossbell","name":"Mossbell","kind":"companion"}]}
	game.hud.windows.open("journal","",5)
	var filter_box:LineEdit=null
	for child in game.hud.windows.body.find_children("*","LineEdit",true,false):
		if child.placeholder_text=="Filter owned gear or companions":filter_box=child
	check(filter_box!=null,"Shared collection filter exists")
	if filter_box!=null:
		filter_box.text="moss"
		filter_box.text_changed.emit("moss")
		var result_found:=false
		var maul_visible:=false
		for child in game.hud.windows.body.find_children("*","Label",true,false):
			if child.text=="1 matching owned entries":result_found=true
			if child.text=="Root Maul | Weapon":maul_visible=true
		check(result_found and not maul_visible,"Collection filter uses owned entries only")
	game.hud.windows.close()
	var view:Node=load("res://scripts/world_living_view.gd").new()
	root.add_child(view)
	var now:=100000
	var packet:Dictionary={"name":"Chimecross","event":"Lantern-Mending Circle","phase":"active","sites":[],"field_guide":{"period":"day","weather":"clear","calendar":{"server_ms":now,"festival":{"name":"Seedwake Lanterns","focus":"Restoration","faction":"lantern_concord","end_ms":now+86400000,"next_name":"Highbough Gathering"},"caravan":{"from":"chimecross","to":"reedmarsh","boarding":true,"departure_ms":now+60000,"arrival_ms":now+120000}}}}
	view.apply_world(packet)
	check(view.calendar_button.visible,"Calendar appears on supported field notes")
	view._show_calendar()
	check("Seedwake Lanterns" in view.guide_dialog.dialog_text and "Lantern Caravan" in view.guide_dialog.dialog_text,"Calendar renders festival and route")
	view.guide_dialog.hide()
	packet.erase("field_guide")
	view.apply_world(packet)
	check(not view.calendar_button.visible,"Older server hides calendar")
	view.queue_free()
	var old_market:Node=load("res://scripts/world_economy_ui.gd").new()
	root.add_child(old_market)
	check(old_market.tabs.item_count==4,"Legacy economy has no marketplace")
	old_market.queue_free()
	var market:Node=load("res://scripts/world_economy_ui.gd").new()
	market.marketplace_enabled=true
	root.add_child(market)
	check(market.tabs.item_count==5,"Negotiated marketplace tab exists")
	market.tabs.select(4)
	market._render()
	var packets:Array[Dictionary]=[]
	market.requested.connect(func(p:Dictionary):packets.append(p))
	market._market_send("market_create",{"item_id":"root_fibre","quantity":3,"unit_price":7},true)
	check(packets.size()==1 and not market.market_pending.is_empty(),"Create emits one pending escrow request")
	market._market_send("market_create",{"item_id":"iron_bloom","quantity":1,"unit_price":1},true)
	check(packets.size()==1,"Pending write blocks new listing")
	var retry:Button=null
	for child in market.body.find_children("*","Button",true,false):
		if child.text=="Retry same request":retry=child
	if retry!=null:retry.pressed.emit()
	check(packets.size()==2 and packets[0]==packets[1],"Retry uses identical immutable request")
	var nonce:String=str(packets[0].get("request_id",""))
	market.market_error({"code":"market_storage_unavailable","request_id":nonce})
	check(not market.market_pending.is_empty(),"Uncertain storage error preserves pending receipt")
	market.market_result({"action":"market_create","request_id":nonce,"result":{"status":"open"}})
	check(market.market_pending.is_empty(),"Matching server receipt clears pending")
	market.queue_free()
	presence._clear()
	check(presence.shared_collection.is_empty(),"Disconnect clears private collection")
	game.hud.windows.close()
	print("LW03_SCENE_SMOKE checks=",checks," failures=",failures)
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
