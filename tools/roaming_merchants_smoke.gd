extends SceneTree
const Main=preload("res://main.tscn")
const M=preload("res://scripts/hinterland_merchants.gd")
const D=preload("res://scripts/hinterland_data.gd")
const V=preload("res://scripts/wayside_voices.gd")
const S=preload("res://scripts/hinterland_sites.gd")
const I=preload("res://scripts/items.gd")
const Lite=preload("res://scripts/lite.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("MERCHANT_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var save_root:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if save_root.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=save_root.path_join("merchants.json")
	if FileAccess.file_exists(game.save_path):quit(2);return
	game.choose_class("bellstaff")
	game.ensure_gear()
	game.flags.coins=5000
	check(game.save_game(),"initial save")
	for id in M.ROUTES:
		var stream:String="willowmere_fen" if id=="willowmere" else id
		if id!="chimecross":world.region_stream.ensure(stream)
		await physics_frame
		await physics_frame
		var g:Node3D=world.find_child("HinterlandMerchant_"+id,true,false)
		check(is_instance_valid(g),"integrated "+id)
		if g==null:continue
		g.set_process(false)
		check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no collider")
		check(g.find_children("*","Light3D",true,false).is_empty(),"no lights")
		check(g.find_children("*","MeshInstance3D",true,false).size()<=18,"mesh budget")
		check(g.frames.size()==4 and g.actor.texture!=null,"resident art")
		check(g.stock_displays.size()==2 and g.stock_displays[0].size()==3 and g.stock_displays[1].size()==3,"bounded product displays")

		var rows:Array=D.HOME if id=="chimecross" else D.SKY if id=="cloudgrove" else D.FEN
		var foes:Array=D.HOME_FOES if id=="chimecross" else D.SKY_FOES if id=="cloudgrove" else D.FEN_FOES
		var space=world.get_world_3d().direct_space_state
		for n in 101:
			g.tick(float(n))
			var p:Vector3=g.global_position
			check(D.local_only(p) and D.local_only(g.actor.global_position),"local scope")
			for x in [-.8,0,.8]:
				for z in [-.6,.6,1.35]:
					var local:=Vector2(p.x+x-g.origin.x,p.z+z-g.origin.z)
					check(rows.any(func(row):return row[1].has_point(local)),"walkable bounds "+id)
					for y in [.25,.75,1.25]:
						var query:=PhysicsPointQueryParameters3D.new()
						query.position=p+Vector3(x,y,z)
						query.collision_mask=1
						var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
						check(not blocked,"route clearance "+id+" "+str(query.position))
			for row in foes:
				var at:Vector2=Vector2(row[1].x,row[1].z) if id=="chimecross" else Vector2(row[1],row[2])
				check(at.distance_to(Vector2(p.x-g.origin.x,p.z-g.origin.z))>4.5,"foe clearance "+id)
			for site in S.SITES.values():
				if site.region!=id:continue
				check(site.door.distance_to(p)>3.0,"door clearance "+id)
				check(site.habitat.distance_to(p)>2.5,"habitat clearance "+id)
		g.tick(0)
		check(g.stop_index==0,"first stop")
		var first:Vector3=g.position
		g.tick(35)
		check(g.stop_index==-1 and g.position.distance_to(first)>1.0,"movement")
		check(g.stock_displays[0].all(func(n):return not n.visible) and g.stock_displays[1].all(func(n):return not n.visible),"stock hidden in transit")
		var facing:int=g.travel_facing
		g.tick(85)
		check(posmod(facing+4,8)==g.travel_facing,"directional return trip")
		g.tick(35)

		game.dungeon._move(g.actor.global_position)
		check(M.nearby(game)==null,"no trading en route")
		g.tick(50)
		check(g.stop_index==1 and g.position.distance_to(first)>1.0,"second stop")
		g.tick(100)
		check(g.stop_index==0 and g.position==first,"cycle")
		for s in 2:
			g.tick(0 if s==0 else 50)
			game.dungeon._move(g.actor.global_position)
			check(M.nearby(game)==g,"merchant proximity "+id)
			check(game.nearby_prompt().contains("Buy"),"native prompt "+id)
			var product:=M.product(id,s)
			var price:=M.price(id,s)
			var count:=I.count(game.flags,product)
			var coins:int=game.flags.coins
			var prior:Dictionary=game.flags.duplicate(true)
			var path:String=game.save_path
			game.save_path=save_root.path_join("absent/subdir/bad.json")
			game.interact()
			check(game.flags==prior,"purchase rollback")
			game.save_path=path
			game.flags.coins=0
			game.interact()
			check(game.flags.coins==0 and M.used(game.flags,id,s)==0,"insufficient funds")
			game.flags.coins=coins
			game.shared_presence.connecting=true
			check(M.interact(game) and game.flags==prior,"shared guard")
			game.shared_presence.connecting=false
			check(g.stock_displays[s].all(func(n):return n.visible and n.get_meta("caravan_product")==product),"actual stock before purchase")
			for j in M.LIMIT:
				game.interact()
				check(g.stock_displays[s].filter(func(n):return n.visible).size()==M.LIMIT-j-1,"display follows committed purchase")

			check(I.count(game.flags,product)==count+M.LIMIT and game.flags.coins==coins-M.LIMIT*price,"transaction")
			game.interact()
			check(M.used(game.flags,id,s)==M.LIMIT and game.flags.coins==coins-M.LIMIT*price,"sold out")
		print("MERCHANT_REGION ",id," meshes=",g.find_children("*","MeshInstance3D",true,false).size())
		if id!="chimecross":
			world.region_stream._discard(stream)
			await process_frame
			check(not is_instance_valid(g),"stream cleanup")
	check(game.save_game(),"final save")
	var earned:Dictionary=game.flags.duplicate(true)
	check(game.load_game(),"reload")
	check(game.flags.coins==earned.coins and game.flags.bag==earned.bag,"saved coins and bag")
	for id in M.ROUTES:
		for s in 2:check(M.used(game.flags,id,s)==M.LIMIT,"saved stock")
	game.player.global_position=Vector3.ZERO
	check(M.nearby(game)==null and not M.interact(game),"remote guard")
	print("ROAMING_MERCHANTS ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
