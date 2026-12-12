extends SceneTree
## Loopback-only transport probe. Does not instantiate gameplay or access normal saves.
var checks:=0
var failures:=0
var url:=""
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func opening()->WebSocketPeer:
	var peer:=WebSocketPeer.new()
	if peer.connect_to_url(url)!=OK:return null
	var deadline:=Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<deadline:
		peer.poll()
		if peer.get_ready_state()==WebSocketPeer.STATE_OPEN:return peer
		if peer.get_ready_state()==WebSocketPeer.STATE_CLOSED:return null
		await create_timer(.01).timeout
	return null
func receive(peer:WebSocketPeer)->Dictionary:
	if peer==null:return {}
	var deadline:=Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<deadline:
		peer.poll()
		if peer.get_available_packet_count()>0:
			var msg:Variant=JSON.parse_string(peer.get_packet().get_string_from_utf8())
			return msg if msg is Dictionary else {}
		if peer.get_ready_state()==WebSocketPeer.STATE_CLOSED:return {}
		await create_timer(.01).timeout
	return {}
func exchange(peer:WebSocketPeer,msg:Dictionary)->Dictionary:
	if peer==null:return {}
	if peer.send_text(JSON.stringify(msg))!=OK:return {}
	return await receive(peer)
func disconnect_peer(peer:WebSocketPeer)->void:
	if peer==null:return
	peer.close()
	var deadline:=Time.get_ticks_msec()+1000
	while Time.get_ticks_msec()<deadline:
		peer.poll()
		if peer.get_ready_state()==WebSocketPeer.STATE_CLOSED:return
		await create_timer(.01).timeout
func join(token:String,character:String,protocol:="underroot_travel_v1")->Dictionary:
	return {"type":"join","token":token,"characterId":character,"protocol":protocol}
func req(target:String,revision:int,id:String)->Dictionary:
	return {"type":"underroot_travel","target":target,"revision":revision,"requestId":id}
func _run()->void:
	var file:=OS.get_environment("BELLROOT_QA_FIXTURE")
	if file.is_empty():quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(file))
	if not fixture is Dictionary or not str(fixture.get("url","")).begins_with("ws://127.0.0.1:"):quit(2);return
	url=fixture.url
	var a:=await opening()
	var b:=await opening()
	if a==null or b==null:push_error("loopback connection failed");quit(1);return
	check("unauthenticated travel denied",(await exchange(a,req("underroot_annex",0,"before"))).get("code")=="unauthorized")
	check("forged token denied",(await exchange(a,join(fixture.forged,"A"))).get("code")=="unauthorized")
	check("expired token denied",(await exchange(a,join(fixture.expired,"A"))).get("code")=="unauthorized")
	check("wrong character denied",(await exchange(a,join(fixture.a,"B"))).get("code")=="unauthorized")
	check("old protocol denied",(await exchange(a,join(fixture.a,"A","old"))).get("code")=="unauthorized")
	check("verified identity A",(await exchange(a,join(fixture.a,"A"))).get("characterId")=="A")
	check("verified identity B",(await exchange(b,join(fixture.b,"B"))).get("characterId")=="B")
	var request_a:=req("underroot_annex",0,"a1")
	var request_b:=req("underroot_annex",0,"b1")
	a.send_text(JSON.stringify(request_a))
	b.send_text(JSON.stringify(request_b))
	var ra:=await receive(a)
	var rb:=await receive(b)
	check("A handoff",ra.get("ok")==true and ra.get("region")=="underroot_annex" and ra.get("instanceId")=="world-A" and ra.get("revision")==1)
	check("B isolated handoff",rb.get("ok")==true and rb.get("region")=="underroot_annex" and rb.get("instanceId")=="world-B" and rb.get("revision")==1)
	check("server-owned spawn",ra.get("position",{})=={"x":1034.0,"z":400.0})
	var forged:=req("underroot_archive",1,"forge")
	forged["characterId"]="B"
	check("identity spoof rejected",(await exchange(a,forged)).get("code")=="invalid_request")
	check("locked vault", (await exchange(b,req("underroot_vault",1,"vault"))).get("code")=="locked_destination")
	check("receipt replay",(await exchange(a,request_a)).get("replayed")==true)
	await disconnect_peer(a)
	a=await opening()
	check("reconnect identity",(await exchange(a,join(fixture.a,"A"))).get("revision")==1)
	check("reconnect replay",(await exchange(a,request_a)).get("replayed")==true)
	var back:=await exchange(a,req("underroot_archive",1,"a2"))
	check("return",back.get("ok")==true and back.get("revision")==2 and back.get("region")=="underroot_archive")
	check("stale receipt denied",(await exchange(a,request_a)).get("code")=="stale_revision")
	check("second peer unchanged",(await exchange(b,request_b)).get("replayed")==true)
	await disconnect_peer(a)
	await disconnect_peer(b)
	print("OIDC_NATIVE_HANDOFF %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
