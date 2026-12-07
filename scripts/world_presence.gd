extends Node3D
## Opt-in shared *overworld presence* layer, distinct from existing training-room
## combat. Players share location and avatar appearance, not quests, loot or saves.
const Visual := preload("res://scripts/online_visual.gd")
const HOSTED_TIMEOUT := 90.0
var game: Node
var socket := WebSocketPeer.new()
var endpoint := ""
var connected := false
var connecting := false
var joined := false
var peer_id := ""
var identity := ""
var elapsed := 0.0
var send_elapsed := 0.0
var peers := {}

func _arg(name: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--" + name + "="):
			return arg.trim_prefix("--" + name + "=")
	return ""

func activate() -> void:
	if connected or connecting or game == null or game.player == null:
		return
	endpoint = _arg("world-url")
	if endpoint.is_empty():
		endpoint = OS.get_environment("BELLROOT_WORLD_URL")
	if endpoint.is_empty():
		return
	if OS.has_feature("web") and not endpoint.begins_with("wss://"):
		_warn("Shared world needs a secure connection")
		return
	if not endpoint.begins_with("wss://") and not endpoint.begins_with("ws://"):
		return
	identity = _arg("world-name")
	if not identity.is_valid_identifier() or identity.length() > 20 or identity.length() < 2:
		identity = "Bellkeeper_%03d" % randi_range(100, 999)
	socket = WebSocketPeer.new()
	if socket.connect_to_url(endpoint) != OK:
		_warn("Could not reach shared-world service")
		return
	connecting = true
	joined = false
	elapsed = 0.0

func _warn(msg: String) -> void:
	if game != null and game.hud != null:
		game.hud.toast(msg)
	else:
		print("[Bellroot World] ", msg)

func _send(payload: Dictionary) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify(payload))

func _clear() -> void:
	connected = false
	connecting = false
	joined = false
	peer_id = ""
	for actor in peers.values():
		if is_instance_valid(actor):
			actor.queue_free()
	peers.clear()
	socket = WebSocketPeer.new()

func _exit_tree() -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Leaving Bellroot")
	_clear()

func _process(delta: float) -> void:
	if not connecting and not connected:
		return
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_CLOSED:
		_clear()
		_warn("Shared-world connection unavailable; local progress continues")
		return
	if connecting:
		elapsed += delta
		if elapsed > HOSTED_TIMEOUT:
			_clear()
			_warn("Shared-world connection timed out")
			return
		if state == WebSocketPeer.STATE_OPEN and not joined:
			joined = true
			var calling: String = str(game.player.class_id)
			_send({"type":"join","name":identity,"class_id":calling})
	if state != WebSocketPeer.STATE_OPEN:
		return
	while socket.get_available_packet_count() > 0:
		var data: Variant = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if data is Dictionary:
			_receive(data)
	if connected and game != null and game.player != null:
		send_elapsed += delta
		if send_elapsed >= 0.2:
			send_elapsed = 0.0
			var pos: Vector3 = game.player.global_position
			_send({"type":"position","x":pos.x,"z":pos.z})

func _receive(data: Dictionary) -> void:
	match str(data.get("type","")):
		"welcome":
			peer_id = str(data.get("id",""))
			if peer_id.is_empty():
				return
			connected = true
			connecting = false
			for entry in data.get("players",[]):
				if entry is Dictionary:
					_presence(entry)
			_warn("Connected: other adventurers can now appear in the world")
		"player_join":
			if data.get("player") is Dictionary:
				_presence(data.player)
		"player_move":
			var id: String = str(data.get("id",""))
			if peers.has(id) and is_instance_valid(peers[id]):
				peers[id].apply_snapshot({"x":float(data.get("x",0.0)),"z":float(data.get("z",0.0))})
		"player_leave":
			var id: String = str(data.get("id",""))
			if peers.has(id):
				if is_instance_valid(peers[id]):
					peers[id].queue_free()
				peers.erase(id)
		"error":
			_warn("Shared world: " + str(data.get("code","error")))

func _presence(player_data: Dictionary) -> void:
	var id: String = str(player_data.get("id",""))
	if id.is_empty() or id == peer_id:
		return
	if not peers.has(id):
		var actor := Visual.new()
		actor.presence_only = true
		actor.configure(str(player_data.get("name","Adventurer")),str(player_data.get("class_id","bellstaff")))
		actor.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(actor)
		peers[id] = actor
	peers[id].apply_snapshot({"x":float(player_data.get("x",0.0)),"z":float(player_data.get("z",0.0))})
