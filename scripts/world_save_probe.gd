extends Node
## Asks the world server, from the title screen, for the saved hero of an account
## this browser already holds. It never enters the world: the server answers one
## `join` carrying `save_peek` with the save and closes the socket.
const SaveStore := preload("res://scripts/save_store.gd")
const TIMEOUT := 90.0   # a sleeping free server takes a while to wake
signal finished(found: bool)

var endpoint := ""
var hero := ""
var socket: WebSocketPeer
var sent := false
var waited := 0.0
var save_path := ""

static func hero_name(presence: Node) -> String:
	return str(presence._arg("world-name"))

func start(world_url: String, hero_name: String, path: String) -> void:
	endpoint = world_url
	hero = hero_name
	save_path = path
	socket = WebSocketPeer.new()
	socket.inbound_buffer_size = 1024 * 1024
	if socket.connect_to_url(endpoint) != OK:
		_finish.call_deferred(false)

func _process(delta: float) -> void:
	if socket == null:
		return
	waited += delta
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and not sent:
		var token: Variant = JavaScriptBridge.eval("(window.bellrootAuthToken && window.bellrootAuthToken()) || ''", true)
		if token is String and not token.is_empty():
			sent = socket.send_text(JSON.stringify({"type": "join", "save_peek": true, "name": hero, "oidc_token": token})) == OK
	while socket.get_available_packet_count() > 0:
		var data: Variant = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		# Anything but the peek answer (an older server, a refusal) ends the probe.
		var raw: Variant = data.get("data") if data is Dictionary and data.get("type") == "save_peek" else null
		var saved: Variant = JSON.parse_string(raw) if raw is String else null
		_finish(saved is Dictionary and SaveStore.valid(saved) and not SaveStore.available(save_path) and SaveStore.write(save_path, saved))
		return
	if state == WebSocketPeer.STATE_CLOSED or waited > TIMEOUT:
		_finish(false)

func _finish(found: bool) -> void:
	if socket == null:
		return
	socket.close()
	socket = null
	finished.emit(found)
	queue_free()
