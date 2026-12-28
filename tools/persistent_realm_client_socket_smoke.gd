extends SceneTree
## Native real game + isolated loopback WebSocketPeer fixture, not a real
## DB/auth server. A4 separately runs signed browser/database acceptance.
## Pass --realm-mode=persistent_realm_v1 --world-url=ws://127.0.0.1:PORT/world
## --world-token=fixture-native-token --world-name=RealmQA, empty scratch.
const Presence := preload("res://scripts/world_presence.gd")
const Store := preload("res://scripts/save_store.gd")
const QA_TOKEN := "fixture-native-token"
var listener := TCPServer.new()
var ws: WebSocketPeer
var checks := 0
var failures := 0
var packets: Array[Dictionary] = []
var connection_count := 0
var joins := 0
var selections := 0
var inputs := 0
var connection_open := false
var world: Node
func check(value: bool, text: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error("REALM_SOCKET_FAIL "+text)
func _initialize() -> void:
	call_deferred("_run")
func _packet(data: Dictionary) -> void:
	ws.send_text(JSON.stringify(data))
func _pump() -> void:
	if ws == null and listener.is_connection_available():
		ws = WebSocketPeer.new()
		if ws.accept_stream(listener.take_connection()) != OK: return
		connection_count += 1
	if ws == null: return
	ws.poll()
	if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		ws=null
		return
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN: return
	while ws != null and ws.get_available_packet_count() > 0:
		var data: Variant = JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if not data is Dictionary: continue
		packets.append(data)
		match str(data.get("type")):
			"join":
				joins += 1
				check(data.get("realm_mode") == Presence.REALM_MODE and data.get("oidc_token")==QA_TOKEN and data.get("map")=="chimecross","wire join exact account/realm")
				check(not data.has("session") and not data.has("look") and not data.has("save_peek") and not data.has("companion"),"wire join has no local archive/guest")
				var id := "acct_other" if joins==3 else "acct_fixture"
				_packet({"type":"welcome","realm_mode":Presence.REALM_MODE,"id":id,"map":"chimecross","movement_protocol":"input_v1","features":[Presence.REALM_MODE,"character_storage_v1","oidc_identity_v1","input_movement_v1"],"players":[],"spawn":{"x":0.6,"z":1.8}})
				if joins<3: _packet({"type":"account_ready","characters":[{"character_id":"owned-fixture","handle":"RealmQA","calling":"hammer"}]})
			"character_select":
				selections += 1
				check(data.get("character_id")=="owned-fixture","wire selects only exact owned character")
				_packet({"type":"character_selected","character":{"character_id":"owned-fixture","handle":"RealmQA","calling":"hammer","region_id":"chimecross","pos_x":1.2,"pos_z":2.0}})
				_packet({"type":"progression_state","scope":"verified_character","level":4,"xp":17,"coins":91,"next_level_xp":300,"inventory":{},"quests":{},"journal":[],"titles":[]})
			"input":
				inputs += 1
			"save_get", "save_put", "save_peek", "position":
				check(false,"legacy or client-owned packet emitted")
func _until(predicate: Callable, ms: int = 8000) -> bool:
	var deadline:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec() < deadline:
		_pump()
		if predicate.call(): return true
		await process_frame
	return false
func _run() -> void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var endpoint := Presence.launch_arg("world-url")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not Presence.realm_requested() or not endpoint.begins_with("ws://127.0.0.1:") or not Presence.realm_endpoint_allowed(endpoint,false) or Presence.launch_arg("world-token")!=QA_TOKEN:
		quit(2)
		return
	var port := int(endpoint.trim_prefix("ws://127.0.0.1:").trim_suffix("/world"))
	if listener.listen(port,"127.0.0.1")!=OK:
		quit(2)
		return
	var archive := scratch.path_join("realm-socket-archive.json")
	if FileAccess.file_exists(archive) or not Store.write(archive,{"class":"bow","level":55,"xp":300,"pos":[8.0,9.0],"flags":{"coins":900000,"bag":{"potion_red":500}}}):
		quit(2)
		return
	var hash := FileAccess.get_sha256(archive)
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node=world.game
	game.save_path=archive
	var presence: Node=game.shared_presence
	game.new_game("bow","RealmQA")
	check(await _until(func():return presence.realm_can_play()),"actual game joins and selects signed-mode fixture")
	check(game.player.class_id=="hammer" and game.player.level==4 and game.player.xp==17 and game.flags.coins==91,"server calling and verified ledger replace placeholder not old archive")
	check(game.flags.bag.is_empty() and not game.has_save() and not game.save_game() and not game.load_game(),"archive never enters play or sync")
	var old_inputs := inputs
	game.player.forced_input=Vector2(1,0)
	check(await _until(func():return inputs>old_inputs,2500),"actual movement submits input_v1")
	game.player.forced_input=Vector2.ZERO
	ws.close(1000,"fixture reconnect")
	check(await _until(func():return not presence.realm_can_play()),"disconnect pauses play")
	check(game.input_locked(),"movement locked during reconnect")
	check(await _until(func():return joins==2 and selections==2 and presence.realm_can_play(),10000),"same account reconnect restores selected character")
	check(presence.realm_bound_character=="owned-fixture","bound character continuity")
	ws.close(1000,"fixture conflicting identity")
	check(await _until(func():return joins==3 and presence.realm_stopped,10000),"rebound account identity refused")
	check(not presence.realm_can_play() and game.input_locked(),"wrong account never playable")
	check(FileAccess.get_sha256(archive)==hash and not FileAccess.file_exists(archive+".sync"),"valid veteran local archive byte identical")
	check(not packets.any(func(x):return x.get("type") in ["save_get","save_put","save_peek","position"]),"no legacy sync or guest movement on wire")
	print("REALM_SOCKET_CLIENT %d checks %d failures; %d joins / %d selections / %d inputs" % [checks,failures,joins,selections,inputs])
	if ws!=null:ws.close()
	listener.stop()
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
