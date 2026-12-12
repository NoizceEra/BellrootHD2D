extends SceneTree
## Real Godot transport to the existing world server, using an isolated QA profile.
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
	var snap:=await request({"type":"underroot_snapshot","protocol":"underroot_travel_v1"})
	check("PostgreSQL snapshot",snap.get("ok")==true and snap.get("revision")==0 and snap.get("characterId")==fixture.character)
	var moved:=await request({"type":"underroot_travel","target":"underroot_annex","revision":0,"requestId":"native1"})
	check("durable travel",moved.get("ok")==true and moved.get("region")=="underroot_annex" and moved.get("revision")==1)
	await create_timer(.25).timeout
	var step:=await request({"type":"underroot_input","revision":1,"seq":1,"dx":1,"dz":0})
	check("bounded input",step.get("ok")==true and step.get("revision")==2 and float(step.get("position",{}).get("x",0))>1034.0 and float(step.get("position",{}).get("x",0))<=1034.801)
	ws.close()
	end=Time.get_ticks_msec()+1000
	while Time.get_ticks_msec()<end and ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED:
		ws.poll()
		await create_timer(.015).timeout
	print("NATIVE_PG_WORLD_PRESENCE %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
