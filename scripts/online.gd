extends Node3D
## OPTIONAL online developer preview. Does not replace the offline player, quests or saves.
## F8 connects/disconnects; F7 starts/advances server encounter; F6 attacks closest server echo.
## Server remains authoritative for network player and enemy positions.
const SERVER_TICK := 0.1
const CONNECT_TIMEOUT := 8.0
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
	return from_env if from_env != "" else "ws://127.0.0.1:3000/ws"

func _notify(message: String) -> void:
	if game != null and game.hud != null:
		game.hud.toast(message)
	else:
		print("[Bellroot Online] ", message)

func toggle() -> void:
	if connected or connecting:
		disconnect_online()
		return
	url = _url()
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
	_notify("Connecting to the online prototype ...")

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
	var was_active := connected or connecting
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Player left")
	socket = WebSocketPeer.new()
	connecting = false
	connected = false
	join_sent = false
	connect_elapsed = 0.0
	peer_id = ""
	applied_look = ""
	equipment_check_clock = 0.0
	last_server_event = "Awaiting Chorus"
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

func _process(delta: float) -> void:
	if not connecting and not connected:
		return
	socket.poll()
	var ready := socket.get_ready_state()
	if ready == WebSocketPeer.STATE_CLOSED:
		disconnect_online()
		return
	if connecting:
		connect_elapsed += delta
		if connect_elapsed >= CONNECT_TIMEOUT:
			_notify("Online connection timed out; solo game remains available")
			disconnect_online(false)
			return
	if ready == WebSocketPeer.STATE_OPEN and connecting and not join_sent:
		join_sent = true
		var cls: String = game.player.class_id if game != null and game.player != null else "bellstaff"
		_send({"type": "join", "room": room, "name": "Bellkeeper", "class_id": cls, "cell": TRAINING_CELL, "look": _equipped_look()})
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
		var d := Vector2(
			float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		).normalized()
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
				peer_id = str(data.id)
				joined_cell = str(data.get("cell", TRAINING_CELL))
				_build_cell(data)
				connecting = false
				connected = true
				_enter_online_preview()
				applied_look = _equipped_look()
				_build_status()
				_notify("Online room joined (separate server combat preview)")
		"snapshot":
			_update_entities(data)
		"event":
			var event_name: String = str(data.get("name", ""))
			if event_name == "bell_pulse":
				_pulse_effect(str(data.get("player_id", "")))
				_notify("Bell Pulse struck %d Discords" % int(data.get("hits", 0)))
			else:
				last_server_event = event_name.replace("_", " ").capitalize()
				_notify("Server Chorus: %s, wave %s" % [event_name, str(data.get("phase", ""))])
		"error":
			_notify("Online server: " + str(data.get("code", "error")))

func _visual(name: String, kind: String, is_enemy := false, look_id := "") -> Node3D:
	var actor: Node3D = Visual.new()
	actor.configure(name, kind, is_enemy, look_id)
	add_child(actor)
	return actor

func _update_entities(data: Dictionary) -> void:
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
	var event_kind: String = str(event_state.get("status", "idle")).capitalize()
	var phase_number: int = int(event_state.get("phase", -1)) + 1
	var peer_count: int = players.size()
	status_label.text = "BELLROOT  ·  ONLINE PREVIEW\n" + (
		"Chorus: %s · Wave %d/3\n" % [event_kind, clampi(phase_number, 0, 3)] +
		"Bellkeepers: %d/4  ·  HP: %s\n" % [peer_count, hp_text] +
		"F4 Pulse · F5 Revive · F6 Attack · F7 Chorus · F8 Leave"
	)
