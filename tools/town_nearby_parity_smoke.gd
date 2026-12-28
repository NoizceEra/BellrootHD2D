extends SceneTree
## Prior ordered full NPC scan oracle and actual whole-game/HUD prompt snapshots.
const Items=preload("res://scripts/items.gd")
const Town=preload("res://scripts/town.gd")
const Moments=preload("res://scripts/world_moments.gd")
var checks:=0
var failures:=0
var game:Node
var town:Node
var rows:Array=[]
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<=12:print("FAIL ",label)
func old_nearby()->String:
	var at:Vector3=game.player.global_position
	var best:=""
	var nearest:=Town.REACH*Town.REACH
	for id in Items.NPCS:
		if not Moments.marsh_npc_available(game.flags,id):continue
		var dist:=at.distance_squared_to(town.npc_position(id))
		if dist<nearest:
			nearest=dist;best=id
	return best
func old_prompt(id:String)->String:
	if id=="":return ""
	return "[E]  Read the notice board" if id=="board" else "[E]  Talk to %s"%Items.NPCS[id].name
func compare(label:String,snapshot:=false)->void:
	var want:=old_nearby()
	check(town.nearby()==want,label+" nearest")
	check(town.prompt()==old_prompt(want),label+" town prompt")
	if snapshot:
		var prompt:String=game.nearby_prompt()
		game.hud.refresh(0.0)
		rows.append({"label":label,"town":want,"game":prompt,"hud":game.hud.prompt.text,"visible":game.hud.prompt_panel.visible})
func _run()->void:
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world);await process_frame
	game=world.game;town=game.town
	# Real shipped Continue fixture copied into disposable save root by runner.
	game.save_path=OS.get_environment("BELLROOT_QA_EARNED_SAVE")
	if not game.load_game():push_error("Missing fixture");quit(2);return
	if world.arrival.locked():world.arrival.finish()
	game.hud.close_menus()
	var flags:Dictionary=game.flags.duplicate(true)
	var originals:Dictionary=town.sprites.duplicate()
	var original_positions:Dictionary={}
	for id in town.sprites:
		original_positions[id]=town.sprites[id].global_position
	# Fresh and unlocked quest-gated witness states; no sprite visibility
	# filtering (legacy availability is flag-based, not a render state).
	game.flags.chests=[]
	for id in Items.NPCS:
		var p:Vector3=town.npc_position(id)
		game.player.global_position=p
		compare("catalog locked "+id,true)
		for offset in [Vector3(Town.REACH-.0001,0,0),Vector3(Town.REACH,0,0),Vector3(Town.REACH+.0001,0,0),Vector3(0,Town.REACH-.0001,0),Vector3(-Town.REACH-.0001,0,0)]:
			game.player.global_position=p+offset
			compare("radius "+id)
	for region in Moments.TRAILS:
		for i in Moments.TRAILS[region].steps.size():
			game.flags.chests.append(Moments.clue_key(region,i))
	game.flags.chests.append(Moments.MARSH_REPLY_KEY)
	game.flags.chests.append(Moments.MARSH_CROSSING_KEY)
	for id in Items.NPCS:
		game.player.global_position=town.npc_position(id)
		compare("catalog unlocked "+id,true)
	# Same-frame mutation of two real actors, preserve first-in-catalogue
	# precedence on exact distance ties and strict full 3D reach.
	var keys:Array=Items.NPCS.keys()
	var a:String=keys[0];var b:String=keys[1]
	check(town.sprites.has(a) and town.sprites.has(b),"two real actors")
	var moved:=Vector3(876.0,3.5,876.0)
	game.player.global_position=moved
	town.sprites[a].global_position=moved+Vector3(1,0,0)
	town.sprites[b].global_position=moved+Vector3(-1,0,0)
	compare("live same-frame tie",true)
	check(town.nearby()==a,"catalogue tie first")
	town.sprites[a].global_position=moved+Vector3(0,2.2,0)
	compare("tie moves out vertically",true)
	check(town.nearby()==b,"other wins live")
	var vis:bool=town.sprites[b].visible
	town.sprites[b].visible=false
	compare("hidden live actor still selectable",true)
	check(town.nearby()==b,"visibility not selection predicate")
	town.sprites[b].visible=vis
	town.sprites.erase(b)
	game.player.global_position=Items.NPCS[b].at
	compare("missing sprite uses authored fallback",true)
	town.sprites[b]=originals[b]
	for id in [a,b]:town.sprites[id].global_position=original_positions[id]
	# Invalid but unavailable actor was never dereferenced in the old path.
	game.flags.chests=[]
	for id in ["nima","kell","lyra","fen","cinder","ashen","neri","venn","ilex","bram","orra","hesh"]:
		town.sprites[id]=null
		game.player.global_position=Items.NPCS[id].at
		compare("unavailable null actor "+id)
		town.sprites[id]=originals[id]
	# Query a gated resident then unlock without yielding a frame.
	game.player.global_position=town.npc_position("nima")
	compare("nima before gate",true)
	game.flags.chests.append(Moments.clue_key("silent_root",0))
	compare("nima after gate",true)
	# Deterministic scattering near and far; positions are intentionally
	# not snapped to a tile or region, including vertical offsets.
	var rng:=RandomNumberGenerator.new();rng.seed=13013
	for i in 1600:
		var id:String=keys[rng.randi_range(0,keys.size()-1)]
		game.player.global_position=town.npc_position(id)+Vector3(rng.randf_range(-4,4),rng.randf_range(-3,3),rng.randf_range(-4,4))
		compare("random "+str(i))
	game.flags=flags
	# An actual gatherable's interaction precedes a colocated resident.
	# Pick the first real unclaimed wood/silver location whose story
	# prompt does not mask the authored gather action.
	var tested_loot:=false
	for item in game.ITEMS:
		if item.type not in ["wood","silver"]:continue
		game.player.global_position=item.pos
		game.flags.taken.erase(item.id)
		if not game.nearby_prompt().begins_with("[E]  Gather"):continue
		var actor:Node3D=town.sprites[a]
		var old_pos:=actor.global_position
		actor.global_position=item.pos
		check(town.nearby()==a,"colocated real resident")
		compare("loot before resident",true)
		check(game.nearby_prompt().begins_with("[E]  Gather"),"gather wins")
		game.flags.taken.append(item.id)
		compare("gather claimed same frame",true)
		check(not game.nearby_prompt().begins_with("[E]  Gather"),"claim observed immediately")
		actor.global_position=old_pos
		tested_loot=true
		break
	check(tested_loot,"actual available gather tested")
	# Same live interaction text changes input glyph only, never selection.
	game.player.global_position=town.npc_position(a)
	var touch_before:bool=game.hud.touch.active
	var pad_before:bool=game.gamepad.pad_active
	game.hud.touch.active=false;game.gamepad.pad_active=false
	compare("keyboard prompt",true)
	var keyboard:String=game.nearby_prompt()
	check(keyboard.begins_with("[E]"),"keyboard actual action")
	game.gamepad.pad_active=true
	compare("pad prompt",true)
	check(game.nearby_prompt()==keyboard and game.hud.prompt.text.begins_with("(A)"),"same pad action")
	game.gamepad.pad_active=false;game.hud.touch.active=true
	compare("touch prompt",true)
	check(game.nearby_prompt()==keyboard and not game.hud.prompt.text.begins_with("[E]"),"same touch action")
	game.hud.touch.active=touch_before;game.gamepad.pad_active=pad_before
	game.player.global_position=Vector3(0,0,0)
	compare("restored field",true)
	# Menu blocking is a whole-prompt contract (not a Town selector change).
	game.hud.help_panel.show()
	compare("blocked help",true)
	game.hud.help_panel.hide()
	compare("help closes",true)
	print("TOWN_PROMPT_SNAPSHOT ",JSON.stringify(rows))
	print("TOWN_NEARBY_PARITY checks=%d failures=%d"%[checks,failures])
	world.queue_free();await process_frame
	quit(0 if failures==0 else 1)
