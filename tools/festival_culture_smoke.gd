extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/regional_festivals.gd")
const Daily=preload("res://scripts/town_daily_life.gd")
const Commons=preload("res://scripts/town_commons.gd")
const Courts=preload("res://scripts/town_domestic_courts.gd")
const Lite=preload("res://scripts/lite.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const R=preload("res://scripts/interiors.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("FESTIVAL_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.choose_class("bellstaff")
	game.ensure_gear()
	var seen:Dictionary={}
	for id in F.SHOWS:
		var host:Node3D=world
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on())
			world.add_child(host)
		elif id!="chimecross":world.region_stream.ensure(id)
		await physics_frame
		await physics_frame
		var g:Node3D=host.find_child("RegionalFestival_"+id,true,false)
		check(is_instance_valid(g),"integrated "+id)
		if g==null:continue
		check(g.actors.size()==2,"two performers "+id)
		check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no new colliders")
		check(g.find_children("*","Light3D",true,false).is_empty(),"no live lights")
		check(g.find_children("*","MeshInstance3D",true,false).size()<=23,"prop budget")
		var space=world.get_world_3d().direct_space_state
		for x in [-1.3,0,1.3]:
			for z in [-1.3,0,1.3]:
				for y in [.2,.7,1.2]:
					var query:=PhysicsPointQueryParameters3D.new()
					query.position=g.global_position+Vector3(x,y,z)
					query.collision_mask=1
					var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
					check(not blocked,"clear "+id+" "+str(query.position))
				if id=="cloudgrove":check(Cloud.walkable(g.global_position.x+x,g.global_position.z+z),"sky ground")
		var local:=Vector2(F.SHOWS[id][1],F.SHOWS[id][2])
		for row in Daily.SCENES[id]:
			check(local.distance_to(Vector2(row[4],row[5]))>2.6,"work clearance "+id)
		for row in Commons.PLACES[id]:
			check(local.distance_to(Vector2(row[3],row[4]))>2.8,"commons clearance "+id)
		check(local.distance_to(Vector2(Courts.COURTS[id][2],Courts.COURTS[id][3]))>3.0,"court clearance "+id)
		for row in R.LIST.values():check(row.door.distance_to(g.global_position)>2.7,"door clearance "+id)
		for a in g.actors:
			check(not seen.has(a.name),"unique costume")
			seen[a.name]=true
			# Lebellia performers wear the 800x640 capital_pixel atlas
			# (capital_species_3d.attach); other regions the 320x80 sheet.
			var want:=Vector2(800,640) if id=="lebellia" else Vector2(320,80)
			check(a.texture is AtlasTexture and a.texture.atlas!=null and a.texture.atlas.get_size()==want,"imported costume "+id)
		g.tick(2.0,false)
		for a in g.actors:check(absf(a.rotation.z)<=.056 and a.position.y>=.08 and a.position.y<=.151,"bounded dance")
		g.tick(2.0,true)
		for i in 2:
			# Lebellia reduced pose also comes from capital_pixel, not the
			# festival sheet frame.
			var tex=g.actors[i].texture
			var still:bool=(tex is AtlasTexture and tex.atlas!=null and tex.atlas.resource_path.begins_with("res://art/capital_pixel/")) if id=="lebellia" else tex==g.frames[i][0]
			check(g.actors[i].rotation.z==0 and still,"reduced motion "+id)
		for i in g.ornaments.size():check(g.ornaments[i].rotation.z==g.baseline[i],"reduced cloth")
		var key:String="festival_"+F.SHOWS[id][3]
		var music:AudioStream=game.sfx._regional_stream(key)
		check(music is AudioStreamOggVorbis and music.loop and absf(music.get_length()-16.0)<.05,"original loop "+id)
		game.player.global_position=g.global_position
		check(F.music_key(game)==key,"proximity music "+id)
		check(F.prompt(game).contains(F.SHOWS[id][0]),"festival prompt")
		var old:Dictionary=game.flags.duplicate(true)
		check(F.interact(game) and game.flags==old,"non-economic tradition")
		if id!="underroot":
			check(game.nearby_prompt().contains(F.SHOWS[id][0]),"actual game prompt")
			game.interact()
			check(game.flags==old,"actual game interaction")
		game.sfx.set_festival(key)
		check(game.sfx.pending_region==key,"music selection")
		game.sfx._process(1.0)
		game.sfx._process(1.0)
		check(game.sfx.region_key==key and game.sfx.music.stream is AudioStreamOggVorbis,"played festival stream")
		game.sfx.set_music(false)
		check(game.sfx.music.volume_db<=-79.0,"festival mute")
		game.sfx.set_music(true)
		game.sfx.set_finale_music(true)
		check(game.sfx.pending_region=="campaign_finale","finale priority")
		game.sfx.set_finale_music(false)
		game.sfx.set_festival("")
		check(game.sfx.pending_region==game.sfx.requested_region,"regional restoration")
		game.player.global_position=Vector3.ZERO
		check(F.music_key(game)=="","outside music radius")
		print("FESTIVAL_REGION ",id," performers=",g.actors.size()," meshes=",g.find_children("*","MeshInstance3D",true,false).size())
		if id=="underroot":host.queue_free()
		elif id!="chimecross":world.region_stream._discard(id)
		await process_frame
		if id!="chimecross":check(not is_instance_valid(g),"stream cleanup")
	check(seen.size()==10,"ten distinct outfits")
	print("FESTIVAL_CULTURE ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
