extends SceneTree
## Real Godot transport to the existing world server, using an isolated QA profile.
const Main=preload("res://main.tscn")
const Routes=preload("res://scripts/underroot/routes.gd")
const Visual=preload("res://scripts/online_visual.gd")
var main:Node
var game:Node
var actors:Dictionary={}
var local_revision:=-1
var local_region:=""
var local_instance:=""
var checks:=0
var failures:=0
var ws:=WebSocketPeer.new()
var queued:Array[Dictionary]=[]
func _initialize()->void:call_deferred("_run")
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func send(msg:Dictionary)->void:
	ws.send_text(JSON.stringify(msg))
func receive(kind:String,action:="")->Dictionary:
	var end:=Time.get_ticks_msec()+12000
	while Time.get_ticks_msec()<end:
		ws.poll()
		while ws.get_available_packet_count()>0:
			var item:Variant=JSON.parse_string(ws.get_packet().get_string_from_utf8())
			if item is Dictionary:
				queued.append(item)
		for i in queued.size():
			if queued[i].get("type")==kind and (action=="" or queued[i].get("action")==action):
				return queued.pop_at(i)
		if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED:return {}
		await create_timer(.015).timeout
	return {}
func request(msg:Dictionary)->Dictionary:
	send(msg)
	return await receive("underroot_result",msg.type)
# Fixture-only renderer. Built-in shared_presence stays disconnected; never
# bypass the charter guard or apply authoritative packets to normal saves.
func apply_local(packet:Dictionary)->bool:
	if packet.get("ok")!=true or not packet.get("position") is Dictionary:return false
	var rev:Variant=packet.get("revision")
	if not (rev is int or rev is float) or not is_finite(float(rev)) or int(rev)!=rev or rev<local_revision:return false
	var pos:Dictionary=packet.position
	if not (pos.get("x") is float or pos.get("x") is int) or not (pos.get("z") is float or pos.get("z") is int):return false
	var at:=Vector3(float(pos.x),0,float(pos.z))
	var region:=str(packet.get("region",""))
	if not at.is_finite() or Routes.at(at)!=region or not game.underroot_region_allowed(region):return false
	if region!=local_region:
		for actor in actors.values():
			actor.hide()
			actor.queue_free()
		actors.clear()
		game.dungeon._move(at)
	else:
		game.player.global_position=at
	local_revision=int(rev)
	local_region=region
	local_instance=str(packet.get("instanceId",""))
	return game.world.region_stream.live.has(region) and Routes.at(game.player.global_position)==region

func apply_view(packet:Dictionary)->bool:
	if packet.get("region")!=local_region or packet.get("instance")!=local_instance or packet.get("revision")!=local_revision:return false
	var rows:Variant=packet.get("players")
	if not rows is Array or rows.size()>29:return false
	var seen:Dictionary={}
	for row in rows:
		if not row is Dictionary or not row.get("id") is String or row.id.is_empty():return false
		if not (row.get("x") is float or row.get("x") is int) or not (row.get("z") is float or row.get("z") is int):return false
		var at:=Vector3(float(row.x),0,float(row.z))
		if not at.is_finite() or Routes.at(at)!=local_region or at.distance_to(game.player.global_position)>28.1:return false
		seen[row.id]=true
		if not actors.has(row.id):
			var actor:=Visual.new()
			actor.presence_only=true
			actor.configure(str(row.get("name","Surveyor")),str(row.get("class_id","bow")))
			game.world.add_child(actor)
			actors[row.id]=actor
		actors[row.id].apply_snapshot(row)
	for id in actors.keys():
		if not seen.has(id):
			actors[id].hide()
			actors[id].queue_free()
			actors.erase(id)
	return true

func _run()->void:
	var file:=OS.get_environment("BELLROOT_QA_FIXTURE")
	if file.is_empty():quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(file))
	if not fixture is Dictionary or not str(fixture.get("url","")).begins_with("ws://127.0.0.1:"):quit(2);return
	if ws.connect_to_url(fixture.url)!=OK:quit(2);return
	var end:=Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<end and ws.get_ready_state()!=WebSocketPeer.STATE_OPEN:
		ws.poll()
		await create_timer(.015).timeout
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN:quit(1);return
	send({"type":"join","name":"NativeSurvey","class_id":"bow","oidc_token":fixture.token,"movement_protocol":"input_v1","underroot_qa":"underroot_travel_v1"})
	var welcome:=await receive("welcome")
	check("candidate advertised","underroot_qa_sidecar_v1" in welcome.get("features",[]))
	var account:=await receive("account_ready")
	check("account selection list",not account.get("characters",[]).is_empty())
	send({"type":"character_select","character_id":fixture.character})
	var selected:=await receive("character_selected")
	check("real character selected",selected.get("character",{}).get("character_id")==fixture.character)
	await create_timer(.2).timeout
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	main=Main.instantiate()
	root.add_child(main)
	await process_frame
	game=main.game
	game.save_path=scratch.path_join("underroot-wave03.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.close_menus()
	await process_frame
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	game.flags.quests["m24_lantern"]={"n":1,"done":true}
	game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	game.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	game.flags.underroot_unaa={"schema":1,"records":["boot"]}
	check("isolated scene and unchanged preview guard",game.underroot_route_allowed() and game.world.region_stream.registry.enable_underroot_preview() and not game.shared_presence.connected)
	main.process_mode=Node.PROCESS_MODE_DISABLED
	var save_before:=FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else ""
	var snap:=await request({"type":"underroot_snapshot","protocol":"underroot_travel_v1"})
	check("PostgreSQL snapshot",snap.get("ok")==true and snap.get("revision")==0 and snap.get("characterId")==fixture.character)
	check("actual player enters authored archive",apply_local(snap) and game.world.region_stream.live.size()==1 and is_equal_approx(game.player.global_position.x,966.0))
	var first_view:=await receive("underroot_presence")
	check("archive has no nearby peers",apply_view(first_view) and actors.is_empty())
	var moved:=await request({"type":"underroot_travel","target":"underroot_annex","revision":0,"requestId":"native1"})
	check("durable travel",moved.get("ok")==true and moved.get("region")=="underroot_annex" and moved.get("revision")==1)
	check("actual player transfers into annex",apply_local(moved) and game.world.region_stream.live.size()==1 and not game.world.region_stream.live.has("underroot_archive"))
	var second_view:=await receive("underroot_presence")
	check("real remote avatar uses existing sprite renderer",apply_view(second_view) and actors.size()==1 and is_instance_valid(actors.values()[0].sprite) and actors.values()[0].sprite.texture!=null and actors.values()[0].label_name=="SurveyB")
	await create_timer(.25).timeout
	var step:=await request({"type":"underroot_input","revision":1,"seq":1,"dx":1,"dz":0})
	check("bounded input",step.get("ok")==true and step.get("revision")==2 and float(step.get("position",{}).get("x",0))>1034.0 and float(step.get("position",{}).get("x",0))<=1034.801)
	check("authoritative motion applied to actual player",apply_local(step) and is_equal_approx(game.player.global_position.x,float(step.position.x)) and not apply_local(snap))
	var save_after:=FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else ""
	check("normal save path untouched by handoff",save_before==save_after and game.save_path==scratch.path_join("underroot-wave03.json"))
	ws.close()
	end=Time.get_ticks_msec()+1000
	while Time.get_ticks_msec()<end and ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED:
		ws.poll()
		await create_timer(.015).timeout
	print("NATIVE_PG_WORLD_PRESENCE %d checks, %d failures" % [checks,failures])
	game.navigator.reset()
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
