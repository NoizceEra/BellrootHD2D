extends SceneTree
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const O=preload("res://scripts/lebellia_outskirts.gd")
const A=preload("res://scripts/lebellia_landmarks.gd")
const Lite=preload("res://scripts/lite.gd")
const Save=preload("res://scripts/save_store.gd")
var passed:=0
var failed:=0
func check(ok:bool,msg:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("CAPITAL_EXPANSION_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	var path:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if path.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game=world.game
	game.save_path=path.path_join("expansion.json")
	if FileAccess.file_exists(game.save_path):quit(2);return
	game.new_game("hammer")
	game.started=true
	game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.dungeon._move(L.ARRIVAL)
	await physics_frame
	await physics_frame
	# Every arrival plays a skippable film that holds prompts and interaction.
	for frame in 5:
		if world.arrival.mode=="capital":break
		await process_frame
	check(world.arrival.mode=="capital" and game.input_locked() and game.nearby_prompt()=="","Arrival film holds interaction")
	world.arrival.skip.pressed.emit()
	check(not game.input_locked(),"Skip releases interaction")
	var group:Node3D=world.region_stream.live.lebellia.root
	var tree:Node3D=group.find_child("LebelliaHeartroot",true,false)
	check(tree!=null and tree.scale==Vector3(.64,1.85,.64),"enlarged tree")
	var roots:Node3D=group.find_child("CapitalLivingRoots",true,false)
	check(roots!=null,"root scene")
	if roots!=null:
		check(roots.find_children("*","CollisionObject3D",true,false).is_empty(),"cosmetic roots")
		var n:MeshInstance3D=roots.get_node_or_null("HighRoots")
		check(n!=null and n.get_aabb().position.y>=5.0,"joined overhead clearance")
		check(roots.has_node("RootInlays") and roots.has_node("FacadeVines"),"joined inlays and vines")
		check(int(roots.get_meta("high_root_count"))==8 and int(roots.get_meta("inlay_count"))==8,"eight roots and inlays")
		check(roots.find_children("*","MeshInstance3D",true,false).size()==3,"living roots joined to 3 meshes")
		# Profile-exact vine/leaf counts, derived from the layout so a
		# wrong-profile run cannot pass: full = every building, both
		# sides, 6 leaves/vine; Lite = one side, 3 leaves/vine;
		# capital_compact (Lite + web/--qa-mobile-capital) also skips
		# every even-indexed building (lebellia_landmarks.gd).
		var buildings:int=L.layout().buildings.size()
		var vine_buildings:int=(buildings+1)/2 if Lite.capital_compact() else buildings
		var expected_vines:int=vine_buildings*(1 if Lite.on() else 2)
		check(int(roots.get_meta("vine_count"))==expected_vines,"vine count across facades for profile")
		check(int(roots.get_meta("leaf_instances"))==expected_vines*(3 if Lite.on() else 6),"batched leaf count for profile")
		check(not Lite.capital_compact() or Lite.on(),"capital_compact implies Lite")
		check(is_equal_approx(root.get_viewport().scaling_3d_scale,0.55 if Lite.capital_compact() else 0.7 if Lite.on() else 1.0),"viewport scale matches profile")
		check(roots.find_children("*","MultiMeshInstance3D",true,false).size()<=36,"spatial batch budget")
		print("CAPITAL_ROOT_MESHES ",roots.find_children("*","MeshInstance3D",true,false).size()," leaf_batches=",roots.find_children("*","MultiMeshInstance3D",true,false).size()," leaf_instances=",roots.get_meta("leaf_instances"))
	for id in A.LANDMARKS:
		var b:Node3D=group.find_child("Landmark_"+id,true,false)
		check(b!=null,"unique landmark "+id)
	# Authored geometry probe: in-world pieces join away into
	# kit-landmark cells (#615), so descendant count under the
	# holder is the unjoined remainder, not the authored count.
	# Stamping meta on holder/pieces would block the join.
	for bld in L.layout().buildings:
		if not A.landmark(bld):continue
		var probe:=Node3D.new()
		A.roof(probe,bld,StandardMaterial3D.new(),StandardMaterial3D.new(),StandardMaterial3D.new())
		check(probe.find_children("*","MeshInstance3D",true,false).size()>=3,"geometry "+str(bld.district))
		probe.free()
	check(group.find_child("CapitalOutskirtsGate",true,false)!=null,"city gate")
	var space=world.get_world_3d().direct_space_state
	for x in [-.6,0,.6]:
		for z in [-.6,0,.6]:
			var query:=PhysicsPointQueryParameters3D.new()
			query.position=O.CAPITAL_GATE+Vector3(x,.7,z);query.collision_mask=1
			check(not space.intersect_point(query).any(func(h):return h.collider is StaticBody3D),"capital gate clearance")
	game.dungeon._move(O.CAPITAL_GATE)
	check(game.nearby_prompt().contains("Heartroot Walk"),"actual capital prompt")
	# Failed save rolls back travel and scene residency.
	var old_save:String=game.save_path
	game.save_path=path.path_join("absent/subdir/invalid.json")
	game.interact()
	check(game.player.global_position==O.CAPITAL_GATE and world.region_stream.live.has("lebellia"),"failed travel rollback")
	game.save_path=old_save
	game.interact()
	for i in O.IDS.size():
		var id:String=O.IDS[i]
		check(O.at(game.player.global_position)==id,"arrival "+id)
		check(world.region_stream.live.size()==1 and world.region_stream.live.has(id),"stream residency "+id)
		check(game.shared_presence._map_id()=="","no shared map "+id)
		check(game.zone_at(game.player.global_position)==O.name_of(id),"zone name")
		var region:Node3D=world.region_stream.live[id].root
		var scene:Node3D=region.find_child("Outskirts_"+id,true,false)
		check(scene!=null and scene.find_child("UniqueHall",true,false)!=null,"hall "+id)
		var actor:Sprite3D=scene.find_child("OutskirtsCitizen",true,false)
		check(actor!=null and actor.texture.get_size()==Vector2(80,80),"citizen garment")
		await physics_frame
		await physics_frame
		var c:Vector3=O.LAYOUT[id].centre
		# Main street and arrivals clear; boundary and building solid.
		for x in range(-21,22):
			for z in [-1.0,0.0,1.0]:
				var query:=PhysicsPointQueryParameters3D.new()
				query.position=c+Vector3(x,.7,z);query.collision_mask=1
				check(not space.intersect_point(query).any(func(h):return h.collider is StaticBody3D),"walkable lane "+id)
		for v in [Vector3(-23.8,.7,0),Vector3(23.8,.7,0),Vector3(0,.7,-17.8),Vector3(0,.7,17.8),Vector3(0,.7,-10)]:
			var query:=PhysicsPointQueryParameters3D.new()
			query.position=c+v;query.collision_mask=1
			check(space.intersect_point(query).any(func(h):return h.collider is StaticBody3D),"solid boundary/hall "+id)
		var community=load("res://scripts/lebellia_ring_community.gd")
		var residents=scene.find_child("CrownlandCommunity",true,false)
		check(residents!=null and residents.get_child_count()==2,"community "+id)
		for k in 2:
			var at:Vector3=community.spot(c,k)
			var point:=PhysicsPointQueryParameters3D.new()
			point.position=at+Vector3.UP*.7;point.collision_mask=1
			check(not space.intersect_point(point).any(func(h):return h.collider is StaticBody3D),"resident clearance")
			game.dungeon._move(at)
			check(game.nearby_prompt().contains(community.PEOPLE[id][k][0]),"resident dialogue")
			# First talk records the resident's oral history
			# (#374): testimonies grows by exactly their voice
			# id, nothing else in flags moves.
			var before:Dictionary=game.flags.duplicate(true)
			game.interact()
			var expected:Dictionary=before.duplicate(true)
			expected.testimonies.append(preload("res://scripts/ring_resident_depth.gd").voice_for(id+":"+str(k)))
			check(game.flags==expected,"resident first-talk testimony "+id)
		game.dungeon._move(O.citizen(id))
		check(game.nearby_prompt().contains(O.LAYOUT[id].person),"citizen dialogue prompt")
		var old:Dictionary=game.flags.duplicate(true)
		game.interact()
		check(game.flags==old,"read-only conversation")
		check(game.save_game(),"save in extension")
		var saved:Dictionary=Save.read(game.save_path)
		check(Vector2(saved.pos[0],saved.pos[1])==Vector2(L.RETURN.x,L.RETURN.z),"legacy recovery")
		print("OUTSKIRTS ",id," props=",scene.find_children("*","MeshInstance3D",true,false).size())
		if i<O.IDS.size()-1:
			game.dungeon._move(O.gate(id,1))
			check(game.nearby_prompt().contains(O.name_of(O.IDS[i+1])),"onward prompt")
			game.interact()
	# Return all the way through the three regions.
	for i in range(O.IDS.size()-1,-1,-1):
		var id:String=O.IDS[i]
		game.dungeon._move(O.gate(id,-1))
		check(not O.target(game.player.global_position).is_empty(),"return gate "+id)
		game.interact()
		check(L.holds(game.player.global_position) if i==0 else O.at(game.player.global_position)==O.IDS[i-1],"return traversal")
	check(world.region_stream.live.size()==1 and world.region_stream.live.has("lebellia"),"back to capital")
	check(game.load_game() and game.player.global_position==L.RETURN,"load safe recovery")
	print("CAPITAL_EXPANSION ",passed," passed; ",failed," failures; lite=",Lite.on()," compact=",Lite.capital_compact())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
