extends Node3D
## OPTIONAL online developer preview. Does not replace the offline player, quests or saves.
## F8 connects/disconnects; F7 starts/advances server encounter; F6 attacks closest server echo.
## Server remains authoritative for network player and enemy positions.
const SERVER_TICK := 0.1
const CONNECT_TIMEOUT := 8.0
## Render Free instances may need tens of seconds to wake after idle.
const HOSTED_CONNECT_TIMEOUT := 90.0
## A dropped connection keeps its server seat for ~20 s; retry quickly inside that window.
const RECONNECT_DELAYS := [1.0, 2.0, 4.0, 6.0, 8.0]
const RECONNECT_ATTEMPT_TIMEOUT := 10.0
const Visual := preload("res://scripts/online_visual.gd")
var game: Node
var socket: WebSocketPeer = WebSocketPeer.new()
var connecting := false
var connected := false
var join_sent := false
var connect_elapsed := 0.0
var peer_id := ""
var seq := 0
var tick := 0.0
var url := ""
var room := "chimecross"
var invite_ticket := ""
## Short-lived seat token the server refreshes while we are connected. Never logged or shown.
var resume_token := ""
var reconnecting := false
var reconnect_attempt := 0
var reconnect_wait := 0.0
var server_draining := false
## Last complete snapshot; delta snapshots (positions/HP only) are merged onto it.
var last_full: Dictionary = {}
var chat_display_name := ""
var players := {}
var enemies := {}
var event_state := {}
var ghosts := {}
var echoes := {}
var self_avatar: Node3D
var previous_pause := false
var cell_root: Node3D
var authoritative_tick := 0
var acknowledged_input := -1
var joined_cell := ""
var applied_look := ""
var equipment_check_clock := 0.0
var status_panel: CanvasLayer
var status_label: Label
var chat_layer: CanvasLayer
var chat_panel: PanelContainer
var chat_input: LineEdit
var chat_feed: RichTextLabel
var chat_switch: Button
var chat_messages: Array = []
var chat_channel := "room"
var noticeboard: Dictionary = {}
var noticeboard_label: Label3D
var last_server_event := "Awaiting Chorus"
const TRAINING_CELL := "chimecross-training-v1"

## Cosmetic-only presentation of locally equipped gear, never gameplay authority.
## Send three known layer names: network players must not request arbitrary asset paths.
func _equipped_look() -> String:
	if game == null or game.player == null:
		return "look:robe0.hood.staff0"
	var player: Node = game.player
	if not player.has_method("look_id"):
		return "look:robe0.hood.staff0"
	var current: String = str(player.look_id())
	if current.begins_with("look:"):
		var parts: PackedStringArray = current.trim_prefix("look:").split(".")
		if parts.size() >= 3:
			return "look:%s.%s.%s" % [parts[0].get_slice("~", 0), parts[1].get_slice("~", 0), parts[2].get_slice("~", 0)]
	if not player.has_method("weapon_item") or not player.has_method("armour_item"):
		return "look:robe0.hood.staff0"
	var item_data: Dictionary = load("res://scripts/items.gd").ITEMS
	var kit_data: Dictionary = load("res://scripts/skills.gd").KITS
	var weapon_id: String = str(player.weapon_item())
	var armour_id: String = str(player.armour_item())
	if not item_data.has(weapon_id) or not item_data.has(armour_id):
		return "look:robe0.hood.staff0"
	var kit: Dictionary = kit_data.get(player.class_id, {})
	var armour: Dictionary = item_data[armour_id]
	var outfit: String = str(armour.get("art", "robe0"))
	var hat: String = str(armour.get("hat", kit.get("hat", "none")))
	var weapon: String = str(item_data[weapon_id].get("art", "staff0"))
	return "look:%s.%s.%s" % [outfit, hat, weapon]

func _url() -> String:
	var from_env: String = OS.get_environment("BELLROOT_MULTIPLAYER_URL")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mp-url="):
			return arg.trim_prefix("--mp-url=")
	# Static Vercel exports have no WebSocket server. Never probe a visitor's
	# localhost unless an explicit online endpoint was configured.
	if OS.has_feature("web") and from_env == "":
		return ""
	return from_env if from_env != "" else "ws://127.0.0.1:3000/ws"

func _notify(message: String) -> void:
	if game != null and game.hud != null:
		game.hud.toast(message)
	else:
		print("[Bellroot Online] ", message)

func _alpha_arg(name: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--" + name + "="):
			return arg.trim_prefix("--" + name + "=")
	return ""

func wants_private_alpha() -> bool:
	return _alpha_arg("mp-auto") == "1" and not _alpha_arg("mp-ticket").is_empty()

func toggle() -> void:
	if connected or connecting:
		disconnect_online()
		return
	url = _url()
	var requested_room: String = _alpha_arg("mp-room")
	if not requested_room.is_empty():
		if not requested_room.is_valid_identifier() or requested_room.length() > 24:
			_notify("Private co-op room name is invalid")
			return
		room = requested_room
	invite_ticket = _alpha_arg("mp-ticket")
	if invite_ticket.is_empty():
		invite_ticket = OS.get_environment("BELLROOT_MULTIPLAYER_TICKET")
	if OS.has_feature("web") and not url.begins_with("wss://"):
		_notify("Private co-op requires a secure server")
		return
	if not (url.begins_with("ws://") or url.begins_with("wss://")):
		_notify("Online URL must begin ws:// or wss://")
		return
	socket = WebSocketPeer.new()
	if socket.connect_to_url(url) != OK:
		_notify("Could not open the online connection")
		return
	connecting = true
	join_sent = false
	connect_elapsed = 0.0
	_notify("Waking private alpha server ..." if url.begins_with("wss://") else "Connecting to the online prototype ...")

func _enter_online_preview() -> void:
	if game == null or game.player == null:
		return
	previous_pause = get_tree().paused
	game.player.visible = false
	game.player.set_physics_process(false)
	# Freeze offline AI/quest physics; keep this opt-in preview detached from saves.
	get_tree().paused = true

func _leave_online_preview() -> void:
	if game == null or game.player == null:
		return
	game.player.visible = true
	game.player.set_physics_process(true)
	get_tree().paused = previous_pause

func disconnect_online(notify_player := true) -> void:
	var was_active := connected or connecting or reconnecting
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Player left")
	socket = WebSocketPeer.new()
	connecting = false
	connected = false
	join_sent = false
	connect_elapsed = 0.0
	resume_token = ""
	reconnecting = false
	reconnect_attempt = 0
	reconnect_wait = 0.0
	server_draining = false
	last_full.clear()
	peer_id = ""
	applied_look = ""
	equipment_check_clock = 0.0
	last_server_event = "Awaiting Chorus"
	if is_instance_valid(chat_layer):
		chat_layer.queue_free()
	chat_layer = null
	chat_panel = null
	chat_input = null
	chat_feed = null
	chat_switch = null
	chat_messages.clear()
	noticeboard.clear()
	chat_channel = "room"
	if is_instance_valid(status_panel):
		status_panel.queue_free()
	status_panel = null
	status_label = null
	seq = 0
	tick = 0.0
	players.clear()
	enemies.clear()
	event_state.clear()
	if is_instance_valid(self_avatar):
		self_avatar.queue_free()
	if is_instance_valid(cell_root):
		cell_root.queue_free()
	cell_root = null
	noticeboard_label = null
	joined_cell = ""
	authoritative_tick = 0
	acknowledged_input = -1
	self_avatar = null
	if was_active:
		_leave_online_preview()
	for n in ghosts.values():
		n.queue_free()
	for n in echoes.values():
		n.queue_free()
	ghosts.clear()
	echoes.clear()
	if notify_player and was_active:
		_notify("Online preview disconnected; solo game remains available")

func _exit_tree() -> void:
	disconnect_online(false)

func _send(value: Dictionary) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify(value))

## The connection dropped but the server may still hold our seat. Wait, then try to resume it.
func _begin_reconnect() -> void:
	if resume_token.is_empty() or reconnect_attempt >= RECONNECT_DELAYS.size():
		_notify("Connection lost; solo game remains available")
		disconnect_online(false)
		return
	socket = WebSocketPeer.new()
	connected = false
	connecting = false
	join_sent = false
	reconnecting = true
	reconnect_wait = float(RECONNECT_DELAYS[reconnect_attempt])
	if server_draining:
		reconnect_wait = maxf(reconnect_wait, 4.0)   # the old instance is going away; give the new one time
	_notify("Connection lost; reconnecting (%d/%d) ..." % [reconnect_attempt + 1, RECONNECT_DELAYS.size()])

func _try_reconnect() -> void:
	reconnect_attempt += 1
	socket = WebSocketPeer.new()
	if socket.connect_to_url(url) != OK:
		_begin_reconnect()
		return
	connecting = true
	join_sent = false
	connect_elapsed = 0.0

func _process(delta: float) -> void:
	if reconnecting and not connecting:
		reconnect_wait -= delta
		if reconnect_wait <= 0.0:
			_try_reconnect()
		_refresh_status()
		return
	if not connecting and not connected:
		return
	socket.poll()
	var ready := socket.get_ready_state()
	if ready == WebSocketPeer.STATE_CLOSED:
		if (connected or reconnecting) and not resume_token.is_empty():
			_begin_reconnect()
		else:
			disconnect_online()
		return
	if connecting:
		connect_elapsed += delta
		var max_wait: float = HOSTED_CONNECT_TIMEOUT if url.begins_with("wss://") else CONNECT_TIMEOUT
		if reconnecting:
			max_wait = RECONNECT_ATTEMPT_TIMEOUT
		if connect_elapsed >= max_wait:
			if reconnecting:
				_begin_reconnect()
				return
			_notify("Online connection timed out; solo game remains available")
			disconnect_online(false)
			return
	if ready == WebSocketPeer.STATE_OPEN and connecting and not join_sent:
		join_sent = true
		var cls: String = game.player.class_id if game != null and game.player != null else "bellstaff"
		if chat_display_name.is_empty():
			chat_display_name = "Bellkeeper %03d" % randi_range(100, 999)
		var join_request := {"type": "join", "room": room, "name": chat_display_name, "class_id": cls, "cell": TRAINING_CELL, "look": _equipped_look(), "delta": true}
		if reconnecting and not resume_token.is_empty():
			join_request["resume"] = resume_token   # re-attach to our old seat; no second invite needed
		elif not invite_ticket.is_empty():
			join_request["ticket"] = invite_ticket
		_send(join_request)
	if ready != WebSocketPeer.STATE_OPEN:
		return
	while socket.get_available_packet_count() > 0:
		var value: Variant = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if value is Dictionary:
			_receive(value)
	if not connected:
		return
	equipment_check_clock += delta
	if equipment_check_clock >= 0.65:
		equipment_check_clock = 0.0
		var new_look: String = _equipped_look()
		if new_look != applied_look:
			_send({"type": "appearance", "look": new_look})
			applied_look = new_look
	_refresh_status()
	if is_instance_valid(self_avatar) and game != null:
		var camera: Camera3D = get_viewport().get_camera_3d()
		if camera != null:
			var anchor: Vector3 = self_avatar.global_position
			camera.global_position = camera.global_position.lerp(anchor + Vector3(0, 9.5, 17.0), 1.0 - exp(-6.0 * delta))
			camera.look_at(anchor + Vector3(0, 0.8, -0.6))
	tick += delta
	if tick >= SERVER_TICK:
		tick = 0.0
		var typing: bool = chat_typing()
		var d := Vector2(
			float(not typing and (Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))) - float(not typing and (Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))),
			float(not typing and (Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))) - float(not typing and (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
		).normalized()
		if d == Vector2.ZERO and not typing:
			d = preload("res://scripts/gamepad.gd").move().normalized()
		seq += 1
		_send({"type": "input", "seq": seq, "dx": d.x, "dz": d.y})

func _receive(data: Dictionary) -> void:
	match str(data.get("type", "")):
		"welcome":
			if data.get("id", "") is String and not str(data.id).is_empty():
				if data.get("cell", TRAINING_CELL) != TRAINING_CELL:
					_notify("Online map version mismatch")
					disconnect_online(false)
					return
				last_full.clear()   # a full snapshot follows every welcome
				var rejoined := reconnecting and bool(data.get("resumed", false)) and str(data.id) == peer_id
				peer_id = str(data.id)
				joined_cell = str(data.get("cell", TRAINING_CELL))
				resume_token = str(data.get("resume", ""))
				connecting = false
				connected = true
				if rejoined:
					# Same seat, same room: keep the scene, avatars and the paused solo game as they were.
					reconnecting = false
					reconnect_attempt = 0
					server_draining = false
					chat_messages.clear()   # the server replays room history after a welcome
					_notify("Reconnected to your Chorus room")
					return
				reconnecting = false
				reconnect_attempt = 0
				_build_cell(data)
				_enter_online_preview()
				applied_look = _equipped_look()
				_build_status()
				_build_chat()
				_notify("Online room joined (separate server combat preview)")
		"snapshot":
			_update_entities(data)
		"resume_token":
			var fresh: String = str(data.get("resume", ""))
			if not fresh.is_empty():
				resume_token = fresh
		"server_draining":
			server_draining = true
			_notify("The server is restarting; reconnecting automatically ...")
		"chat":
			_chat_receive(data)
		"chat_history":
			var history: Variant = data.get("messages", [])
			if history is Array:
				for entry in history:
					if entry is Dictionary:
						_chat_receive(entry)
		"event":
			var event_name: String = str(data.get("name", ""))
			if event_name == "bell_pulse":
				_pulse_effect(str(data.get("player_id", "")))
				_notify("Bell Pulse struck %d Discords" % int(data.get("hits", 0)))
			else:
				last_server_event = event_name.replace("_", " ").capitalize()
				_notify("Server Chorus: %s, wave %s" % [event_name, str(data.get("phase", ""))])
		"error":
			var error_code: String = str(data.get("code", "error"))
			if error_code == "server_draining":
				server_draining = true     # the server closes the socket next; _process then retries
				return
			if error_code in ["chat_duplicate", "chat_rate_limit", "invalid_chat"]:
				_notify({"chat_duplicate": "You just said that — give it a moment or rephrase", "chat_rate_limit": "Slow down a breath — chat is cooling down", "invalid_chat": "That message could not be sent"}[error_code])
				return
			_notify("Online server: " + error_code)
			if error_code == "resume_failed":
				_notify("Your seat has expired; rejoin with a fresh invite. Solo game remains available")
				disconnect_online(false)
			elif error_code == "invite_required":
				disconnect_online(false)

func _visual(name: String, kind: String, is_enemy := false, look_id := "") -> Node3D:
	var actor: Node3D = Visual.new()
	actor.configure(name, kind, is_enemy, look_id)
	add_child(actor)
	return actor

## Delta snapshots carry only what moves (positions, HP, facing). Rebuild a complete snapshot
## from the last full one; the server sends a full snapshot whenever anything static changes.
func _merge_delta(delta: Dictionary) -> Dictionary:
	if last_full.is_empty():
		return {}
	var merged: Dictionary = last_full.duplicate(true)
	merged["tick"] = delta.get("tick", merged.get("tick", 0))
	var players_by_id := {}
	for entry in merged.get("players", []):
		if entry is Dictionary:
			players_by_id[str(entry.get("id", ""))] = entry
	for entry in delta.get("players", []):
		if entry is Dictionary and players_by_id.has(str(entry.get("id", ""))):
			for key in entry:
				players_by_id[str(entry.id)][key] = entry[key]
	var event: Dictionary = merged.get("event", {})
	var delta_event: Dictionary = delta.get("event", {})
	event["status"] = delta_event.get("status", event.get("status", "idle"))
	event["phase"] = delta_event.get("phase", event.get("phase", -1))
	var enemies_by_id := {}
	for entry in event.get("enemies", []):
		if entry is Dictionary:
			enemies_by_id[str(entry.get("id", ""))] = entry
	for entry in delta_event.get("enemies", []):
		if entry is Dictionary and enemies_by_id.has(str(entry.get("id", ""))):
			for key in entry:
				enemies_by_id[str(entry.id)][key] = entry[key]
	merged["event"] = event
	last_full = merged
	return merged

func _update_entities(data: Dictionary) -> void:
	if bool(data.get("delta", false)):
		data = _merge_delta(data)
		if data.is_empty():
			return
	else:
		last_full = data.duplicate(true)
	if data.has("cell") and data.cell != TRAINING_CELL:
		_notify("Online snapshot map mismatch")
		disconnect_online(false)
		return
	authoritative_tick = maxi(authoritative_tick, int(data.get("tick", 0)))
	if not data.get("players", null) is Array or not data.get("event", null) is Dictionary:
		return
	players.clear()
	var visible_ids := {}
	for entry in data.players:
		if not entry is Dictionary or not entry.get("id", "") is String:
			continue
		var id: String = str(entry.id)
		if not entry.get("x", null) is float and not entry.get("x", null) is int:
			continue
		if not entry.get("z", null) is float and not entry.get("z", null) is int:
			continue
		players[id] = entry
		if id == peer_id:
			acknowledged_input = maxi(acknowledged_input, int(entry.get("ack_seq", -1)))
			if not is_instance_valid(self_avatar):
				self_avatar = _visual(str(entry.get("name", "Bellkeeper")), str(entry.get("class_id", "bellstaff")), false, str(entry.get("look", "")))
			self_avatar.apply_snapshot(entry)
			if str(entry.get("look", "")) != "":
				applied_look = str(entry.get("look", ""))
			continue
		visible_ids[id] = true
		if not ghosts.has(id):
			ghosts[id] = _visual(str(entry.get("name", "Bellkeeper")), str(entry.get("class_id", "bellstaff")), false, str(entry.get("look", "")))
		ghosts[id].apply_snapshot(entry)
	for id in ghosts.keys():
		if not visible_ids.has(id):
			ghosts[id].queue_free()
			ghosts.erase(id)
	event_state = data.event
	if data.get("noticeboard", null) is Dictionary:
		noticeboard = data.noticeboard
		if is_instance_valid(noticeboard_label):
			noticeboard_label.text = "Chimecross Noticeboard  %d/%d" % [int(noticeboard.get("progress", 0)), int(noticeboard.get("goal", 3))]
			if bool(noticeboard.get("complete", false)):
				noticeboard_label.text = "Chorus complete - thank you, Bellkeepers!"
	enemies.clear()
	var active_ids := {}
	var units: Variant = event_state.get("enemies", [])
	if units is Array:
		for entry in units:
			if not entry is Dictionary or not entry.get("id", "") is String:
				continue
			if not (entry.get("x", null) is float or entry.get("x", null) is int) or not (entry.get("z", null) is float or entry.get("z", null) is int):
				continue
			var id: String = str(entry.id)
			enemies[id] = entry
			active_ids[id] = true
			if not echoes.has(id):
				echoes[id] = _visual("Discord echo", str(entry.get("kind", "imp")), true)
			echoes[id].apply_snapshot(entry)
	for id in echoes.keys():
		if not active_ids.has(id):
			echoes[id].queue_free()
			echoes.erase(id)

func event_action() -> void:
	if not connected:
		return
	var state: String = str(event_state.get("status", "idle"))
	_send({"type": "action", "name": "next" if state == "ready" else "start"})

func attack_echo() -> void:
	if not connected or enemies.is_empty():
		return
	var self_pos := Vector2.ZERO
	if players.has(peer_id):
		self_pos = Vector2(float(players[peer_id].x), float(players[peer_id].z))
	var nearest: String = ""
	var distance := INF
	for id in enemies:
		var e: Dictionary = enemies[id]
		var d: float = self_pos.distance_to(Vector2(float(e.x), float(e.z)))
		if d < distance:
			distance = d
			nearest = id
	if nearest != "":
		_send({"type": "attack", "target_id": nearest})


func respawn_online() -> void:
	if connected and players.has(peer_id) and not bool(players[peer_id].get("alive", true)):
		_send({"type": "action", "name": "respawn"})

func bell_pulse() -> void:
	if connected:
		_send({"type": "ability", "name": "bell_pulse"})

func _cell_block(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.85
	part.material_override = material
	part.position = at
	cell_root.add_child(part)

func _build_cell(data: Dictionary) -> void:
	if cell_root != null:
		cell_root.queue_free()
	cell_root = Node3D.new()
	cell_root.name = "Training Cell - Server Geometry Preview"
	add_child(cell_root)
	var size: float = clampf(float(data.get("bounds", 12.0)), 2.0, 12.0)
	_cell_block(Vector3(0, -0.25, 0), Vector3(size * 2.0, 0.25, size * 2.0), Color("547547"))
	for entry in data.get("walls", []):
		if not entry is Dictionary:
			continue
		var x: float = clampf(float(entry.get("x", 0.0)), -size, size)
		var z: float = clampf(float(entry.get("z", 0.0)), -size, size)
		var hx: float = clampf(float(entry.get("hx", 0.0)), 0.1, size)
		var hz: float = clampf(float(entry.get("hz", 0.0)), 0.1, size)
		_cell_block(Vector3(x, 0.65, z), Vector3(hx * 2.0, 1.3, hz * 2.0), Color("8b785d"))
	for b in [-size, size]:
		_cell_block(Vector3(b, 0.3, 0), Vector3(0.25, 0.6, size * 2.0), Color("827762"))
		_cell_block(Vector3(0, 0.3, b), Vector3(size * 2.0, 0.6, 0.25), Color("827762"))
	# Render-only marker for the shared training-cell objective.
	_cell_block(Vector3(0, 1.05, -1.5), Vector3(2.0, 1.4, 0.16), Color("89714c"))
	noticeboard_label = Label3D.new()
	noticeboard_label.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	noticeboard_label.name = "Chimecross Community Noticeboard"
	noticeboard_label.text = "Chimecross Noticeboard - F3 to help"
	noticeboard_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	noticeboard_label.font_size = 28
	noticeboard_label.pixel_size = 0.008
	noticeboard_label.position = Vector3(0, 2.18, -1.5)
	cell_root.add_child(noticeboard_label)

func _pulse_effect(caster_id: String) -> void:
	var caster: Node3D
	if caster_id == peer_id:
		caster = self_avatar
	elif ghosts.has(caster_id):
		caster = ghosts[caster_id]
	if not is_instance_valid(caster):
		return
	var ring := MeshInstance3D.new()
	ring.name = "Network Bell Pulse"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.8
	torus.outer_radius = 1.05
	ring.mesh = torus
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.85, 0.48, 0.85)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = material
	ring.position = caster.position + Vector3(0, 0.22, 0)
	add_child(ring)
	var pulse_tween := create_tween()
	pulse_tween.set_parallel()
	pulse_tween.tween_property(ring, "scale", Vector3(4.5, 1.0, 4.5), 0.48)
	pulse_tween.tween_property(material, "albedo_color:a", 0.0, 0.48)
	pulse_tween.set_parallel(false)
	pulse_tween.tween_callback(ring.queue_free)

func _build_status() -> void:
	if is_instance_valid(status_panel):
		status_panel.queue_free()
	status_panel = CanvasLayer.new()
	status_panel.name = "Bellroot Online Status"
	status_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(status_panel)
	var backdrop := PanelContainer.new()
	backdrop.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	backdrop.position = Vector2(12, 12)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_child(backdrop)
	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color("f4e9c9"))
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(status_label)
	_refresh_status()

func _refresh_status() -> void:
	if not is_instance_valid(status_label):
		return
	var hp_text := "--"
	if players.has(peer_id):
		var me: Dictionary = players[peer_id]
		hp_text = "%d/%d" % [int(me.get("hp", 0)), int(me.get("max_hp", 100))]
	if reconnecting:
		status_label.text = "BELLROOT  ·  ONLINE PREVIEW\nConnection lost, reconnecting (%d/%d) ...\nYour seat is held briefly." % [reconnect_attempt + 1, RECONNECT_DELAYS.size()]
		return
	var event_kind: String = str(event_state.get("status", "idle")).capitalize()
	var phase_number: int = int(event_state.get("phase", -1)) + 1
	var peer_count: int = players.size()
	status_label.text = "BELLROOT  ·  ONLINE PREVIEW\n" + (
		"Chorus: %s · Wave %d/3\n" % [event_kind, clampi(phase_number, 0, 3)] +
		"Bellkeepers: %d/4  ·  HP: %s\n" % [peer_count, hp_text] +
		"F3 Board · F4 Pulse · F5 Revive · F6 Attack · F7 Chorus\n" +
		"F8 Leave · F9 Chat · Board %d/%d" % [int(noticeboard.get("progress", 0)), int(noticeboard.get("goal", 3))]
	)

## The offline game is intentionally paused in online preview. Handle hotkeys
## on this PROCESS_MODE_ALWAYS node so F3-F9 still work while connected.
func _input(event: InputEvent) -> void:
	if not connected or not event is InputEventKey or not event.pressed or event.echo:
		return
	var code: Key = event.physical_keycode
	var handled := true
	match code:
		KEY_F3:
			interact_noticeboard()
		KEY_F4:
			bell_pulse()
		KEY_F5:
			respawn_online()
		KEY_F6:
			attack_echo()
		KEY_F7:
			event_action()
		KEY_F8:
			disconnect_online()
		KEY_F9:
			toggle_chat()
		KEY_ESCAPE:
			if chat_typing():
				close_chat()
			else:
				handled = false
		_:
			handled = false
	if handled:
		get_viewport().set_input_as_handled()

func chat_typing() -> bool:
	return is_instance_valid(chat_input) and chat_input.has_focus()

func toggle_chat() -> void:
	if not connected:
		return
	if not is_instance_valid(chat_layer):
		_build_chat()
	if chat_typing():
		chat_input.release_focus()
	else:
		chat_panel.show()
		chat_input.grab_focus()

func close_chat() -> void:
	if is_instance_valid(chat_input):
		chat_input.release_focus()

func _build_chat() -> void:
	if is_instance_valid(chat_layer):
		chat_layer.queue_free()
	chat_layer = CanvasLayer.new()
	chat_layer.name = "Bellroot Shared Chat"
	chat_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(chat_layer)
	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_FULL_RECT)
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chat_layer.add_child(anchor)
	chat_panel = PanelContainer.new()
	chat_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	chat_panel.offset_left = 16
	chat_panel.offset_right = 405
	chat_panel.offset_top = -264
	chat_panel.offset_bottom = -16
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.19, 0.21, 0.86)
	style.border_color = Color("b9ac80")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(10)
	chat_panel.add_theme_stylebox_override("panel", style)
	anchor.add_child(chat_panel)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 5)
	chat_panel.add_child(contents)
	var header := HBoxContainer.new()
	contents.add_child(header)
	var title := Label.new()
	title.text = "Bellkeepers' Chorus"
	title.add_theme_color_override("font_color", Color("f3e0ac"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	chat_switch = Button.new()
	chat_switch.text = "Room"
	chat_switch.pressed.connect(_chat_switch_channel)
	header.add_child(chat_switch)
	chat_feed = RichTextLabel.new()
	chat_feed.bbcode_enabled = false
	chat_feed.scroll_following = true
	chat_feed.fit_content = false
	chat_feed.custom_minimum_size.y = 155
	chat_feed.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_feed.add_theme_color_override("default_color", Color("e5eacb"))
	contents.add_child(chat_feed)
	chat_input = LineEdit.new()
	chat_input.max_length = 180
	chat_input.placeholder_text = "Press F9 to chat; Enter sends"
	chat_input.text_submitted.connect(_chat_submit)
	contents.add_child(chat_input)
	_chat_redraw()

func _chat_switch_channel() -> void:
	chat_channel = "world" if chat_channel == "room" else "room"
	if is_instance_valid(chat_switch):
		chat_switch.text = "World" if chat_channel == "world" else "Room"
	_chat_redraw()

func _chat_submit(message: String) -> void:
	if not connected or message.strip_edges().is_empty():
		return
	_send({"type": "chat", "channel": chat_channel, "text": message.substr(0, 180)})
	chat_input.clear()
	chat_input.release_focus()

func _chat_receive(entry: Dictionary) -> void:
	var channel: String = str(entry.get("channel", "room"))
	if channel not in ["room", "world", "system"]:
		return
	var sender: String = str(entry.get("sender", "Bellkeeper")).substr(0, 22)
	var content: String = str(entry.get("text", "")).replace("\n", " ").replace("\r", " ").substr(0, 180)
	if content.is_empty():
		return
	chat_messages.append({"channel": channel, "sender": sender, "text": content})
	if chat_messages.size() > 50:
		chat_messages.pop_front()
	_chat_redraw()

func _chat_redraw() -> void:
	if not is_instance_valid(chat_feed):
		return
	var lines: PackedStringArray = []
	for entry in chat_messages:
		if entry.channel != chat_channel and entry.channel != "system":
			continue
		var mark: String = "[World] " if entry.channel == "world" else ("[System] " if entry.channel == "system" else "")
		lines.append(mark + str(entry.sender) + ": " + str(entry.text))
	if lines.size() > 20:
		lines = lines.slice(lines.size() - 20)
	chat_feed.text = "\n".join(lines)

func interact_noticeboard() -> void:
	if connected and not chat_typing():
		_send({"type": "interact", "target": "noticeboard"})
