extends Node3D
## Opt-in shared *overworld presence* layer, distinct from existing training-room
## combat. Players share location and avatar appearance, not quests, loot or saves.
const Visual := preload("res://scripts/online_visual.gd")
const ChatUI := preload("res://scripts/world_chat_ui.gd")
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
var guest_session := ""
var chat_ui: CanvasLayer
var server_input_mode := false
var input_sequence := 0
var last_server_position := Vector2.ZERO
var reconnect_attempts := 0
var retry_remaining := -1.0
const MAX_RECONNECT_ATTEMPTS := 3

func _retry_later() -> void:
	if reconnect_attempts >= MAX_RECONNECT_ATTEMPTS:
		_warn("World connection offline. Your local progress is safe; retry by reopening the game.")
		return
	retry_remaining = 2.0 * pow(2.0, reconnect_attempts)
	reconnect_attempts += 1
const SESSION_FILE := "user://bellroot_world_guest.json"

func _restore_guest() -> void:
	guest_session = ""
	if not FileAccess.file_exists(SESSION_FILE):
		return
	var file := FileAccess.open(SESSION_FILE, FileAccess.READ)
	if file == null:
		return
	var value: Variant = JSON.parse_string(file.get_as_text())
	if value is Dictionary and str(value.get("endpoint", "")) == endpoint:
		var token: String = str(value.get("token", ""))
		if token.length() <= 1024:
			guest_session = token

func _store_guest(token: String) -> void:
	if token.is_empty() or token.length() > 1024:
		return
	guest_session = token
	var file := FileAccess.open(SESSION_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"endpoint": endpoint, "token": token}))

func _forget_guest() -> void:
	guest_session = ""
	if FileAccess.file_exists(SESSION_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_FILE))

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
	_restore_guest()
	server_input_mode = _arg("world-movement") == "input_v1"
	input_sequence = 0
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

func _attach_chat() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		return
	chat_ui = ChatUI.new()
	add_child(chat_ui)
	chat_ui.submitted.connect(func(channel: String, message: String):
		_send({"type": "chat", "channel": channel, "text": message}))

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
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.queue_free()
		chat_ui = null
	socket = WebSocketPeer.new()

func _exit_tree() -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Leaving Bellroot")
	_clear()

func _process(delta: float) -> void:
	if retry_remaining >= 0.0:
		retry_remaining -= delta
		if retry_remaining <= 0.0:
			retry_remaining = -1.0
			activate()
		return
	if not connecting and not connected:
		return
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_CLOSED:
		_clear()
		_retry_later()
		_warn("Reconnecting to the shared world; local progress continues")
		return
	if connecting:
		elapsed += delta
		if elapsed > HOSTED_TIMEOUT:
			_clear()
			_retry_later()
			_warn("Shared-world connection timed out")
			return
		if state == WebSocketPeer.STATE_OPEN and not joined:
			joined = true
			var calling: String = str(game.player.class_id)
			var request := {"type":"join","name":identity,"class_id":calling}
			if server_input_mode:
				request["movement_protocol"] = "input_v1"
			if not guest_session.is_empty():
				request["session"] = guest_session
			_send(request)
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
			if server_input_mode:
				var v: Vector3 = game.player.velocity if not get_tree().paused else Vector3.ZERO
				var direction := Vector2(v.x, v.z).normalized() if Vector2(v.x, v.z).length() > 0.05 else Vector2.ZERO
				input_sequence += 1
				_send({"type":"input","seq":input_sequence,"dx":direction.x,"dz":direction.y})
			else:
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
			if "world_chat_v1" in data.get("features", []):
				_attach_chat()
			server_input_mode = str(data.get("movement_protocol", "legacy")) == "input_v1"
			if server_input_mode:
				var spawn: Dictionary = data.get("spawn", {})
				var p: Vector3 = game.player.global_position
				game.player.global_position = Vector3(float(spawn.get("x", 0.6)), p.y, float(spawn.get("z", 1.8)))
			reconnect_attempts = 0
			retry_remaining = -1.0
			if data.get("guest_session", "") is String:
				_store_guest(str(data.get("guest_session", "")))
			for entry in data.get("players",[]):
				if entry is Dictionary:
					_presence(entry)
			_warn("Connected: other adventurers can now appear in the world")
		"position_ack":
			if server_input_mode and game != null and game.player != null:
				var server_pos := Vector2(float(data.get("x", 0.0)), float(data.get("z", 0.0)))
				last_server_position = server_pos
				var current := Vector2(game.player.global_position.x, game.player.global_position.z)
				if current.distance_to(server_pos) > 1.75:
					var y: float = game.player.global_position.y
					game.player.global_position = Vector3(server_pos.x, y, server_pos.y)
		"chat_history":
			if chat_ui != null and is_instance_valid(chat_ui):
				for chat in data.get("messages", []):
					if chat is Dictionary:
						chat_ui.add_message(str(chat.get("name", "")), str(chat.get("text", "")), str(chat.get("channel", "world")))
		"chat":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.add_message(str(data.get("name", "Adventurer")), str(data.get("text", "")), str(data.get("channel", "world")))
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
			var code: String = str(data.get("code", "error"))
			if code == "invalid_session" and not guest_session.is_empty():
				_forget_guest()
				var calling: String = str(game.player.class_id)
				_send({"type":"join", "name":identity, "class_id":calling})
			else:
				if chat_ui != null and is_instance_valid(chat_ui) and code.begins_with("chat_"):
					chat_ui.show_notice("Message not sent: " + code)
				else:
					_warn("Shared world: " + code)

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
