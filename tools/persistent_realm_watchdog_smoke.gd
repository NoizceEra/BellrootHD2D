extends SceneTree
## Isolated actual Godot main scene with loopback synthetic WebSocket fixture.
## No hosted endpoint, no real auth, no PG. Wave15 separate signed-browser
## receipt covers real PostgreSQL; this new fixture purposely silences packets.
const Presence := preload("res://scripts/world_presence.gd")
const Store := preload("res://scripts/save_store.gd")
const TOKEN := "fixture-wave16-watchdog"
var listener := TCPServer.new()
var ws: WebSocketPeer
var world: Node
var joins := 0
var selections := 0
var inputs := 0
var fail := 0
var count := 0
var frozen := false
var last_good := -1
var next_duplicate := 0
var deadline_before := 0
var last_stale_sent := 0
var first_join_time := 0
var selection_count := 0
var forbidden := 0

func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		fail += 1
		push_error("REALM_WATCHDOG_FAIL " + label)
	else:
		print("PASS " + label)

func _initialize() -> void:
	call_deferred("_run")

func _send(data: Dictionary) -> void:
	if ws != null and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text(JSON.stringify(data))

func _progression() -> Dictionary:
	return {"type":"progression_state","scope":"verified_character","level":4,"xp":17,"coins":91,"next_level_xp":300,"inventory":{},"quests":{},"journal":[],"titles":[]}

func _pump() -> void:
	if ws == null and listener.is_connection_available():
		ws = WebSocketPeer.new()
		if ws.accept_stream(listener.take_connection()) != OK:
			ws = null
			return
	if ws == null: return
	ws.poll()
	if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		ws = null
		return
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN: return
	while ws != null and ws.get_available_packet_count() > 0:
		var data: Variant = JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if not data is Dictionary: continue
		match str(data.get("type")):
			"join":
				joins += 1
				check(data.get("realm_mode")==Presence.REALM_MODE and data.get("map")=="chimecross" and data.get("oidc_token")==TOKEN and not data.has("session") and not data.has("look"),"wire join no guest or archive")
				_send({"type":"welcome","realm_mode":Presence.REALM_MODE,"id":"acct_watchdog","map":"chimecross","movement_protocol":"input_v1","features":[Presence.REALM_MODE,"character_storage_v1","oidc_identity_v1","input_movement_v1"],"players":[],"spawn":{"x":0.6,"z":1.8}})
				if joins == 1:
					first_join_time = Time.get_ticks_msec()
				else:
					_send({"type":"account_ready","characters":[{"character_id":"owned-watchdog","handle":"RealmQA","calling":"hammer"}]})
			"character_select":
				selections += 1
				check(data.get("character_id")=="owned-watchdog","selection pinned to fixture-owned character")
				_send({"type":"character_selected","character":{"character_id":"owned-watchdog","handle":"RealmQA","calling":"hammer","region_id":"chimecross","pos_x":1.2,"pos_z":2.0}})
				_send(_progression())
			"input":
				inputs += 1
				if not frozen:
					last_good=int(data.get("seq"))
					_send({"type":"position_ack","seq":last_good,"x":1.2,"z":2.0,"input_age_ms":0})
			"save_put", "save_get", "save_peek", "position":
				forbidden += 1
	if frozen and Time.get_ticks_msec() >= next_duplicate:
		next_duplicate = Time.get_ticks_msec()+200
		last_stale_sent += 1
		_send({"type":"position_ack","seq":last_good,"x":1.2,"z":2.0,"input_age_ms":0})
		_send({"type":"position_ack","seq":999999,"x":1.2,"z":2.0})
		_send({"type":"position_ack","seq":"broken","x":1.2,"z":2.0})
		_send(_progression())

func _until(predicate: Callable, ms: int = 8000) -> bool:
	var stop:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<stop:
		_pump()
		if predicate.call(): return true
		await process_frame
	return false

func _run() -> void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var endpoint:=Presence.launch_arg("world-url")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not Presence.realm_requested() or not endpoint.begins_with("ws://127.0.0.1:") or not Presence.realm_endpoint_allowed(endpoint,false) or Presence.launch_arg("world-token")!=TOKEN:
		quit(2)
		return
	var port:=int(endpoint.trim_prefix("ws://127.0.0.1:").trim_suffix("/world"))
	if listener.listen(port,"127.0.0.1")!=OK:
		quit(2)
		return
	var archive:=scratch.path_join("realm-watchdog-archive.json")
	if FileAccess.file_exists(archive) or not Store.write(archive,{"class":"bow","level":59,"xp":500,"pos":[2.0,3.0],"flags":{"coins":908721,"bag":{"potion_red":99}}}):
		quit(2)
		return
	var hash:=FileAccess.get_sha256(archive)
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node=world.game
	game.save_path=archive
	var presence: Node=game.shared_presence
	game.new_game("bow","RealmQA")
	check(await _until(func():return presence.connected and joins==1),"first real welcome without account_ready")
	check(not presence.realm_can_play() and game.input_locked(),"admission waiting locks input")
	check(await _until(func():return not presence.connected and presence.retry_remaining>=0.0,Presence.REALM_ADMISSION_TIMEOUT_MS+3000),"silent account handshake actually closes and schedules retry")
	check(Time.get_ticks_msec()-first_join_time>=Presence.REALM_ADMISSION_TIMEOUT_MS-1000,"admission real wall-time bound")
	check(presence.connection_ui.title.text=="Realm paused / reconnecting","clear paused admission pill")
	check(presence.realm_bound_account=="acct_watchdog" and presence.realm_bound_character.is_empty(),"account bound but no substitute character")
	check(await _until(func():return joins==2 and selections==1 and presence.realm_can_play(),10000),"actual same account rejoined and selected")
	check(await _until(func():return presence.realm_watchdog_ack_seq>=1),"actual advancing authoritative ACK arms watchdog")
	check(presence.realm_bound_character=="owned-watchdog" and game.player.class_id=="hammer" and game.flags.coins==91,"server calling and ledger verified")
	var previous:=int(presence.realm_watchdog_ack_seq)
	check(await _until(func():return int(presence.realm_watchdog_ack_seq)>previous,2200),"idle new input ACK renews healthy connection")
	check(presence.connection_ui.title.text.ends_with("Account Realm"),"active pill reflects verified account")
	frozen=true
	last_good=int(presence.realm_watchdog_ack_seq)
	deadline_before=int(presence.realm_watchdog_deadline_msec)
	check(await _until(func():return last_stale_sent>=3,1400),"injected duplicate old ACKs, future/malformed ACKs and repeated progression")
	check(int(presence.realm_watchdog_deadline_msec)==deadline_before,"stale/future/malformed ACK and duplicate progression cannot renew deadline")
	game.player.forced_input=Vector2(1,0)
	check(await _until(func():return not presence.connected and presence.retry_remaining>=0.0,Presence.REALM_ACK_TIMEOUT_MS+3000),"silent authoritative movement timeout actually disconnects")
	check(not presence.realm_can_play() and game.input_locked() and not game.cast_slot(0),"no movement or cast during reconnect")
	check(presence.connection_ui.title.text=="Realm paused / reconnecting","clear reconnect pill")
	var paused_inputs:=inputs
	var pos:Vector3=game.player.global_position
	var resume:=Time.get_ticks_msec()+250
	while Time.get_ticks_msec()<resume:
		_pump()
		await process_frame
	check(inputs==paused_inputs and game.player.global_position.is_equal_approx(pos),"no predicted movement or input while paused")
	game.player.forced_input=Vector2.ZERO
	frozen=false
	check(await _until(func():return joins==3 and selections==2 and presence.realm_can_play(),10000),"same exact character recovers after ACK silence")
	check(await _until(func():return presence.realm_watchdog_ack_seq>=1),"new generation valid ACK recovered")
	check(presence.realm_bound_account=="acct_watchdog" and presence.realm_bound_character=="owned-watchdog" and game.flags.coins==91,"durable identity and verified ledger retained")
	check(not game.has_save() and not game.save_game() and not game.load_game() and FileAccess.get_sha256(archive)==hash,"offline veteran archive remains byte identical")
	check(forbidden==0 and not FileAccess.file_exists(archive+".sync") and not FileAccess.file_exists(archive+".replaced"),"no guest/legacy save transfer or sidecars")
	print("REALM_WATCHDOG_CLIENT %d checks %d failures; %d joins / %d selections / %d inputs / %d duplicate cycles" % [count,fail,joins,selections,inputs,last_stale_sent])
	if ws!=null: ws.close()
	listener.stop()
	world.queue_free()
	await process_frame
	quit(0 if fail==0 else 1)
