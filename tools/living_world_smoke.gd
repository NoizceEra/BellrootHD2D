extends SceneTree
const Living:=preload("res://scripts/living_world.gd")
const Community:=preload("res://scripts/community.gd")
const Items:=preload("res://scripts/items.gd")
const Profiles:=preload("res://scripts/chorling_profiles.gd")
const Store:=preload("res://scripts/save_store.gd")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,msg:String)->bool:
	if not ok:
		push_error("LIVING_WORLD_FAIL: "+msg)
		quit(1)
	return ok
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not check(not scratch.is_empty() and DirAccess.dir_exists_absolute(scratch),"isolated saves"):return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=scratch.path_join("living_world.json")
	game.new_game("hammer")
	game.started=true
	var now:=Time.get_unix_time_from_system()
	var flags:Dictionary=game.flags
	flags.coins=1000
	flags.bag={"bark":100,"mist":100,"spark":100}
	if not check(not Living.can_deliver(flags,"orchard_marker",now),"restoration prerequisite"):return
	for site in Community.WORKS:
		flags.restored_sites.append(site)
		flags.community_tiers[site]=3
		var job:=Living.commission(flags,site,now)
		if site=="orchard_marker":
			game.player.global_position=game.town.npc_position(Community.WORKS[site].npc)
			var path:String=game.save_path
			game.save_path=scratch.path_join("missing/commission.json")
			var snapshot:Dictionary=flags.duplicate(true)
			if not check(not game.settlement_delivery(site) and game.flags==snapshot,"commission failure rolls back materials, coins and reputation"):return
			game.save_path=path
			flags=game.flags
			game.hud.windows.open("talk",Community.WORKS[site].npc)
			var delivery:Button
			for child in game.hud.windows.body.find_children("*","Button",true,false):
				if child.text=="Deliver settlement supplies":delivery=child
			if not check(delivery!=null and not delivery.disabled,"commission talk button"):return
			delivery.pressed.emit()
			if not check(Living.renown(flags,site)==3,"actual delivery action"):return
			# Reset only this synthetic fixture so the deterministic week tests start clean.
			flags.living_world.commissions.erase(site)
		var initial:int=Items.count(flags,job.item)
		var coins:int=flags.coins
		if not check(Living.deliver(flags,site,now) and Items.count(flags,job.item)==initial-job.count and flags.coins==coins+job.coins,"exact payment"):return
		if not check(not Living.deliver(flags,site,now) and not Living.deliver(flags,site,now-604800),"same week and rollback denied"):return
		if not check(Living.deliver(flags,site,now+604800),"next week"):return
		for i in range(2,5):
			if not check(Living.deliver(flags,site,now+604800*i),"earned reputation"):return
		if not check(Living.rank(flags,site)=="Steward" and not Living.deliver(flags,site,now+604800*5),"bounded reputation"):return
	if not check(Living.total_renown(flags)==75 and Living.merchant_discount(flags,"bramble")==15,"merchant tier"):return
	for id in Items.SHOPS.general:
		if not check(Living.price(flags,"bramble",id)>Items.sell_price(id),"no resale arbitrage"):return
	game.player.global_position=game.town.npc_position("bramble")
	var price:=Living.price(flags,"bramble","potion_red")
	var before:int=flags.coins
	if not check(game.town.buy("potion_red","bramble") and flags.coins==before-price,"discount transaction"):return
	if not check(not game.town.buy("w_hook0","bramble"),"vendor inventory gate"):return
	var trade_path:String=game.save_path
	game.save_path=scratch.path_join("missing/trade.json")
	var trade_before:Dictionary=flags.duplicate(true)
	if not check(not game.town.buy("potion_red","bramble") and flags==trade_before,"failed purchase rollback"):return
	if not check(not game.town.sell("potion_red") and flags==trade_before,"failed sale rollback"):return
	game.save_path=trade_path
	flags.chorlings=["mossbell"]
	flags.chorling_bond={"mossbell":29}
	flags.companion="mossbell"
	game.player.global_position=game.town.npc_position("reed-tamer")
	if not check(not game.evolve_chorling("mossbell"),"bond gate"):return
	flags.chorling_bond.mossbell=30
	var old:float=Profiles.bonus(flags,"hp")
	var prior:Dictionary=flags.duplicate(true)
	var path:String=game.save_path
	game.save_path=scratch.path_join("missing/failed.json")
	if not check(not game.evolve_chorling("mossbell") and game.flags==prior,"evolution failed save rollback"):return
	game.save_path=path
	flags=game.flags
	game.hud.windows.open("tamer","reed-tamer")
	game.hud.windows.selected="mossbell"
	game.hud.windows.redraw()
	var button:Button
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="Awaken companion":button=child
	if not check(button!=null and not button.disabled,"actual awakening button"):return
	button.pressed.emit()
	if not check(Living.evolved(flags,"mossbell") and is_equal_approx(Profiles.bonus(flags,"hp"),old*1.2),"enhanced passive"):return
	if not check(not game.evolve_chorling("mossbell"),"duplicate evolution rejected"):return
	if not check(game.save_game() and game.load_game() and Living.evolved(game.flags,"mossbell"),"save reload"):return
	var invalid:Dictionary=Store.read(game.save_path).duplicate(true)
	invalid.flags.living_world.evolved.append("mossbell")
	if not check(not Store.valid(invalid),"duplicate persisted evolution"):return
	game.hud.windows.open("journal","",5)
	var found:=false
	for label in game.hud.windows.body.find_children("*","Label",true,false):
		if "Living World Ledger" in label.text:found=true
	if not check(found,"collections tab"):return
	print("LIVING_WORLD_PASS: five seasonal settlements, rollover/clock rollback, capped reputation, trade, awakening, rollback, collections, reload")
	world.queue_free()
	await process_frame
	quit(0)
