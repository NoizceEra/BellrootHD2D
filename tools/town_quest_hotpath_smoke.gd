extends SceneTree
## Independent frozen pre-W22 scan and marker behavior. Test-only flags exercise
## catalogue permutations in a fake town; actual title/start/save/Continue is
## a separate stock world in an empty isolated profile.
const Town = preload("res://scripts/town.gd")
const Items = preload("res://scripts/items.gd")
const WorldMoments = preload("res://scripts/world_moments.gd")
const M24 = preload("res://scripts/m24_finale.gd")
const Chain = preload("res://scripts/story_chain.gd")
const Weather = preload("res://scripts/weather.gd")
class FlagsOnly extends Node:
	var flags: Dictionary = {}
var checks := 0
var failures := 0
var digest := HashingContext.new()

func check(ok: bool, msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10: push_error("TOWN_QUEST_FAIL "+msg)

func reference_quest(flags:Dictionary,npc:String)->String:
	if npc=="board":return "bounty"
	if npc=="ilex" and WorldMoments.clue_count(flags,"amber")<3:return ""
	if npc=="neri" and WorldMoments.clue_count(flags,"glasswater")<3:return ""
	if npc=="cinder" and WorldMoments.clue_count(flags,"emberdeep")<3:return ""
	if npc=="lyra" and WorldMoments.clue_count(flags,"starfall")<3:return ""
	if npc=="nima" and WorldMoments.clue_count(flags,"silent_root")<3:return ""
	for q in Items.QUESTS:
		if str(q).begins_with("m24_") and not M24.unlocked(flags):continue
		if Items.QUESTS[q].giver==npc and not flags.quests.get(q,{}).get("done",false) and Items.QUESTS[q].get("after",[]).all(func(p):return flags.quests.get(p,{}).get("done",false)):
			return q
	return ""

func reference_marker(flags:Dictionary,npc:String)->String:
	var q:=reference_quest(flags,npc)
	if q=="":return ""
	if not flags.quests.has(q):return "!"
	var d:Dictionary=Items.BOUNTIES[int(flags.bounty)%Items.BOUNTIES.size()] if q=="bounty" else Items.QUESTS[q]
	var n:=mini(Items.count(flags,d.target),d.count) if d.kind=="bring" else mini(int(flags.quests[q].get("n",0)),d.count)
	return "?" if not flags.quests[q].done and n>=d.count else ""

func flags_at(clues:int=3,unlocked:bool=true)->Dictionary:
	var f:Dictionary={"quests":{},"bag":{},"chests":[],"bounty":0,"done":unlocked,"chorus":unlocked}
	for region in ["amber","glasswater","emberdeep","starfall","silent_root"]:
		for i in clues:f.chests.append(WorldMoments.clue_key(region,i))
	return f

func pair(t:Node,npc:String,detail:String)->void:
	var q:String=t.quest_of(npc)
	var m:String=t.marker(npc)
	var flags:Dictionary=t.game.flags
	check(q==reference_quest(flags,npc),detail+" quest "+npc)
	check(m==reference_marker(flags,npc),detail+" marker "+npc)
	digest.update((npc+"|"+q+"|"+m+"\n").to_utf8_buffer())

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var mock:=FlagsOnly.new()
	var t:Node=Town.new()
	t.game=mock
	var ids:Array=Items.NPCS.keys()
	for q in Items.QUESTS:
		var giver:String=Items.QUESTS[q].giver
		if giver not in ids:ids.append(giver)
	ids.append("not-a-giver")
	var cases:=0
	for clues in [0,1,2,3]:
		for unlocked in [false,true]:
			mock.flags=flags_at(clues,unlocked)
			for npc in ids:pair(t,npc,"clues+unlock")
			cases+=ids.size()
	for state in ["active", "done","ready"]:
		mock.flags=flags_at()
		for q in Items.QUESTS:
			var spec:Dictionary=Items.QUESTS[q]
			mock.flags.quests[q]={"done":state=="done","n":int(spec.count) if state=="ready" else 0}
			if state=="ready" and spec.kind=="bring":mock.flags.bag[spec.target]=maxi(int(mock.flags.bag.get(spec.target,0)),int(spec.count))
		for npc in ids:pair(t,npc,state)
		cases+=ids.size()
	# Exercise every authored quest's position in its giver's ordered chain,
	# with live prereq, accepted, in-progress, ready and completed transitions.
	# Mutate the same dictionary, not the catalogue, to detect stale indexing.
	mock.flags=flags_at()
	for q in Items.QUESTS:
		var spec:Dictionary=Items.QUESTS[q]
		var giver:String=spec.giver
		for dep in spec.get("after",[]):mock.flags.quests[dep]={"done":true,"n":0}
		pair(t,giver,"ordered "+q)
		mock.flags.quests[q]={"done":false,"n":0}
		pair(t,giver,"accepted "+q)
		mock.flags.quests[q].n=int(spec.count)
		if spec.kind=="bring":mock.flags.bag[spec.target]=int(spec.count)
		pair(t,giver,"ready "+q)
		mock.flags.quests[q].done=true
		pair(t,giver,"complete "+q)
		cases+=4
		for dep in spec.get("after",[]):
			mock.flags.quests[dep].done=false
			pair(t,giver,"blocked "+q)
			mock.flags.quests[dep].done=true
			cases+=1
	# Board is a separate dynamic bounty, including completion and rollover.
	for b in Items.BOUNTIES.size():
		mock.flags=flags_at()
		mock.flags.bounty=b
		pair(t,"board","bounty")
		mock.flags.quests.bounty={"done":false,"n":int(Items.BOUNTIES[b].count)}
		pair(t,"board","bounty ready")
		mock.flags.quests.bounty.done=true
		pair(t,"board","bounty done")
		cases+=3
	print("TOWN_QUEST_PARITY quests=",Items.QUESTS.size()," npcs=",ids.size()," cases=",cases," checks=",checks," digest=",digest.finish().hex_encode())
	# Same-process alternating old frozen scan vs live town API. Visible marker
	# frame queried the catalogue twice; candidate resolves once and uses its q.
	# Broad roster plus actual starter-neighborhood marker givers, no FPS claim.
	mock.flags=flags_at()
	var bench:Array=ids.duplicate()
	for npc in Items.NPCS:
		var row:Dictionary=Items.NPCS[npc]
		if row.at.distance_squared_to(Vector3(0,0,0))<256.0:
			for i in 12:bench.append(npc)
	var reference_times:Array[int]=[]
	var candidate_times:Array[int]=[]
	var sums:Array[int]=[]
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var count:=0
			var start:=Time.get_ticks_usec()
			for rep in 20:
				for npc in bench:
					var q:String
					var m:String
					if old:
						m=reference_marker(mock.flags,npc)
						q=reference_quest(mock.flags,npc)
					elif t.has_method("_marker_for_quest"):
						q=t.quest_of(npc)
						m=t._marker_for_quest(q)
					else:
						m=t.marker(npc)
						q=t.quest_of(npc)
					count+=q.length()+m.length()+int(q in Chain.MAIN_QUESTS)
			var elapsed:=Time.get_ticks_usec()-start
			if old:reference_times.append(elapsed)
			else:candidate_times.append(elapsed)
			sums.append(count)
	for count in sums:check(count==sums[0],"timed marker checksum")
	reference_times.sort()
	candidate_times.sort()
	print("TOWN_QUEST_TIMING marker_pairs=",bench.size()*20," reference_us=",JSON.stringify(reference_times)," actual_us=",JSON.stringify(candidate_times)," median_reference_us=",reference_times[2]," median_actual_us=",candidate_times[2])
	t.free()
	mock.free()
	# Ordinary actual title/creation/Continue. Never copy model flags into save.
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","TownQA")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(g.save_game(),"starter save")
	var save_hash:=FileAccess.get_sha256(g.save_path)
	check(g.load_game() and FileAccess.get_sha256(g.save_path)==save_hash,"starter Continue")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	for i in 5:await process_frame
	check(not g.input_locked() and not g.chat_typing(),"unlocked starter movement")
	var before:Vector3=g.player.global_position
	var initial_flags:Dictionary=g.flags.duplicate(true)
	var initial_hp:float=g.player.hp
	var initial_zone:=Weather.zone_at(before)
	var count_visible:=0
	for npc in g.town.sprites:
		var actor:Sprite3D=g.town.sprites[npc]
		if actor.global_position.distance_squared_to(before)<256.0 and WorldMoments.marsh_npc_available(g.flags,npc):
			var label:Label3D=g.town.marks[npc]
			var expected:=reference_marker(g.flags,npc)
			check(label.text==expected and label.visible==(expected!=""),"live starter label "+npc)
			var color:=Color("ffd84a") if reference_quest(g.flags,npc) in Chain.MAIN_QUESTS else Color("c4ecc0")
			check(label.modulate==color,"live starter color "+npc)
			count_visible+=1
	check(count_visible>0,"real nearby actor markers")
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"actual touch movement")
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("TOWN_QUEST_ENTRY nearby_actor_marks=",count_visible," moved_m=",after.distance_to(before)," zone=",initial_zone)
	world.queue_free()
	await process_frame
	print("TOWN_QUEST_RESULT checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
