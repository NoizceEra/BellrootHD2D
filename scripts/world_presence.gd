extends Node3D
## Shared *overworld presence* layer, distinct from existing training-room
## combat. Players share location and avatar appearance, not quests, loot or saves.
## Always-on on web (owner mandate 2026-12-18): bellroot.fun auto-connects as
## guest to DEFAULT_WORLD_URL on character select/continue, no link to click.
## Native stays opt-in (arg/env only) so QA isolation guards keep working.
const Visual := preload("res://scripts/online_visual.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
const ChatUI := preload("res://scripts/world_chat_ui.gd")
const EncounterUI := preload("res://scripts/world_encounter_ui.gd")
const DungeonUI := preload("res://scripts/world_dungeon_ui.gd")
const ConnectionUI := preload("res://scripts/world_connection_ui.gd")
const ProgressUI := preload("res://scripts/world_progression_ui.gd")
const BellUI := preload("res://scripts/world_bell_ui.gd")
const BellMarker := preload("res://scripts/world_bell_marker.gd")
const HOSTED_TIMEOUT := 90.0
## Proximity emotes (server allowlist in world_social.js EMOTES; keep in sync).
const EMOTE_COMMANDS := ["wave", "bow", "cheer", "clap", "laugh", "dance", "sit", "thank"]
const COMMANDS_NOTICE := "Commands: /who, /lfg note (or /lfg list, /lfg panel, /lfg off), /w Name message, /r message, /g message (guild chat), /mail, /invite Name, /accept, /readycheck (leader), /ready, /notready, /duel Name, /inspect Name, /title, /away note (or /back), /mark Name bell (leader), /marks, /ping help, /banner goal (leader pins it), /loot round (leader sets sharing), /roll need, /leave, /kick Name (leader), /promote Name (leader), /mute Name, /ignore Name, /note Name text, /events, /event remind N, /report Name spam, /emotes, /say phrase, /freechat on"
## Baked production world endpoint (free Render service bellroot-coop-alpha).
## Override per launch with --world-url=<wss://...> or BELLROOT_WORLD_URL;
## --world-url=off (or env "off") disables shared presence entirely.
const DEFAULT_WORLD_URL := "wss://bellroot-coop-alpha.onrender.com/world"
# This explicitly selected candidate is loopback-only until actual hosted
# auth, data recovery, device gates and owner promotion are approved.
const REALM_MODE := "persistent_realm_v1"
# Persistent admission is bounded separately from hosted guest behavior. ACKs
# must advance the actual sent input sequence (idle input is sent every 0.5s).
# Monotonic wall time also protects resumes after a suspended/background tab.
const REALM_ADMISSION_TIMEOUT_MS := 15000
const REALM_ACK_TIMEOUT_MS := 6000
static func launch_arg(name: String) -> String:
	var prefix := "--" + name + "="
	for args in [OS.get_cmdline_user_args(), OS.get_cmdline_args()]:
		for arg in args:
			if arg.begins_with(prefix): return arg.trim_prefix(prefix)
	return ""

static func realm_requested() -> bool:
	for args in [OS.get_cmdline_user_args(), OS.get_cmdline_args()]:
		for arg in args:
			if arg == "--realm-mode" or arg.begins_with("--realm-mode="): return true
	return false

static func realm_endpoint_allowed(url: String, web: bool, page_host: String = "") -> bool:
	var re := RegEx.new()
	re.compile("^ws://(127[.]0[.]0[.]1|localhost):([0-9]{1,5})/world$")
	var found := re.search(url)
	if found == null or int(found.get_string(2)) < 1 or int(found.get_string(2)) > 65535:
		return false
	return not web or page_host in ["127.0.0.1", "localhost"]

static func realm_welcome_valid(data: Dictionary) -> bool:
	return data.get("realm_mode") == REALM_MODE and data.get("map") == "chimecross" and data.get("movement_protocol") == "input_v1" and str(data.get("id", "")).begins_with("acct_") and not data.has("guest_session") and _feature(data, REALM_MODE) and _feature(data, "character_storage_v1") and _feature(data, "oidc_identity_v1") and not _feature(data, "cloud_save_v1")

var persistent_mode := realm_requested()
var realm_ready := false
var realm_selected := false
var realm_bound_account := ""
var realm_bound_character := ""
var realm_pending_character := ""
var realm_stopped := false
var realm_selected_calling := ""
var realm_watchdog_deadline_msec := 0
var realm_watchdog_ack_seq := -1

func _realm_token_valid(token: String) -> bool:
	return not token.is_empty() and token.length() < 8000

func _realm_stop(detail: String) -> void:
	realm_stopped = true
	socket.close(1000, "Persistent realm unavailable")
	_clear()
	retry_remaining = -1.0
	_set_link("realm_blocked", detail)
	_warn("Realm paused. Return to title and sign in again; local archive untouched.")

func realm_watchdog_expired(now_msec: int) -> bool:
	return persistent_mode and realm_watchdog_deadline_msec > 0 and now_msec >= realm_watchdog_deadline_msec

func realm_can_play() -> bool:
	return persistent_mode and realm_ready and connected and not awaiting_character and server_input_mode and not realm_watchdog_expired(Time.get_ticks_msec())

func _realm_record_ack(seq: int, now_msec: int) -> void:
	# Repeated, future, or pre-admission ACKs must not keep a stalled link alive.
	if not persistent_mode or not realm_ready or realm_watchdog_expired(now_msec):
		return
	if seq <= realm_watchdog_ack_seq or seq < 1 or seq > input_sequence:
		return
	realm_watchdog_ack_seq = seq
	realm_watchdog_deadline_msec = now_msec + REALM_ACK_TIMEOUT_MS

func _realm_retry_timeout() -> void:
	var message := "Realm sync stopped; reconnecting" if realm_ready else "Realm admission timed out; reconnecting"
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Persistent realm timeout")
	_clear()
	_retry_later()
	_warn(message + ". Movement paused; local archive untouched.")

func realm_join_packet(token: String, name: String, calling: String) -> Dictionary:
	if not _realm_token_valid(token):
		return {}
	# Only Chimecross presence, shared encounters and party/chat. No legacy
	# saves, local appearance/bag/position or expanded economy are submitted.
	return {"type":"join", "realm_mode":REALM_MODE, "oidc_token":token,
		"name":name, "class_id":calling, "map":"chimecross",
		"movement_protocol":"input_v1", "batch_movement":true,
		"extended_skills":true}

func realm_pick(rows: Array, desired: String) -> String:
	# Reconnect must keep the exact selected character. Initial login must
	# match the requested name, never silently enter another character.
	var ids: Array[String] = []
	for entry in rows:
		if not entry is Dictionary: return ""
		var id := str(entry.get("character_id", ""))
		if id.is_empty() or id in ids: return ""
		ids.append(id)
	if not realm_bound_character.is_empty():
		return realm_bound_character if realm_bound_character in ids else ""
	for entry in rows:
		if str(entry.get("handle", "")).to_lower() == desired.to_lower():
			return str(entry.get("character_id", ""))
	return ""


static func resolve_endpoint(arg_url: String, env_url: String, web: bool) -> String:
	var chosen := arg_url if not arg_url.is_empty() else env_url
	if chosen == "off":
		return ""
	if not chosen.is_empty():
		return chosen
	return DEFAULT_WORLD_URL if web else ""

## Packet-field coercion (mirrors world_social_ui): a corrupt or
## version-skewed packet must never abort a notice render halfway —
## typed Array/Dictionary assignment and int()/bool() throw SCRIPT
## ERRORs on wrong-typed values. Malformed fields normalize to
## empty/default; well-formed packets render exactly as before.
static func _rows(value: Variant) -> Array:
	return value if value is Array else []
static func _dict(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}
static func _dict_rows(value: Variant) -> Array:
	return _rows(value).filter(func(row): return row is Dictionary)
static func _feature(data: Dictionary, name: String) -> bool:
	return name in _rows(data.get("features"))
static func _flag(value: Variant, fallback: bool = false) -> bool:
	if value is bool: return value
	if value is int or value is float: return value != 0
	return fallback
static func _num(value: Variant, fallback: int = 0) -> int:
	if value is int: return value
	if value is float: return int(value) if is_finite(value) else fallback
	if value is bool: return 1 if value else 0
	if value is String and value.is_valid_int(): return value.to_int()
	return fallback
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
var living_view: Node3D
var living_enabled := false
var regional_suspended := false
var unsupported_region := ""
var settlement_enabled:=false
var settlement_view:Node3D

func settlement_open()->bool:
	return is_instance_valid(settlement_view) and settlement_view.is_open()

func _clear_settlement()->void:
	if is_instance_valid(settlement_view):
		settlement_view.close()
		settlement_view.queue_free()
	settlement_view=null

func _attach_settlement()->void:
	if not settlement_enabled or joined_map!="chimecross" or is_instance_valid(settlement_view):return
	settlement_view=preload("res://scripts/world_settlement_view.gd").new()
	add_child(settlement_view)
	settlement_view.requested.connect(func(packet:Dictionary):_send(packet))
	settlement_view.kitchen_requested.connect(func():
		if not economy_enabled or awaiting_character:return
		_attach_economy()
		economy_ui.tabs.select(2)
		economy_ui.show_panel())

var economy_ui: CanvasLayer
var economy_enabled := false
var marketplace_enabled:=false
var commission_enabled:=false
var lebellia_calendar:Dictionary={}
var social_ui: CanvasLayer
var social_enabled := false
var ignore_enabled := false # friends_ignore_v1: ignore list in the friends panel
var friend_notes_enabled := false # friend_notes_v1: private per-friend note (/note Name text), owner-only
var friend_notes: Dictionary = {} # handle -> own note, from last social_state, for /note Name readback
## All-ages chat (server safety_filter.js): when the server runs safe chat,
## typing is off until the player turns it on for this session.
var safe_chat := false
var free_chat := false
var chat_phrases: Dictionary = {} # phrase id -> words, from the server
var muted_peer_ids: Dictionary = {} # peer id -> true, from chat_mute_ack (guest/session mutes)
var ignored_handles: Dictionary = {} # lowercased handle -> true, from social_state mutes
var blocked_handles: Dictionary = {} # lowercased handle -> true, from social_state blocks
var housing_enabled:=false
var guild_hall_enabled:=false
var housing_pending:=false
var housing_deadline:=0
var home_ui:CanvasLayer
var home_previous_pause:=false

func home_active()->bool:
	return is_instance_valid(home_ui)

## True while the player is typing in the shared chat dock. Movement
## polling must ignore WASD/arrows then, or chatting walks the frog.
func chat_typing()->bool:
	return is_instance_valid(chat_ui) and chat_ui.entry != null and chat_ui.entry.has_focus()

func _close_home()->void:
	housing_pending=false
	housing_deadline=0
	if not home_active():return
	home_ui.queue_free()
	home_ui=null
	get_tree().paused=home_previous_pause
	motion.reset()
	last_ack_seq=-1
	last_ack_msec=0

func _request_home(packet:Dictionary)->void:
	var guild:bool=packet.get("type","")=="guild_hall_enter"
	if not (guild_hall_enabled if guild else housing_enabled) or housing_pending or home_active() or not connected or awaiting_character:return
	var door:=Vector2(21,-177.4) if guild else Vector2(-9,12)
	var here:Vector3=game.player.global_position
	if game.in_combat() or _map_id()!=("cloudgrove" if guild else "chimecross") or Vector2(here.x,here.z).distance_to(door)>3.0:
		if is_instance_valid(social_ui):social_ui.notice("Approach Windwrights Guild in Cloudgrove, outside combat." if guild else "Approach Bellkeeper Cottage in Chimecross, outside combat.")
		return
	if cloud_pending:
		if is_instance_valid(social_ui):social_ui.notice("Save synchronizing; try again shortly.")
		return
	housing_pending=true
	housing_deadline=Time.get_ticks_msec()+12000
	_send(packet)
var meet_ticket := ""
var meet_region := ""
var dungeon_ui: CanvasLayer
var dungeons_enabled := false
var encounter_ui: CanvasLayer
var encounter_actor: Node3D
var connection_ui: CanvasLayer
var progression_ui: CanvasLayer
var shared_collection:Dictionary={}
var bell_ui: CanvasLayer
var bell_marker: Node3D
var bell_state: Dictionary = {}
var encounter_state: Dictionary = {}
var peer_names: Dictionary = {}
var picked_peer_id := "" # peer clicked/tapped for the player menu; id, not name, so duplicate names still work
var pending_party_invite := ""
var pending_party_invite_expires_at := 0.0
var party_member_count := 0
var party_members: Array = [] # last party_state roster (id/name/online); /kick + /promote resolve away members from here
var party_leader_id := ""
var ready_check_enabled := false # ready_check_v1: leader /readycheck, members /ready or /notready
var pending_ready_check := "" # active check id we were asked about; "" = none
var duel_enabled := false # duel_v1: cozy opt-in tap-sparring (/duel Name, first to 3 gentle taps)
var pending_duel_challenge := "" # incoming challenge id awaiting /duel accept|decline
var pending_duel_expires_at := 0.0
var duel_opponent_name := "" # set while a duel is running, for /duel tap notices
var last_whisper_from_id := "" # /r replies to the last incoming whisper sender
var last_whisper_from_name := ""
var mail_enabled := false # mail_v1: offline letters via /mail (server store, bounded)
var guild_presence_enabled := false # guild_presence_v1: roster online/last-seen + login notices
var guild_motd_enabled := false # guild_motd_v1: guild message of the day (/motd, login notice, guild tab)
var guild_events_enabled := false # guild_events_v1: guild event board (/events, /event post|cancel|rsvp)
var guild_event_remind_enabled := false # guild_event_remind_v1: /event remind N pings signed-up guildmates (poster/officer)
var guild_event_ids: Array = [] # board ids from last /events list, for /event cancel|rsvp N
# Event board search (client-only, session-only, guild_events_filter_v1):
# the query from "/events <word>" is kept locally, never sent — the same
# guild_events list packet goes out and already-received events are
# narrowed on render, keeping their original numbers so /event
# rsvp|remind|cancel N still points at the same event. Consumed by the
# list it was typed for, so a later plain /events is never filtered.
var guild_event_filter_query := ""
var who_enabled := false # who_v1: /who server-wide online list (guests too)
var who_names: Dictionary = {} # id -> name from last /who, for /w resolution only
var lfg_enabled := false # lfg_v1: /lfg looking-for-group board (guests too, in-memory server-side)
var lfg_names: Dictionary = {} # id -> name from last /lfg list, for /invite + /w resolution
var inspect_enabled := false # inspect_v1: /inspect Name profile card (nearby or party, silent)
var titles_enabled := false # titles_v1: /title list/choose/clear, server-authored labels only
var peer_titles: Dictionary = {} # id -> title label, for nameplates
var away_enabled := false # away_status_v1: /away [note] + /back, session-only
var peer_away: Dictionary = {} # id -> true while away, for nameplates
var self_away := false # wave 90: own away state from the server ack, drives the Away/Back button label
var markers_enabled := false # party_markers_v1: leader /mark Name bell|leaf|star|moon|acorn|feather
var party_markers: Dictionary = {} # member id -> marker id, from party_markers (names only)
const PARTY_MARKER_IDS := ["bell", "leaf", "star", "moon", "acorn", "feather"]
var loot_enabled := false # loot_rules_v1: leader /loot free|round|needgreed, /loot next, /roll need|greed|pass
var party_loot_rule := "free_for_all" # last party_loot_rule rule id (agreement only; server rewards unchanged)
var party_loot_turn_name := "" # round-robin next-pick holder name, "" when not applicable
var ping_enabled := false # party_ping_v1: /ping here|help|look|ready|wait|go, preset signals only
var banner_enabled := false # party_banner_v1: leader /banner <goal>, /banner shows, /banner clear
var party_banner := "" # last party_banner text (session-only goal line, "" = none)
var party_banner_by := "" # banner setter name, "" when no banner
const PARTY_PING_KINDS := ["here", "help", "look", "ready", "wait", "go"]
const PARTY_PING_LABELS := {"here": "over here", "help": "help, please", "look": "look at this", "ready": "ready when you are", "wait": "wait a moment", "go": "let's go"}
var mail_ids: Array = [] # letter ids from the last /mail list, for /mail read|delete N
var mail_unread := 0 # unread letters, drives the chat mail badge
var server_input_mode := false
var input_sequence := 0
var last_server_position := Vector2.ZERO
var shared_skills_enabled := false
var extended_skills_enabled := false
var appearance_enabled := false
var field_wardrobe_enabled := false
var shared_wardrobe_owned: Array = []
var shared_wardrobe_locked: Array = []
var last_sent_look := ""
var companion_visual_enabled:=false
var chorling_authority:=false
var chorling_forms_enabled:=false
var shared_chorlings:Dictionary={}
var chorling_ready_at:=0
func shared_companion()->String:
	return str(shared_chorlings.get("active","")) if chorling_authority and uses_authoritative_movement() else ""
func equip_shared_chorling(id:String)->void:
	if chorling_authority and uses_authoritative_movement():
		_send({"type":"chorling_equip","companion":id})
func shared_chorling_awakened(id:String)->bool:
	if not chorling_forms_enabled or not chorling_authority or not uses_authoritative_movement():return false
	for entry in shared_chorlings.get("roster",[]):
		if entry.get("id","")==id:
			var form:Variant=entry.get("awakening_preview",null)
			return form is Dictionary and form.get("available",false)==true and form.get("selected",false)==true
	return false
func select_shared_chorling_form(id:String,awakened:bool)->void:
	if chorling_forms_enabled and chorling_authority and uses_authoritative_movement():
		_send({"type":"chorling_form","companion":id,"awakened":awakened})
func command_shared_chorling()->bool:
	if not chorling_authority or not uses_authoritative_movement() or shared_companion()=="":
		return game._deny("Choose an earned shared Chorling first")
	if Time.get_ticks_msec()<chorling_ready_at:
		return game._deny("Shared Chorling is recharging")
	if is_instance_valid(living_view) and not str(living_view.target_id).is_empty():
		_send({"type":"living_support","target_id":str(living_view.target_id),"action":"chorling"})
		return true
	if shared_skills_enabled and int(encounter_state.get("hp",0))>0:
		_send({"type":"encounter_support","action":"chorling"})
		return true
	return game._deny("Engage a shared encounter first")
func _shared_chorling_state(data:Dictionary)->void:
	shared_chorlings=data.duplicate(true)
	if is_instance_valid(game.hud.windows) and game.hud.windows.visible and game.hud.windows.mode in ["companions","tamer"]:
		game.hud.windows.redraw.call_deferred()

var last_sent_companion:="?"
var appearance_elapsed := 0.0
var last_ack_msec := 0
var last_ack_seq := -1
const MotionSync := preload("res://scripts/world_motion_sync.gd")
var motion := MotionSync.new()
var ui_refresh_elapsed := 0.1
var link_refresh_elapsed := 1.0
var reconnect_attempts := 0
var retry_remaining := -1.0
## Always-on: reconnect forever with capped backoff (free-tier cold starts
## and deploys drop sockets; local play continues meanwhile).
const RECONNECT_MAX_DELAY := 60.0
## Guest-account session (token supplied by the web page). Without a token, or after any
## account failure, the client keeps the original anonymous presence behaviour.
var auth_declined := false
var authed := false
var awaiting_character := false
var create_attempts := 0
const MAX_CREATE_ATTEMPTS := 4
## character_cooldown is transient (server attempt window): resend the
## last create/select packet a few times instead of demoting to guest.
var character_retry_packet := {}
var character_retry_remaining := 0.0
var character_retry_count := 0
## save_rate_limited on the initial save_get likewise: retry the read
## instead of silently losing cloud sync for the session.
var save_retry_remaining := 0.0
var save_retry_count := 0

## Cloud save: the server copy is the account's save. The device keeps its own copy only
## when it is a continuation of the server's (offline play since the last sync); anything
## replaced is kept beside the save as ".replaced". Only SaveStore.valid() data is applied.
const SaveStore := preload("res://scripts/save_store.gd")
const CLOUD_INTERVAL := 20.0
var cloud_ready := false
var cloud_blocked := false
var cloud_pending := false
var large_cloud_save := false
var cloud_revision := 0
var cloud_uploaded_stamp := -1
var cloud_pending_stamp := 0
var cloud_elapsed := 0.0
var cloud_character := ""
var cloud_rejected := false

func _cloud_reset() -> void:
	cloud_ready = false
	cloud_blocked = false
	cloud_pending = false
	cloud_revision = 0
	cloud_uploaded_stamp = -1
	cloud_elapsed = 0.0
	cloud_rejected = false

func _cloud_received(data: Dictionary) -> void:
	if persistent_mode: return
	cloud_revision = int(data.get("revision", 0))
	cloud_pending = false
	var raw: Variant = data.get("data", null)
	if not raw is String:
		cloud_ready = true      # nothing stored yet; the first checkpoint uploads the local save
		return
	var parsed: Variant = JSON.parse_string(str(raw))
	if not SaveStore.valid(parsed):
		cloud_blocked = true
		push_warning("Cloud save failed validation; sync paused")
		return
	var server_stamp := int(parsed.get("saved_at", int(float(data.get("updated_at", 0)) / 1000.0)))
	var local: Dictionary = SaveStore.read(game.save_path)
	var fresh: bool = game.fresh_journey() or local.is_empty()
	var refused := cloud_rejected
	cloud_rejected = false
	if not fresh and not refused:
		if _same_save(local, parsed):
			cloud_uploaded_stamp = server_stamp
			cloud_ready = true
			_mark_synced(server_stamp)
			return
		if _local_is_ahead(int(local.get("saved_at", 0)), server_stamp):
			cloud_ready = true      # offline progress: upload it and let the server judge
			return
	if not fresh:
		_keep_replaced_save()
	if SaveStore.write(game.save_path, parsed) and game.load_game():
		cloud_uploaded_stamp = server_stamp
		cloud_ready = true
		_mark_synced(server_stamp)
		if refused:
			_warn("That progress did not match the server's copy; the saved journey was restored")
		else:
			_warn("Cloud save loaded")
		return
	cloud_blocked = true

func _sync_path() -> String:
	return game.save_path + ".sync"

func _sync_state() -> Dictionary:
	if not FileAccess.file_exists(_sync_path()):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_sync_path()))
	return parsed if parsed is Dictionary else {}

## `sent` is the stamp of the last checkpoint this device pushed or applied, so a lost
## save_ok does not make this device's own upload look like another device's.
func _mark_synced(sent: int, revision := -1) -> void:
	var file := FileAccess.open(_sync_path(), FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"character": cloud_character,
		"revision": cloud_revision if revision < 0 else revision, "sent": sent}))
	file.close()

func _local_is_ahead(local_stamp: int, server_stamp: int) -> bool:
	if local_stamp <= server_stamp:
		return false
	var sync := _sync_state()
	if sync.is_empty():
		return true      # a browser save from before server saves: offer it once
	if str(sync.get("character", "")) != cloud_character:
		return false      # another account's journey on this device
	return int(sync.get("revision", -1)) == cloud_revision or int(sync.get("sent", -1)) == server_stamp

func _same_save(local: Dictionary, server: Dictionary) -> bool:
	var other := server.duplicate()
	other.erase("_checksum")
	return SaveStore._canonical(local) == SaveStore._canonical(other)

func _keep_replaced_save() -> void:
	var file := FileAccess.open(game.save_path + ".replaced", FileAccess.WRITE)
	if file != null:
		file.store_string(FileAccess.get_file_as_string(game.save_path))
		file.close()

func _save_rejected(data: Dictionary) -> void:
	cloud_pending = false
	cloud_ready = false
	cloud_revision = int(data.get("revision", cloud_revision))
	if cloud_revision == 0:
		cloud_blocked = true      # nothing on the server to restore
		_warn("This save could not be added to your account. It is still on this device.")
		return
	cloud_rejected = true
	_send({"type": "save_get"})

func _cloud_tick(delta: float) -> void:
	if persistent_mode: return
	if not cloud_ready or cloud_blocked or cloud_pending or awaiting_character or not authed:
		return
	cloud_elapsed += delta
	if cloud_elapsed < CLOUD_INTERVAL:
		return
	cloud_elapsed = 0.0
	var local: Dictionary = SaveStore.read(game.save_path)
	if local.is_empty() or game.fresh_journey():
		return
	var stamp := int(local.get("saved_at", 0))
	if stamp <= cloud_uploaded_stamp:
		return
	var payload:={"type":"save_put","data":JSON.stringify(local),"base_revision":cloud_revision}
	var wire:=JSON.stringify(payload)
	var max_bytes:=640*1024 if large_cloud_save else 9216
	if wire.to_utf8_buffer().size()>max_bytes:
		cloud_blocked=true
		_warn("Cloud checkpoint exceeds this server's limit. Local progress remains safe.")
		return
	if socket.get_current_outbound_buffered_amount()>=8192:
		return
	cloud_pending_stamp=stamp
	_mark_synced(stamp)
	cloud_pending=socket.send_text(wire)==OK

## Server-verified rewards (Sentinel, Harmony Bell) are real progress: grant them to the
## local journey once, then checkpoint so the cloud save carries them. The server's receipt
## ledger already dedupes by mutation; `duplicate` replays and repeated revisions are ignored.
var applied_rewards := {}

func _apply_server_reward(data: Dictionary) -> void:
	if persistent_mode: return # Only verified progression_state can render ledger values.
	if joined_map=="willowmere_fen" or str(data.get("scope", "")) != "verified_character" or bool(data.get("duplicate", false)):
		return
	if game == null or game.player == null or not game.started:
		return
	var key := str(data.get("receipt_id", ""))
	if key.is_empty():
		key = "%s:%s" % [str(data.get("source", "")), str(data.get("revision", ""))]
	if applied_rewards.has(key):
		return
	applied_rewards[key] = true
	var earned: Dictionary = data.get("earned", {})
	var xp := clampi(int(earned.get("xp", 0)), 0, 1000)
	var coins := clampi(int(earned.get("coins", 0)), 0, 1000)
	if xp > 0:
		game.player.gain_xp(xp)
	if coins > 0:
		game.flags.coins = int(game.flags.coins) + coins
	game.save_game()

## Fresh access token from the hosting page (web) or --world-token (native tests).
## Account sessions work on every map; the server owns movement on each.
func _auth_token() -> String:
	if auth_declined or joined_map == "":
		return ""
	if OS.has_feature("web"):
		var value: Variant = JavaScriptBridge.eval("(window.bellrootAuthToken && window.bellrootAuthToken()) || ''", true)
		return str(value) if value is String else ""
	return _arg("world-token")

func _companion_look()->String:
	var id:=str(game.flags.get("companion",""))
	return id if id in game.flags.get("chorlings",[]) else ""

func _equipped_look() -> String:
	if game == null or game.player == null or not game.player.has_method("look_id"):
		return ""
	var current := str(game.player.look_id())
	if not current.begins_with("look:"):
		return ""
	var sections:=current.split("|",true,1)
	var parts:=sections[0].trim_prefix("look:").split(".")
	if parts.size()<3:
		return ""
	var base:="look:%s.%s.%s" % [parts[0].get_slice("~",0),parts[1].get_slice("~",0),parts[2].get_slice("~",0)]
	if field_wardrobe_enabled and sections.size()==2 and not sections[1].is_empty():
		var slots := sections[1].split(",")
		for i in range(slots.size()):
			if slots[i] in shared_wardrobe_locked:
				slots[i] = ""
		if not ",".join(slots).replace(",","").is_empty():
			return base+"|"+",".join(slots)
	return base

func _join_request() -> Dictionary:
	if persistent_mode:
		var packet := realm_join_packet(_auth_token(), identity, realm_selected_calling if not realm_selected_calling.is_empty() else str(game.player.class_id))
		authed = not packet.is_empty()
		return packet
	var request := {"type":"join","name":identity,"class_id":str(game.player.class_id),"map":joined_map,"look":_equipped_look(),"regional_combat":true,"dungeons":true,"social":true,"shared_housing":true,"guild_hall":true,"economy":true,"living_world":true,"spatial_dungeon":true,"batch_movement":true,"field_wardrobe":true,"tactics":true,"field_guide":true}
	request["settlements"]=true
	request["lebellia"]=true
	request["marketplace"]=true
	request["willowmere"]=true
	request["companion_visual"]=true
	request["chorling_authority"]=true
	request["chorling_forms"]=true
	request["extended_skills"]=true
	request["companion"]=_companion_look()
	if joined_map=="willowmere_fen":
		request["movement_protocol"]="input_v1"
	if free_chat:
		request["free_chat"] = true
	var token := _auth_token()
	if not token.is_empty() and token.length() < 8000:
		request["oidc_token"] = token
		if not meet_ticket.is_empty() and joined_map == meet_region:
			request["meet_ticket"] = meet_ticket
			meet_ticket = ""
		authed = true
		return request
	authed = false
	server_input_mode = _arg("world-movement") == "input_v1"
	if server_input_mode:
		request["movement_protocol"] = "input_v1"
	if not guest_session.is_empty():
		request["session"] = guest_session
	return request

func _fall_back_to_guest(reason: String) -> void:
	if persistent_mode:
		_realm_stop("Account admission unavailable")
		return
	# Account path failed (bad token, storage down, name conflicts…): keep playing anonymously.
	push_warning("World account unavailable (%s); continuing as guest" % reason)
	auth_declined = true
	authed = false
	awaiting_character = false
	socket.close(1000, "account fallback")
	_clear()
	reconnect_attempts = 0
	_retry_later()

func _create_character() -> void:
	if create_attempts >= MAX_CREATE_ATTEMPTS:
		_fall_back_to_guest("character name unavailable")
		return
	var handle := identity if create_attempts == 0 else "%s%d" % [identity.left(14), randi_range(10, 9999)]
	create_attempts += 1
	character_retry_packet = {"type":"character_create","handle":handle,"calling":str(game.player.class_id)}
	_send(character_retry_packet)

func _set_link(state: String, detail: String) -> void:
	if connection_ui != null and is_instance_valid(connection_ui):
		connection_ui.update_state(state, detail)

func uses_authoritative_movement() -> bool:
	if persistent_mode: return realm_can_play()
	return connected and server_input_mode and not awaiting_character and not home_active() and not housing_pending and _map_id()==joined_map

func _connection_detail() -> String:
	var age := Time.get_ticks_msec() - last_ack_msec
	if server_input_mode:
		if last_ack_msec == 0 or age > 3500:
			return "Sync delayed / %d FPS" % Engine.get_frames_per_second()
		if motion.rtt_ms>=0.0:
			return "%d ms sync / %d FPS" % [roundi(motion.rtt_ms),Engine.get_frames_per_second()]
		return "Syncing / %d FPS" % Engine.get_frames_per_second()
	return "%d nearby / %d FPS" % [peers.size(),Engine.get_frames_per_second()]


const Fen:=preload("res://scripts/willowmere_fen.gd")
var fen_requested:=false
func fen_vault_active()->bool:
	return fen_active() and is_instance_valid(dungeon_ui) and str(dungeon_ui.state.get("phase","")) in ["runes","combat","checkpoint"]

func fen_active()->bool:
	return connected and joined_map=="willowmere_fen" and living_enabled and server_input_mode and not awaiting_character

func toggle_fen()->void:
	if not Fen.holds(game.player.global_position) or Fen.phase(game.flags)!=3 or Fen.patrol(game.flags):
		game._deny("Finish the local Listening Waters chapter and any patrol first")
		return
	if game.in_combat():
		game._deny("Leave combat before changing expedition")
		return
	if not fen_requested and resolve_endpoint(_arg("world-url"), OS.get_environment("BELLROOT_WORLD_URL"), OS.has_feature("web")).is_empty():
		game._deny("Shared world is not configured")
		return
	fen_requested=not fen_requested
	unsupported_region=""
	retry_remaining=-1.0
	reconnect_attempts=0
	if connected or connecting:
		socket.close(1000,"Fen mode changed")
		_clear()
	regional_suspended=false
	if fen_requested:
		activate()
		_warn("Joining the shared Fen expedition. Solo patrols remain separate.")
	else:
		regional_suspended=true
		_warn("Returning to the local Fen")

var joined_map := ""
# -1 unknown until handshake; 0 old server; 1 expanded geometry supported.
var silverwind_support := -1
var map_check := 1.0

## Shared so friends can see each other, but nothing there is server-run: doors and
## lifts move the hero, so the client reports its position instead of being steered.
const STORY_MAPS := ["willowmere", "underroot", "great_plains"]

## Each map is its own pool of players; the server shards a full map into instances.
func _map_id() -> String:
	if persistent_mode: return "chimecross"
	if game == null or game.player == null:
		return "chimecross"
	var p: Vector3=game.player.global_position
	if preload("res://scripts/hinterland_data.gd").local_only(p) or load("res://scripts/lebellia_outskirts.gd").at(p)!="" or load("res://scripts/lebellia_ring.gd").at(p)!="":return ""
	if preload("res://scripts/lebellia.gd").holds(p):return "lebellia"
	if Fen.holds(p):
		return "willowmere_fen" if fen_requested and Fen.phase(game.flags)==3 and not Fen.patrol(game.flags) else "willowmere"
	if preload("res://scripts/willowmere.gd").holds(p):return "willowmere"
	if preload("res://scripts/underroot/routes.gd").at(p)!="":return "underroot"
	if preload("res://scripts/underroot/great_plains_story.gd").holds(p) or preload("res://scripts/underroot/windgrass_story.gd").holds(p):return "great_plains"
	if Cloudgrove.holds(p):
		# Older backends end at Driftglass Quay. Enter the extension locally
		# instead of repeatedly pulling players back over its bridge.
		if silverwind_support==0 and p.x>=109.75:
			return ""
		return "cloudgrove"
	if p.x>=110.5 and p.x<=169.5 and p.z>=-49.5 and p.z<=-0.5:
		return "reedmarsh"
	if p.x>=-34 and p.x<=34 and p.z>=-34 and p.z<=34:
		return "chimecross"
	return ""

func _retry_later() -> void:
	retry_remaining = minf(RECONNECT_MAX_DELAY, 2.0 * pow(2.0, reconnect_attempts))
	reconnect_attempts += 1
	_set_link("realm_retry" if persistent_mode else "reconnecting", "Retry %d · realm stays paused" % reconnect_attempts if persistent_mode else "Retry %d · local play continues" % reconnect_attempts)
const SESSION_FILE := "user://bellroot_world_guest.json"

func _restore_guest() -> void:
	if persistent_mode: return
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
	if persistent_mode: return
	if token.is_empty() or token.length() > 1024:
		return
	guest_session = token
	var file := FileAccess.open(SESSION_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"endpoint": endpoint, "token": token}))

func _forget_guest() -> void:
	if persistent_mode: return
	guest_session = ""
	if FileAccess.file_exists(SESSION_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_FILE))

func _arg(name: String) -> String:
	var prefix := "--" + name + "="
	# Native Godot launches often use the "--" user-argument separator.
	# The HTML5 Engine.startGame({args: [...]}) bootstrap can supply these
	# flags as ordinary command-line arguments instead. Handle both paths.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	for arg in OS.get_cmdline_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return ""

func activate() -> void:
	if connected or connecting or game == null or game.player == null or realm_stopped:
		return
	if persistent_mode:
		endpoint = _arg("world-url")
		if connection_ui == null or not is_instance_valid(connection_ui):
			connection_ui = ConnectionUI.new()
			add_child(connection_ui)
		var page_host := str(JavaScriptBridge.eval("location.hostname", true)) if OS.has_feature("web") else ""
		if _arg("realm-mode") != REALM_MODE or not realm_endpoint_allowed(endpoint, OS.has_feature("web"), page_host):
			_realm_stop("Isolated realm configuration required")
			return
		joined_map = "chimecross"
		if not _realm_token_valid(_auth_token()):
			_realm_stop("Authenticated realm token required")
			return
	else:
		endpoint = resolve_endpoint(_arg("world-url"), OS.get_environment("BELLROOT_WORLD_URL"), OS.has_feature("web"))
	if endpoint.is_empty():
		return
	if _map_id().is_empty() or _map_id()==unsupported_region:
		regional_suspended=true
		return
	regional_suspended=false
	if not persistent_mode and OS.has_feature("web") and not endpoint.begins_with("wss://"):
		_warn("Shared world needs a secure connection")
		return
	if not endpoint.begins_with("wss://") and not endpoint.begins_with("ws://"):
		return
	if connection_ui == null or not is_instance_valid(connection_ui):
		connection_ui = ConnectionUI.new()
		add_child(connection_ui)
	_set_link("realm_wait" if persistent_mode else "connecting", "Authorizing account realm" if persistent_mode else "Establishing shared-world connection")
	_restore_guest()
	server_input_mode = persistent_mode or _arg("world-movement") == "input_v1"
	input_sequence = 0
	motion.reset()
	if persistent_mode:
		# Explicit name on the in-game account title wins over remembered
		# browser preview names. Never create a random name on a refusal.
		identity = str(game.flags.get("player_name", ""))
	else:
		identity = _arg("world-name")
		if not identity.is_valid_identifier() or identity.length() > 20 or identity.length() < 2:
			# Player-chosen name first; generated handle only as fallback.
			identity = preload("res://scripts/player_name.gd").handle(game.flags.get("player_name", "")) if game != null else ""
		if identity == "Bellkeeper":
			identity = "Bellkeeper_%03d" % randi_range(100, 999)
	socket = WebSocketPeer.new()
	socket.inbound_buffer_size=1024*1024
	socket.outbound_buffer_size=1024*1024
	if socket.connect_to_url(endpoint) != OK:
		_retry_later()
		if reconnect_attempts <= 3:
			_warn("Could not reach shared-world service; retrying")
		return
	connecting = true
	joined = false
	elapsed = 0.0
	if persistent_mode:
		realm_watchdog_deadline_msec = Time.get_ticks_msec() + REALM_ADMISSION_TIMEOUT_MS
		realm_watchdog_ack_seq = -1

# /report packet: the handle always rides along, so if they logged
# off (or log off before the packet lands) the server resolves the
# handle against known characters instead of refusing the report.
# Ambiguous/offline names send handle-only; the server refuses
# generically when no such character exists (guests stay
# unreportable by name).
static func _report_packet(report_name: String, report_reason: String, target_id: String) -> Dictionary:
	var packet := {"type": "chat_report", "handle": report_name, "reason": report_reason}
	if not target_id.is_empty():
		packet["target_id"] = target_id
	return packet

func _peer_id_for_name(name: String) -> String:
	var found := ""
	for source in [peer_names, lfg_names]:
		for id in source.keys():
			if str(source[id]).to_lower() == name.to_lower() and str(id) != found:
				if not found.is_empty():
					return ""
				found = str(id)
	return found

## True when 2+ known peers share this display name (handle-addressed
## social actions could then hit the wrong account).
func _name_ambiguous(name: String) -> bool:
	var seen := {}
	for source in [peer_names, lfg_names]:
		for id in source.keys():
			if str(source[id]).to_lower() == name.to_lower():
				seen[str(id)] = true
	return seen.size() > 1

# /inspect resolves nearby names plus party roster and last /who (party
# members can be inspected at any distance; the server refuses the rest
# generically). Unique match only, like _peer_id_for_name.
func _inspect_id_for_name(name: String) -> String:
	var found := _peer_id_for_name(name)
	var candidates: Dictionary = {}
	for member in party_members:
		if member is Dictionary and bool(member.get("online", false)):
			candidates[str(member.get("id", ""))] = str(member.get("name", ""))
	for id in who_names.keys():
		candidates[str(id)] = str(who_names[id])
	for id in candidates.keys():
		if str(candidates[id]).to_lower() == name.to_lower() and str(id) != found:
			if not found.is_empty():
				return ""
			found = str(id)
	return found

# Split "/w <Name> <message>" by longest known-name prefix, so names with
# spaces work. Candidates: nearby/chat-seen peers plus online party roster
# (whispers reach party members at any distance). Returns [id, text] or []
# when no unique online player matches or the message is empty.
func _resolve_whisper(rest: String) -> Array:
	var candidates: Dictionary = {}
	for id in peer_names.keys():
		if str(id) != peer_id:
			candidates[str(id)] = str(peer_names[id])
	for member in party_members:
		if member is Dictionary and bool(member.get("online", false)) and str(member.get("id", "")) != peer_id:
			candidates[str(member.get("id", ""))] = str(member.get("name", ""))
	for id in who_names.keys():
		if str(id) != peer_id and not candidates.has(str(id)):
			candidates[str(id)] = str(who_names[id])
	for id in lfg_names.keys():
		if str(id) != peer_id and not candidates.has(str(id)):
			candidates[str(id)] = str(lfg_names[id])
	var best_id := ""
	var best_name := ""
	var ambiguous := false
	for id in candidates.keys():
		var pname: String = candidates[id]
		if pname.is_empty() or rest.length() <= pname.length():
			continue
		if rest.substr(0, pname.length()).to_lower() == pname.to_lower() and rest[pname.length()] == " ":
			if pname.length() > best_name.length():
				best_id = id
				best_name = pname
				ambiguous = false
			elif pname.length() == best_name.length() and id != best_id:
				ambiguous = true
	if best_id.is_empty() or ambiguous:
		return []
	var text := rest.substr(best_name.length()).strip_edges()
	return [best_id, text] if not text.is_empty() else []

# Parse "/mail", "/mail list", "/mail send Name text", "/mail read N",
# "/mail delete N", "/mail report N reason", "/guild roster" (and
# "/roster"). Returns {} for
# anything else so ordinary chat is untouched. Handles are single tokens
# (server HANDLE rule), so the first word after send is the recipient.
func _parse_mail_command(message: String) -> Dictionary:
	if message in ["/guild roster", "/roster"]:
		return {"action": "roster"}
	if message in ["/mail", "/mail list"]:
		return {"action": "list"}
	if message.begins_with("/mail send "):
		var rest := message.trim_prefix("/mail send ").strip_edges()
		var split := rest.find(" ")
		if split <= 0:
			return {"action": "usage"}
		var handle := rest.substr(0, split)
		var text := rest.substr(split + 1).strip_edges()
		if text.is_empty():
			return {"action": "usage"}
		return {"action": "send", "handle": handle, "text": text}
	if message.begins_with("/mail report "):
		var parts := message.trim_prefix("/mail report ").strip_edges().split(" ", false)
		if parts.size() != 2 or not parts[0].is_valid_int() or int(parts[0]) < 1 or not (parts[1] in ["spam","harassment","abuse","other"]):
			return {"action": "usage"}
		return {"action": "report", "index": int(parts[0]), "reason": parts[1]}
	for verb in ["read", "delete"]:
		if message.begins_with("/mail " + verb + " "):
			var number := message.trim_prefix("/mail " + verb + " ").strip_edges()
			if not number.is_valid_int() or int(number) < 1:
				return {"action": "usage"}
			return {"action": verb, "index": int(number)}
	if message == "/mail" or message.begins_with("/mail "):
		return {"action": "usage"}
	return {}

# One event against the board search. "mine" matches events you are
# signed up for; anything else is a case-insensitive substring of
# title, when, note, poster, or a going name. The event id is never
# matched or shown, so a search cannot probe hidden identifiers.
static func guild_event_matches(ev: Dictionary, query: String) -> bool:
	var q := query.strip_edges().to_lower()
	if q.is_empty():
		return true
	if q == "mine":
		return _flag(ev.get("rsvped"))
	for field in ["title", "when", "note", "by"]:
		if str(ev.get(field, "")).to_lower().contains(q):
			return true
	for name in _rows(ev.get("rsvps")):
		if str(name).to_lower().contains(q):
			return true
	return false

func _submit_chat(channel: String, message: String) -> void:
	if message in ["/help", "/commands"]:
		chat_ui.show_notice(COMMANDS_NOTICE)
		return
	if message == "/field":
		if living_enabled:
			_attach_living()
			living_view.toggle_panel()
			if living_view.panel.visible:
				_send({"type":"living_get"})
		return
	if message in ["/gather","/attune"]:
		if living_enabled and living_view != null and not living_view.site_id.is_empty():
			_send({"type":"living_gather" if message=="/gather" else "living_attune","site_id":living_view.site_id})
		return
	if message=="/marketplace":
		if marketplace_enabled and economy_enabled and not awaiting_character:
			_attach_economy()
			economy_ui.tabs.select(economy_ui._market_tab())
			economy_ui.show_panel()
			economy_ui._render()
		elif chat_ui!=null:chat_ui.show_notice("Player marketplace is not enabled on this server.")
		return
	if message in ["/inventory", "/market", "/craft", "/trade"]:
		if economy_enabled and not awaiting_character:
			_attach_economy()
			economy_ui.tabs.select(["/inventory","/market","/craft","/trade"].find(message))
			economy_ui.show_panel()
		else:
			chat_ui.show_notice("Shared economy requires verified character storage.")
		return
	if message.begins_with("/trade "):
		_request_trade(message.trim_prefix("/trade ").strip_edges())
		return
	if message=="/commission" or message.begins_with("/commission "):
		if commission_enabled and economy_enabled and not awaiting_character:
			var handle:=message.trim_prefix("/commission").strip_edges()
			if handle.is_empty():
				_attach_economy()
				economy_ui.tabs.select(4)
				economy_ui.show_panel()
			else:
				_request_commission(handle)
		elif chat_ui!=null:chat_ui.show_notice("Commissions need a verified character and a newer shared-world server.")
		return
	if message in ["/friends", "/guild", "/social"]:
		if not open_social_section("guild" if message=="/guild" else "friends") and is_instance_valid(chat_ui):
			chat_ui.show_notice("Friends and guilds require a verified account and enabled social storage.")
		return
	if message.begins_with("/g "):
		_send({"type":"social_guild_chat","text":message.trim_prefix("/g ").strip_edges()})
		return
	if message == "/motd" or message.begins_with("/motd ") or message == "/guild motd" or message.begins_with("/guild motd "):
		if not guild_motd_enabled:
			if is_instance_valid(chat_ui): chat_ui.show_notice("Guild message of the day needs a verified account and a newer shared-world server.")
			return
		var motd_text := message.trim_prefix("/guild motd").trim_prefix("/motd").strip_edges()
		if motd_text.is_empty():
			_send({"type":"guild_motd"})
		elif motd_text.to_lower() == "clear":
			_send({"type":"social_action","action":"guild_motd","text":""})
		else:
			_send({"type":"social_action","action":"guild_motd","text":motd_text})
		return
	if message == "/events" or message.begins_with("/events ") or message == "/event" or message.begins_with("/event "):
		if not guild_events_enabled:
			if is_instance_valid(chat_ui): chat_ui.show_notice("The guild event board needs a verified account and a newer shared-world server.")
			return
		var rest := message.trim_prefix("/events").trim_prefix("/event").strip_edges()
		if rest.is_empty() or rest == "list" or rest.begins_with("list "):
			guild_event_filter_query = rest.trim_prefix("list").strip_edges().substr(0, 40)
			_send({"type":"guild_events","action":"list"})
		elif rest.begins_with("post "):
			var parts := rest.trim_prefix("post ").split("|")
			if parts.size() < 2 or parts.size() > 3:
				chat_ui.show_notice("Post with /event post Title | when | optional note — e.g. /event post Lantern run | Saturday dusk | bring tea")
			else:
				_send({"type":"guild_events","action":"post","title":parts[0].strip_edges(),"when":parts[1].strip_edges(),"note":parts[2].strip_edges() if parts.size() == 3 else ""})
		elif rest.begins_with("cancel ") or rest.begins_with("rsvp ") or rest.begins_with("remind "):
			var verb := "cancel" if rest.begins_with("cancel ") else ("remind" if rest.begins_with("remind ") else "rsvp")
			if verb == "remind" and not guild_event_remind_enabled:
				chat_ui.show_notice("Event reminders need a newer shared-world server.")
				return
			var index := int(rest.trim_prefix(verb + " ").strip_edges()) - 1
			if index < 0 or index >= guild_event_ids.size():
				chat_ui.show_notice("No event #%d in your last /events list — run /events first" % (index + 1))
			else:
				_send({"type":"guild_events","action":verb,"id":int(guild_event_ids[index])})
		elif rest in ["post", "cancel", "rsvp", "remind"]:
			chat_ui.show_notice("Guild events: /events [word|mine], /event post Title | when | note, /event rsvp N, /event remind N, /event cancel N")
		else:
			guild_event_filter_query = rest.substr(0, 40)
			_send({"type":"guild_events","action":"list"})
		return
	var mail_command := _parse_mail_command(message)
	if not mail_command.is_empty():
		if not mail_enabled:
			chat_ui.show_notice("Mail and guild presence require a verified account and enabled social storage.")
			return
		match str(mail_command.get("action", "")):
			"list":
				_send({"type":"mail_list"})
			"send":
				_send({"type":"mail_send","handle":str(mail_command.handle),"text":str(mail_command.text)})
			"read", "delete", "report":
				var index := int(mail_command.get("index", 0)) - 1
				if index < 0 or index >= mail_ids.size():
					chat_ui.show_notice("No letter #%d in your last /mail list" % int(mail_command.get("index", 0)))
				elif mail_command.action == "report":
					# Report before deleting: the server captures the
					# stored letter itself, sender online or not.
					_send({"type":"mail_report","id":str(mail_ids[index]),"reason":str(mail_command.get("reason", "other"))})
				else:
					_send({"type":"mail_read" if mail_command.action == "read" else "mail_delete","id":str(mail_ids[index])})
			"roster":
				_send({"type":"guild_presence"})
			_:
				chat_ui.show_notice("Mail: /mail list, /mail send Name message, /mail read N, /mail delete N, /mail report N spam|harassment|abuse|other")
		return
	if message == "/vault":
		if dungeons_enabled:
			_send({"type":"dungeon_open"})
		else:
			chat_ui.show_notice("Party vaults are available in Chimecross and the shared Fen.")
		return
	if message == "/quests":
		if progression_ui != null and is_instance_valid(progression_ui):
			progression_ui.toggle_ledger()
		return
	if message in ["/gear", "/loot"]:
		if progression_ui != null and is_instance_valid(progression_ui):
			progression_ui.toggle_ledger()
		else:
			chat_ui.show_notice("Shared inventory is not loaded yet.")
		return
	if message.begins_with("/w ") or message.begins_with("/whisper "):
		var rest := message.trim_prefix("/whisper " if message.begins_with("/whisper ") else "/w ").strip_edges()
		var resolved := _resolve_whisper(rest)
		if resolved.is_empty():
			chat_ui.show_notice("Whisper not sent — use /w Name message, with a player who is online in the shared world")
			return
		_send({"type":"chat","channel":"whisper","target_id":resolved[0],"text":resolved[1]})
		return
	if message.begins_with("/r "):
		var reply := message.trim_prefix("/r ").strip_edges()
		if last_whisper_from_id.is_empty() or reply.is_empty():
			chat_ui.show_notice("No whisper to reply to yet — use /w Name message")
			return
		_send({"type":"chat","channel":"whisper","target_id":last_whisper_from_id,"text":reply})
		return
	if message.begins_with("/invite "):
		var target_id := _peer_id_for_name(message.trim_prefix("/invite ").strip_edges())
		if target_id.is_empty():
			chat_ui.show_notice("Nearby player not found or name ambiguous")
			return
		_send({"type":"party_invite","target_id":target_id})
		return
	if message == "/accept":
		if pending_party_invite.is_empty():
			chat_ui.show_notice("No pending party invitation")
			return
		# Server invites live 30s; don't spend a round-trip (and a confusing
		# generic error) accepting one that has already lapsed.
		if _expire_party_invite():
			return
		_send({"type":"party_accept","invite_id":pending_party_invite})
		_clear_party_invite()
		return
	if message == "/decline":
		if pending_party_invite.is_empty():
			chat_ui.show_notice("No pending party invitation")
			return
		if _expire_party_invite():
			return
		_send({"type":"party_decline","invite_id":pending_party_invite})
		_clear_party_invite()
		chat_ui.show_notice("Party invitation declined")
		return
	if message.begins_with("/kick ") or message.begins_with("/promote "):
		var promote := message.begins_with("/promote ")
		var member_name := message.trim_prefix("/promote " if promote else "/kick ").strip_edges()
		var member_id := ""
		var ambiguous := false
		for member in party_members:
			if member is Dictionary and str(member.get("name", "")).to_lower() == member_name.to_lower():
				if not member_id.is_empty():
					ambiguous = true
				member_id = str(member.get("id", ""))
		if member_id.is_empty() or ambiguous:
			chat_ui.show_notice("Party member not found or name ambiguous")
			return
		_send({"type":"party_promote" if promote else "party_kick","target_id":member_id})
		return
	if message == "/leave":
		_send({"type":"party_leave"})
		return
	if message in ["/readycheck", "/ready", "/notready"]:
		if not ready_check_enabled:
			chat_ui.show_notice("Ready checks need a newer shared-world server — try again after it updates")
		elif message == "/readycheck":
			_send({"type":"party_ready_check","action":"start"})
		elif pending_ready_check.is_empty():
			chat_ui.show_notice("No ready check is running — the party leader starts one with /readycheck")
		else:
			_send({"type":"party_ready_check","action":"respond","ready":message == "/ready"})
		return
	if message == "/duel" or message.begins_with("/duel "):
		var duel_rest := message.trim_prefix("/duel").strip_edges()
		if not duel_enabled:
			chat_ui.show_notice("Friendly duels need a newer shared-world server — try again after it updates")
		elif duel_rest.is_empty() or duel_rest == "help":
			chat_ui.show_notice("Friendly tap-sparring (no harm, no loot — first to 3 gentle taps): /duel Name to challenge a nearby player, /duel accept or /duel decline, /duel tap up close, /duel leave to stop")
		elif duel_rest == "accept" or duel_rest == "decline":
			if _expire_duel_challenge():
				return
			if pending_duel_challenge.is_empty():
				chat_ui.show_notice("No duel challenge is waiting — challenge a nearby player with /duel Name")
			else:
				_send({"type":"duel","action":duel_rest,"challenge_id":pending_duel_challenge})
				pending_duel_challenge = ""
				pending_duel_expires_at = 0.0
				if duel_rest == "decline":
					chat_ui.show_notice("Duel challenge declined — no hard feelings")
			_refresh_duel_buttons()
		elif duel_rest == "tap":
			if duel_opponent_name.is_empty():
				chat_ui.show_notice("No duel is running — challenge a nearby player with /duel Name")
			else:
				_send({"type":"duel","action":"tap"})
		elif duel_rest == "leave":
			_send({"type":"duel","action":"leave"})
		else:
			var duel_target_id := _peer_id_for_name(duel_rest)
			if duel_target_id.is_empty() or duel_target_id == peer_id:
				chat_ui.show_notice("Nearby player not found or name ambiguous — duels need someone close by")
			else:
				_send({"type":"duel","action":"challenge","target_id":duel_target_id})
		return
	if message == "/marks" or message == "/mark" or message.begins_with("/mark "):
		if not markers_enabled:
			chat_ui.show_notice("Party markers need a newer shared-world server — try again after it updates")
			return
		var mark_rest := message.trim_prefix("/marks" if message == "/marks" else "/mark").strip_edges()
		if mark_rest.is_empty() or mark_rest == "list":
			_send({"type":"party_marker","action":"list"})
			return
		if mark_rest == "clearall":
			_send({"type":"party_marker","action":"clear_all"})
			return
		if mark_rest == "help":
			chat_ui.show_notice("Party markers (leader tags, follow the bell): /mark Name bell|leaf|star|moon|acorn|feather, /mark Name clear, /mark clearall, /marks to list. Anyone can clear their own marker.")
			return
		# "/mark <Name> <marker|clear>" — marker is the last word, so names
		# with spaces still resolve against the party roster.
		var split_at := mark_rest.rfind(" ")
		if split_at <= 0:
			chat_ui.show_notice("Use /mark Name bell (or leaf, star, moon, acorn, feather), /mark Name clear, or /marks")
			return
		var mark_name := mark_rest.substr(0, split_at).strip_edges()
		var mark_id := mark_rest.substr(split_at + 1).strip_edges().to_lower()
		if mark_id != "clear" and not mark_id in PARTY_MARKER_IDS:
			chat_ui.show_notice("Markers are bell, leaf, star, moon, acorn, or feather — or clear")
			return
		var mark_target := ""
		var mark_ambiguous := false
		for member in party_members:
			if member is Dictionary and str(member.get("name", "")).to_lower() == mark_name.to_lower():
				if not mark_target.is_empty():
					mark_ambiguous = true
				mark_target = str(member.get("id", ""))
		if mark_target.is_empty() or mark_ambiguous:
			chat_ui.show_notice("Party member not found or name ambiguous — markers tag your party")
			return
		if mark_id == "clear":
			_send({"type":"party_marker","action":"clear","target_id":mark_target})
		else:
			_send({"type":"party_marker","action":"set","target_id":mark_target,"marker":mark_id})
		return
	if message == "/ping" or message.begins_with("/ping "):
		if not ping_enabled:
			chat_ui.show_notice("Party pings need a newer shared-world server — try again after it updates")
			return
		var ping_rest := message.trim_prefix("/ping").strip_edges().to_lower()
		if ping_rest in ["?", "kinds", "list"]:
			chat_ui.show_notice("Party ping (a preset signal to your party, no typing needed): /ping here, /ping help, /ping look, /ping ready, /ping wait, or /ping go — or tap the Ping button beside Chat while in a party. Plain /ping means over here.")
			return
		var ping_kind: String = {"": "here", "over": "here", "sos": "help", "see": "look", "move": "go"}.get(ping_rest, ping_rest)
		if not ping_kind in PARTY_PING_KINDS:
			chat_ui.show_notice("Pings are here, help, look, ready, wait, or go — try /ping ?")
			return
		_send({"type": "party_ping", "kind": ping_kind})
		return
	if message == "/banner" or message.begins_with("/banner "):
		if not banner_enabled:
			chat_ui.show_notice("Party banners need a newer shared-world server — try again after it updates")
			return
		var banner_rest := message.trim_prefix("/banner").strip_edges()
		if banner_rest.is_empty() or banner_rest.to_lower() in ["show", "list"]:
			_send({"type": "party_banner", "action": "list"})
		elif banner_rest.to_lower() in ["help", "?"]:
			chat_ui.show_notice("Party banner is the leader's pinned goal for the group: /banner shows it, leader sets /banner Rootside errands, slow pace (80 characters, no links), /banner clear takes it down. Joiners see it with the roster.")
		elif banner_rest.to_lower() in ["clear", "off", "none"]:
			_send({"type": "party_banner", "action": "clear"})
		else:
			_send({"type": "party_banner", "action": "set", "text": banner_rest})
		return
	if message.begins_with("/loot ") or message == "/roll" or message.begins_with("/roll "):
		if not loot_enabled:
			chat_ui.show_notice("Party loot rules need a newer shared-world server — try again after it updates")
			return
		if message == "/roll" or message.begins_with("/roll "):
			var roll_rest := message.trim_prefix("/roll").strip_edges().to_lower()
			if roll_rest in ["need", "greed", "pass"]:
				_send({"type":"party_loot","action":"roll","choice":roll_rest})
			else:
				chat_ui.show_notice("When loot is need/greed: /roll need, /roll greed, or /roll pass — the server rolls 1-100 for the party to see")
			return
		var loot_rest := message.trim_prefix("/loot").strip_edges().to_lower()
		if loot_rest in ["list", "rules", "show"]:
			_send({"type":"party_loot","action":"list"})
		elif loot_rest == "help":
			chat_ui.show_notice("Party loot is your sharing agreement (server rewards still go to everyone nearby): leader sets /loot free, /loot round (take turns — /loot next passes the pick), or /loot needgreed (then /roll need|greed|pass). /loot rules shows the current rule.")
		elif loot_rest == "next":
			_send({"type":"party_loot","action":"next"})
		elif loot_rest in ["free", "ffa", "freeforall", "free-for-all"]:
			_send({"type":"party_loot","action":"set","rule":"free_for_all"})
		elif loot_rest in ["round", "roundrobin", "round-robin", "turns"]:
			_send({"type":"party_loot","action":"set","rule":"round_robin"})
		elif loot_rest in ["needgreed", "need-greed", "need"]:
			_send({"type":"party_loot","action":"set","rule":"need_greed"})
		else:
			chat_ui.show_notice("Use /loot rules, /loot free, /loot round, /loot needgreed, /loot next, or /loot help")
		return
	if message == "/inspect" or message.begins_with("/inspect ") or message == "/profile" or message.begins_with("/profile "):
		if not inspect_enabled:
			chat_ui.show_notice("Player profiles need a newer shared-world server — try again after it updates")
			return
		var inspect_rest := message.trim_prefix("/profile" if message.begins_with("/profile") else "/inspect").strip_edges()
		if inspect_rest.is_empty():
			_send({"type":"inspect","target_id":peer_id})
			return
		var inspect_target_id := _inspect_id_for_name(inspect_rest)
		if inspect_target_id.is_empty():
			chat_ui.show_notice("Player not found or name ambiguous — inspect someone nearby, a party member, or run /who first")
		else:
			_send({"type":"inspect","target_id":inspect_target_id})
		return
	if message.begins_with("/mute ") or message.begins_with("/unmute "):
		var unmute := message.begins_with("/unmute ")
		var prefix := "/unmute " if unmute else "/mute "
		var target_id := _peer_id_for_name(message.trim_prefix(prefix).strip_edges())
		if target_id.is_empty():
			chat_ui.show_notice("Player not found or name is ambiguous")
			return
		_send({"type":"chat_mute","target_id":target_id,"muted":not unmute})
		return
	if message.begins_with("/ignore ") or message.begins_with("/unignore "):
		var unignore := message.begins_with("/unignore ")
		var ignore_name := message.trim_prefix("/unignore " if unignore else "/ignore ").strip_edges()
		if ignore_name.is_empty() or ignore_name.contains(" "):
			chat_ui.show_notice("Use /ignore Name or /unignore Name — it works even while they are offline")
			return
		if not ignore_enabled:
			chat_ui.show_notice("The ignore list needs a verified account on a newer shared-world server — /mute Name still works nearby")
			return
		_send({"type":"social_action","action":"unmute" if unignore else "mute","handle":ignore_name})
		return
	if message == "/note" or message.begins_with("/note "):
		if not friend_notes_enabled:
			chat_ui.show_notice("Friend notes need a verified account on a newer shared-world server")
			return
		var note_rest := message.trim_prefix("/note").strip_edges()
		var note_name := note_rest.get_slice(" ", 0)
		var note_text := note_rest.trim_prefix(note_name).strip_edges()
		if note_name.is_empty():
			chat_ui.show_notice("Use /note Name your private note (only you see it), /note Name to read it, /note Name clear to remove it")
		elif note_text.is_empty():
			var held := str(friend_notes.get(note_name, ""))
			chat_ui.show_notice("Note for %s: %s" % [note_name, held] if not held.is_empty() else "No note for %s yet — /note %s your private note (only you see it)" % [note_name, note_name])
		elif note_text.to_lower() == "clear":
			_send({"type":"social_action","action":"friend_note","handle":note_name,"text":""})
		elif note_text.length() > 120:
			chat_ui.show_notice("Friend notes keep to 120 characters — shorten it a little")
		else:
			_send({"type":"social_action","action":"friend_note","handle":note_name,"text":note_text})
		return
	if message.begins_with("/report "):
		# Reason is the last word; everything before it is the name, so
		# names containing spaces stay reportable.
		var rest := message.trim_prefix("/report ").strip_edges()
		var split_at := rest.rfind(" ")
		var report_name := rest.left(split_at).strip_edges() if split_at > 0 else ""
		var report_reason := rest.substr(split_at + 1) if split_at > 0 else ""
		if report_name.is_empty() or not (report_reason in ["spam","harassment","abuse","other"]):
			chat_ui.show_notice("Use /report Name spam|harassment|abuse|other")
			return
		# Handle always rides along: if they logged off (or log off
		# before the packet lands) the server resolves the handle
		# against known characters instead of refusing the report.
		# Ambiguous online names still send handle-only; the server
		# refuses generically when no such character exists.
		_send(_report_packet(report_name, report_reason, _peer_id_for_name(report_name)))
		return
	if message == "/title" or message.begins_with("/title ") or message == "/titles":
		if not titles_enabled:
			chat_ui.show_notice("Player titles need a newer shared-world server — try again after it updates")
			return
		var title_rest := message.trim_prefix("/titles" if message == "/titles" else "/title").strip_edges().to_lower()
		if title_rest.is_empty() or title_rest == "list":
			_send({"type":"title","action":"list"})
		elif title_rest in ["clear", "off", "none"]:
			_send({"type":"title","action":"clear"})
		else:
			# Accept the label as typed ("bell friend") or the id; the
			# server only ever honours its own allowlisted ids.
			_send({"type":"title","action":"set","title":title_rest.replace(" ", "_").replace("-", "_")})
		return
	if message == "/away" or message.begins_with("/away ") or message == "/back" or message == "/afk" or message.begins_with("/afk "):
		if not away_enabled:
			chat_ui.show_notice("Away status needs a newer shared-world server — try again after it updates")
			return
		if message == "/back":
			_send({"type":"away","action":"clear"})
			return
		var away_rest := message.trim_prefix("/afk" if message.begins_with("/afk") else "/away").strip_edges()
		if away_rest in ["clear", "off", "back"]:
			_send({"type":"away","action":"clear"})
		elif away_rest.length() > 80:
			chat_ui.show_notice("Keep your away note under 80 characters — /away making tea")
		else:
			_send({"type":"away","action":"set","note":away_rest})
		return
	if message == "/who" or message.begins_with("/who "):
		if not who_enabled:
			chat_ui.show_notice("The online list needs a newer shared-world server — try again after it updates")
			return
		var filter := message.trim_prefix("/who").strip_edges()
		if filter.length() > 20:
			chat_ui.show_notice("Use /who, or /who name-or-region to filter the online list")
			return
		_send({"type":"who"} if filter.is_empty() else {"type":"who","filter":filter})
		return
	if message == "/lfg" or message.begins_with("/lfg ") or message == "/lfglist" or message.begins_with("/lfglist "):
		if not lfg_enabled:
			chat_ui.show_notice("Looking for group needs a newer shared-world server — try again after it updates")
			return
		var rest := message.trim_prefix("/lfglist" if message.begins_with("/lfglist") else "/lfg").strip_edges()
		if rest == "panel":
			if not open_social_section("group"):
				chat_ui.show_notice("The group board opens once you are in the shared world")
			return
		if message.begins_with("/lfglist") or rest.is_empty() or rest == "list" or rest.begins_with("list "):
			var filter := rest.trim_prefix("list").strip_edges()
			if filter.length() > 20:
				chat_ui.show_notice("Use /lfg list, or /lfg list name-region-or-note to filter seekers")
				return
			_send({"type":"lfg","action":"list"} if filter.is_empty() else {"type":"lfg","action":"list","filter":filter})
		elif rest in ["off", "clear"]:
			_send({"type":"lfg","action":"clear"})
		elif rest.length() > 80:
			chat_ui.show_notice("Keep your looking-for-group note under 80 characters — e.g. /lfg Harmony Bell run")
		else:
			_send({"type":"lfg","action":"set","note":rest})
		return
	if message == "/freechat" or message.begins_with("/freechat "):
		var choice := message.trim_prefix("/freechat").strip_edges()
		if choice in ["on", "off"]:
			free_chat = choice == "on"
			_send({"type":"chat_mode","free":free_chat})
		else:
			chat_ui.show_notice("Typed chat is off to keep everyone safe. Ask a grown-up, then use /freechat on. /freechat off turns it off again.")
		return
	if message == "/say" or message.begins_with("/say "):
		var phrase := message.trim_prefix("/say").strip_edges().to_lower()
		if chat_phrases.has(phrase):
			_send({"type":"chat","channel":channel,"phrase":phrase})
		else:
			chat_ui.show_notice("Set phrases: /say " + ", /say ".join(PackedStringArray(chat_phrases.keys())) if not chat_phrases.is_empty() else "Set phrases need a newer shared-world server")
		return
	if message == "/emotes":
		chat_ui.show_notice("Emotes (nearby players see them): /wave, /bow, /cheer, /clap, /laugh, /dance, /sit, /thank — or tap Emote beside Chat. Add a name to aim one, e.g. /wave Fern")
		return
	var emote_parts: Array = message.trim_prefix("/").split(" ", false) if message.begins_with("/") else []
	var emote_word: String = str(emote_parts[0]).to_lower() if not emote_parts.is_empty() else ""
	if emote_word in EMOTE_COMMANDS:
		var rest := message.substr(emote_word.length() + 1).strip_edges()
		if rest.is_empty():
			_send({"type":"emote","emote":emote_word})
		else:
			var target_id := _peer_id_for_name(rest)
			if target_id.is_empty() or target_id == peer_id:
				chat_ui.show_notice("Emote not sent — that nearby player was not found (or the name is ambiguous)")
				return
			_send({"type":"emote","emote":emote_word,"target_id":target_id})
		return
	if message.begins_with("/"):
		# Unknown command: say so locally instead of broadcasting it.
		chat_ui.show_notice("Unknown command \"%s\" — type /help for the command list" % message.split(" ")[0])
		return
	if channel == "guild":
		# Guild chat rides its own packet (generic chat rejects "guild");
		# same path as typed /g, server answers guild_required if guildless.
		_send({"type":"social_guild_chat","text":message})
		return
	_send({"type":"chat","channel":channel,"text":message})

func _on_deed_done(kind: String, discord: bool, aloft: bool) -> void:
	if persistent_mode: return
	if connected and party_member_count > 1:
		_send({"type":"party_deed","kind":kind,"discord":discord,"aloft":aloft})

func _refresh_social_status() -> void:
	if connected:
		_set_link("realm_wait" if persistent_mode and not realm_can_play() else ("realm_online" if persistent_mode else "connected"), _connection_detail())
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_status(peers.size(), party_member_count)

func _attach_progression() -> void:
	if progression_ui != null and is_instance_valid(progression_ui):
		return
	progression_ui = ProgressUI.new()
	add_child(progression_ui)

func _attach_bell() -> void:
	if bell_ui != null and is_instance_valid(bell_ui):
		return
	bell_ui = BellUI.new()
	add_child(bell_ui)
	bell_ui.ring_requested.connect(func():
		_send({"type":"world_interact","target_id":"chimecross_harmony_bell"}))
	bell_marker = BellMarker.new()
	add_child(bell_marker)

func shared_skill_cast(slot: int) -> void:
	if (persistent_mode and not realm_can_play()) or not connected or not server_input_mode or not shared_skills_enabled or slot < 0 or slot > (5 if extended_skills_enabled else 3):
		return
	if encounter_state.is_empty() or int(encounter_state.get("hp", 0)) <= 0:
		return
	var center := Vector2(float(encounter_state.get("x", 5.0)), float(encounter_state.get("z", 4.0)))
	if last_server_position.distance_to(center) <= 4.5:
		_send({"type":"encounter_skill","target_id":str(encounter_state.get("id", "grove_sentinel")),"slot":slot})

func _request_commission(handle: String) -> void:
	var target := _peer_id_for_name(handle)
	if commission_enabled and economy_enabled and not target.is_empty():
		_send({"type":"commission_open","target_id":target})
	elif chat_ui != null:
		chat_ui.show_notice("Nearby crafter unavailable. Commissions meet at the base workshop.")

func _request_trade(handle: String) -> void:
	var target := _peer_id_for_name(handle)
	if economy_enabled and not target.is_empty():
		_send({"type":"trade_open","target_id":target})
	elif chat_ui != null:
		chat_ui.show_notice("Nearby trade partner unavailable.")

func _attach_living() -> void:
	if living_view!=null and is_instance_valid(living_view):
		return
	living_view=preload("res://scripts/world_living_view.gd").new()
	add_child(living_view)
	living_view.requested.connect(func(packet: Dictionary): _send(packet))

func _attach_economy() -> void:
	if economy_ui != null and is_instance_valid(economy_ui):
		return
	economy_ui = preload("res://scripts/world_economy_ui.gd").new()
	economy_ui.marketplace_enabled=marketplace_enabled
	economy_ui.commission_enabled=commission_enabled
	add_child(economy_ui)
	economy_ui.requested.connect(func(packet: Dictionary): _send(packet))
	economy_ui.trade_target.connect(_request_trade)
	economy_ui.commission_target.connect(_request_commission)

func social_available()->bool:
	return connected and joined and social_enabled and not awaiting_character and not regional_suspended

func social_panel_open()->bool:
	return is_instance_valid(social_ui) and is_instance_valid(social_ui.panel) and social_ui.panel.visible

func open_social_section(section:String="friends")->bool:
	# The Group (lfg_v1) tab works for guests too, like /lfg itself;
	# friends/guild/homes still need verified-account social storage.
	var group_ok:=section=="group" and connected and joined and lfg_enabled and not awaiting_character and not regional_suspended
	if (not social_available() and not group_ok) or home_active() or housing_pending:
		return false
	_attach_social()
	social_ui.show_section(section)
	# /lfg panel and /friends open here while the chat submit callback
	# is still running; relinquish the previous screen synchronously.
	if is_instance_valid(game) and is_instance_valid(game.hud):
		game.hud.touch.release()
		get_viewport().gui_release_focus()
		game.hud._process(0.0)
	return true

func close_social_panel()->void:
	if social_panel_open():
		social_ui.panel.hide()
		if is_instance_valid(game) and is_instance_valid(game.hud):
			game.hud._process(0.0)

func _attach_social() -> void:
	if social_ui != null and is_instance_valid(social_ui):
		return
	social_ui = preload("res://scripts/world_social_ui.gd").new()
	add_child(social_ui)
	social_ui.housing_enabled=housing_enabled
	social_ui.ignore_enabled=ignore_enabled
	social_ui.friend_notes_enabled=friend_notes_enabled
	social_ui.guild_hall_enabled=guild_hall_enabled
	social_ui.guild_motd_enabled=guild_motd_enabled
	social_ui.lfg_enabled=lfg_enabled
	social_ui.mail_enabled=mail_enabled
	social_ui.guild_events_enabled=guild_events_enabled
	social_ui.guild_event_remind_enabled=guild_event_remind_enabled
	social_ui.own_handle=identity
	social_ui.requested.connect(func(packet:Dictionary):
		if packet.get("type","") == "_whisper_arm":
			close_social_panel()
			_attach_chat()
			chat_ui.prefill("/w "+str(packet.get("handle",""))+" ")
		elif packet.get("type","") in ["home_enter","guild_hall_enter"]:
			_request_home(packet)
		else:
			_send(packet))

func _attach_dungeon() -> void:
	if dungeon_ui != null and is_instance_valid(dungeon_ui):
		return
	dungeon_ui = DungeonUI.new()
	add_child(dungeon_ui)
	dungeon_ui.requested.connect(func(packet: Dictionary): _send(packet))

func _attach_encounter() -> void:
	if encounter_ui != null and is_instance_valid(encounter_ui):
		return
	encounter_ui = EncounterUI.new()
	add_child(encounter_ui)
	encounter_ui.strike_requested.connect(func():
		if is_instance_valid(game) and not game.input_locked():
			_send({"type":"encounter_strike","target_id":str(encounter_state.get("id", "grove_sentinel"))}))
	encounter_ui.skill_requested.connect(func(slot: int):
		if is_instance_valid(game) and not game.input_locked(): shared_skill_cast(slot))
	encounter_ui.support_requested.connect(func(action: String):
		if is_instance_valid(game) and not game.input_locked() and connected and server_input_mode and not awaiting_character:
			_send({"type":"encounter_support","action":action}))

## Click/tap a nearby player or their nameplate -> context menu
## (Invite/Whisper/Inspect/Trade/Report), owner 2026-12-20. Peers have no
## collision shapes, so picking is screen-space like game.pick_target;
## touch taps arrive as left clicks. GUI clicks (chat dock, HUD buttons)
## are handled before _unhandled_input, so they never open the menu.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if peers.is_empty() or chat_ui == null or not is_instance_valid(chat_ui):
		return
	if game == null or not is_instance_valid(game) or game.input_locked():
		return
	if game.hud != null and game.hud.touch.visible and game.hud.touch.covers(event.position):
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var best := 70.0
	var best_id := ""
	for id in peers.keys():
		if str(id) == peer_id:
			continue
		var actor = peers[id]
		if actor == null or not is_instance_valid(actor):
			continue
		for lift in [1.0, 2.05]: # body, then nameplate
			var point: Vector3 = actor.global_position + Vector3(0, lift, 0)
			if cam.is_position_behind(point):
				continue
			var d := cam.unproject_position(point).distance_to(event.position)
			if d < best:
				best = d
				best_id = str(id)
	if best_id.is_empty():
		return
	picked_peer_id = best_id
	var picked_name := str(peer_names.get(best_id, "Adventurer"))
	chat_ui.show_player_menu(picked_name, event.position, _player_menu_state(best_id, picked_name))
	game.hud.touch.release()
	game.hud._process(0.0)
	get_viewport().set_input_as_handled()

func _player_menu_state(peer_id_: String, peer_name: String) -> Dictionary:
	# Wave 85: Kick / Make Leader rows only for the leader looking at
	# a party member (never self); the server re-checks leadership.
	var party_leader := peer_id != "" and party_leader_id == peer_id and peer_id_ != "" and peer_id_ != peer_id and party_members.any(func(m): return m is Dictionary and str(m.get("id", "")) == peer_id_)
	# Wave 87: Duel row only on a duel_v1 server for a nearby peer
	# (roster rows for elsewhere/away members get no row — a duel
	# there could only fail on range).
	var duel_row := duel_enabled and peer_id_ != "" and peer_id_ != peer_id and peers.has(peer_id_)
	# Wave 89: Mark... row only for the leader on a party_markers_v1
	# server looking at an online member (the server refuses away
	# targets, so an away roster row gets no dead button).
	var mark_row := party_leader and markers_enabled and party_members.any(func(m): return m is Dictionary and str(m.get("id", "")) == peer_id_ and _flag(m.get("online"), true))
	return {"muted": muted_peer_ids.has(peer_id_) or ignored_handles.has(peer_name.to_lower()), "blocked": blocked_handles.has(peer_name.to_lower()), "social": social_enabled, "trade": economy_enabled, "commission": economy_enabled and commission_enabled, "following": game != null and is_instance_valid(game) and game.player.follow_id == peer_id_ and peer_id_ != "", "party_leader": party_leader, "duel": duel_row, "party_mark": mark_row, "marker": str(party_markers.get(peer_id_, ""))}

## Wave 85: roster Leave Party button; same packet as /leave.
func leave_party() -> void:
	if party_member_count > 0:
		_send({"type":"party_leave"})

## Wave 86: roster Ready Check button (leader only in the HUD);
## same packet and gating as /readycheck — the server re-checks
## leadership and refuses with a friendly notice.
func start_ready_check() -> void:
	if not ready_check_enabled:
		if chat_ui != null and is_instance_valid(chat_ui):
			chat_ui.show_notice("Ready checks need a newer shared-world server — try again after it updates")
	elif party_member_count > 1:
		_send({"type":"party_ready_check","action":"start"})

## Wave 88: roster loot-rule buttons (leader only in the HUD);
## same commands and gating as /loot free|round|needgreed|next —
## the server re-checks leadership and refuses with a friendly
## notice. Unknown choices send nothing.
func set_loot_rule(choice: String) -> void:
	if choice not in ["free", "round", "needgreed", "next"]:
		return
	if not loot_enabled:
		if chat_ui != null and is_instance_valid(chat_ui):
			chat_ui.show_notice("Party loot rules need a newer shared-world server — try again after it updates")
	elif party_member_count > 1:
		_submit_chat("nearby", "/loot " + choice)

## Wave 92: roster Set Banner button (leader only in the HUD);
## opens chat prefilled with the current goal so the leader edits
## and sends — the send takes the exact /banner slash path and the
## server re-checks leadership.
func open_banner_entry() -> void:
	if chat_ui == null or not is_instance_valid(chat_ui):
		return
	if not banner_enabled:
		chat_ui.show_notice("Party banners need a newer shared-world server — try again after it updates")
	else:
		chat_ui.prefill("/banner " + party_banner)

## Wave 92: roster Clear Banner button; same command and gating
## as /banner clear.
func clear_banner() -> void:
	if not banner_enabled:
		if chat_ui != null and is_instance_valid(chat_ui):
			chat_ui.show_notice("Party banners need a newer shared-world server — try again after it updates")
	elif party_member_count > 1:
		_submit_chat("nearby", "/banner clear")

## Wave 73: clicking a party roster row opens the same menu, addressed
## by the exact member id (works for elsewhere/away rows too; Follow
## itself refuses unless they are nearby).
func open_roster_menu(member_id: String, member_name: String, at: Vector2) -> void:
	if chat_ui == null or not is_instance_valid(chat_ui) or member_id == "":
		return
	picked_peer_id = member_id
	chat_ui.show_player_menu(member_name, at, _player_menu_state(member_id, member_name))
	if is_instance_valid(game) and is_instance_valid(game.hud):
		game.hud.touch.release()
		game.hud._process(0.0)

## Player-menu buttons send the same packets as /invite, /inspect,
## /trade and /report, addressed by the picked peer id. Whisper is
## already prefilled in the chat entry by the UI, so it needs
## nothing here.
func _on_player_action(action: String, player_name: String) -> void:
	var target_id := picked_peer_id
	if target_id.is_empty() or str(peer_names.get(target_id, "")) != player_name:
		target_id = _peer_id_for_name(player_name)
	if action.begins_with("report:"):
		# Reason picker pick: same packet as /report Name reason. The
		# picked id addresses the exact peer even with duplicate names;
		# if they already left, target_id is empty and the handle rides
		# alone into the server's offline-report fallback.
		var report_reason := action.trim_prefix("report:")
		if report_reason in ["spam", "harassment", "abuse", "other"]:
			_send(_report_packet(player_name, report_reason, target_id))
		return
	if action.begins_with("mark:"):
		# Wave 89: marker picker pick mirrors /mark Name bell, but
		# addressed by the exact picked id so duplicate names cannot
		# redirect the tag (the slash path refuses ambiguous names);
		# server re-checks leadership/online/cooldown.
		var mark_choice := action.trim_prefix("mark:")
		if not markers_enabled:
			chat_ui.show_notice("Party markers need a newer shared-world server — try again after it updates")
		elif mark_choice != "clear" and mark_choice not in PARTY_MARKER_IDS:
			chat_ui.show_notice("Markers are bell, leaf, star, moon, acorn, or feather — or clear")
		elif target_id.is_empty() or target_id == peer_id or not party_members.any(func(m): return m is Dictionary and str(m.get("id", "")) == target_id):
			chat_ui.show_notice("Party member not found")
		elif mark_choice == "clear":
			_send({"type":"party_marker","action":"clear","target_id":target_id})
		else:
			_send({"type":"party_marker","action":"set","target_id":target_id,"marker":mark_choice})
		return
	match action:
		"follow":
			# Client-side only: steer toward the replicated peer actor.
			# Refuses for elsewhere/away members instead of walking at a
			# stale point; toggling the same member stops.
			if game == null or not is_instance_valid(game):
				pass
			elif game.player.follow_id == target_id and target_id != "":
				chat_ui.show_notice(game.player.toggle_follow(target_id, player_name))
			elif target_id.is_empty() or not peers.has(target_id):
				chat_ui.show_notice("%s is not nearby — follow works when you can see them." % player_name)
			else:
				chat_ui.show_notice(game.player.toggle_follow(target_id, player_name))
		"friend":
			# Picked peer id addresses the exact account server-side,
			# so duplicate display names cannot redirect the request;
			# handle alone (peer just left, name unambiguous) works.
			if not social_enabled:
				chat_ui.show_notice("Adding friends needs a verified account")
			elif target_id.is_empty() and _name_ambiguous(player_name):
				chat_ui.show_notice("That name is shared by more than one player — add them from the friends panel (/friends) so the right account is picked")
			else:
				var friend_packet := {"type":"social_action","action":"friend_request","handle":player_name}
				if not target_id.is_empty():
					friend_packet["target_id"] = target_id
				_send(friend_packet)
		"guild_invite":
			# Same exact addressing as Add Friend; guild role is the
			# server's call (guild_permission_denied / guild_required
			# already have friendly notices).
			if not social_enabled:
				chat_ui.show_notice("Guild invites need a verified account")
			elif target_id.is_empty() and _name_ambiguous(player_name):
				chat_ui.show_notice("That name is shared by more than one player — invite them from the guild panel so the right account is picked")
			else:
				var guild_packet := {"type":"social_action","action":"guild_invite","handle":player_name}
				if not target_id.is_empty():
					guild_packet["target_id"] = target_id
				_send(guild_packet)
		"invite":
			if target_id.is_empty():
				chat_ui.show_notice("Nearby player not found or name ambiguous")
			else:
				_send({"type":"party_invite","target_id":target_id})
		"kick", "promote":
			# Wave 85: menu rows mirror /kick + /promote, addressed by
			# the exact picked id so duplicate names cannot redirect
			# them; server refuses non-leaders with a friendly notice.
			if target_id.is_empty() or target_id == peer_id or not party_members.any(func(m): return m is Dictionary and str(m.get("id", "")) == target_id):
				chat_ui.show_notice("Party member not found")
			else:
				_send({"type":"party_promote" if action == "promote" else "party_kick","target_id":target_id})
		"duel":
			# Wave 87: menu row mirrors /duel Name, addressed by the
			# exact picked id so duplicate names cannot redirect the
			# challenge; server re-checks range/cooldown/mute/block.
			if not duel_enabled:
				chat_ui.show_notice("Friendly duels need a newer shared-world server — try again after it updates")
			elif target_id.is_empty() or target_id == peer_id:
				chat_ui.show_notice("Nearby player not found or name ambiguous — duels need someone close by")
			else:
				_send({"type":"duel","action":"challenge","target_id":target_id})
		"inspect":
			if not inspect_enabled:
				chat_ui.show_notice("Player profiles need a newer shared-world server — try again after it updates")
			elif target_id.is_empty():
				chat_ui.show_notice("Player not found or name ambiguous — inspect someone nearby, a party member, or run /who first")
			else:
				_send({"type":"inspect","target_id":target_id})
		"trade":
			if economy_enabled and not target_id.is_empty():
				_send({"type":"trade_open","target_id":target_id})
			else:
				chat_ui.show_notice("Nearby trade partner unavailable.")
		"commission":
			if commission_enabled and economy_enabled and not target_id.is_empty():
				_send({"type":"commission_open","target_id":target_id})
			else:
				chat_ui.show_notice("Nearby crafter unavailable. Commissions meet at the base workshop.")
		"mute", "unmute":
			# One underlying state, two paths (they write the same
			# durable row): account play ignores by handle (durable,
			# works if they just left), guests / ambiguous duplicate
			# names mute by picked peer id so the exact peer is hit.
			var want_muted := action == "mute"
			if ignore_enabled and not _name_ambiguous(player_name):
				# Picked peer id rides along so the server resolves the
				# exact account; handle alone covers a just-left peer.
				var mute_packet := {"type":"social_action","action":"mute" if want_muted else "unmute","handle":player_name}
				if not target_id.is_empty():
					mute_packet["target_id"] = target_id
				_send(mute_packet)
			elif target_id.is_empty():
				chat_ui.show_notice("Nearby player not found or name ambiguous")
			else:
				_send({"type":"chat_mute","target_id":target_id,"muted":want_muted})
		"block", "unblock":
			# The picked peer id addresses the exact account server-side,
			# so duplicate display names no longer refuse; handle alone
			# (peer just left, name unambiguous) still works. Ambiguous
			# with no live peer id refuses toward the friends panel.
			if not social_enabled:
				chat_ui.show_notice("Blocking needs a verified account — Mute still works nearby")
			elif target_id.is_empty() and _name_ambiguous(player_name):
				chat_ui.show_notice("That name is shared by more than one player — block from the friends panel (/friends) so the right account is picked")
			else:
				var block_packet := {"type":"social_action","action":action,"handle":player_name}
				if not target_id.is_empty():
					block_packet["target_id"] = target_id
				_send(block_packet)
		_:
			pass # whisper: chat entry already prefilled "/w Name "

## The same pending state owns the keyboard and popup lifecycle. A
## consumed or expired invitation must never leave an actionable prompt.
func _clear_party_invite() -> void:
	pending_party_invite = ""
	pending_party_invite_expires_at = 0.0
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.hide_party_invite()

func _expire_party_invite() -> bool:
	if pending_party_invite.is_empty() or pending_party_invite_expires_at <= 0.0:
		return false
	if Time.get_unix_time_from_system() * 1000.0 <= pending_party_invite_expires_at:
		return false
	_clear_party_invite()
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.show_notice("That party invitation has expired")
	return true

## Invite popup Accept/Decline reuses the /accept and /decline paths,
## including the 30s expiry check.
func _on_invite_responded(accepted: bool) -> void:
	_submit_chat("nearby", "/accept" if accepted else "/decline")

## Need/Greed/Pass buttons mirror the slash commands exactly; they
## only show while the party agreement is need/greed on a loot server.
func _refresh_loot_buttons() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_loot_roll_visible(loot_enabled and party_loot_rule == "need_greed")
	_refresh_ping_button()

## Ping toggle mirrors /ping exactly; it only shows in a party on a
## ping-capable server, since the server refuses solo pings anyway.
func _refresh_ping_button() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_ping_visible(ping_enabled and party_member_count > 1)
	_refresh_ready_buttons()
	_refresh_away_button()

## Away/Back toggle mirrors /away + /back exactly; it only shows on
## an away_status_v1 server, since the server refuses it otherwise.
## Routed through the loot/ping refresh chain so welcome/clear/attach
## update it with no extra call sites.
func _refresh_away_button() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_away_visible(away_enabled, self_away)
	_refresh_who_button()

## Who button mirrors /who exactly; it only shows on a who_v1 server,
## since the server refuses it otherwise. Chained off the away refresh
## so welcome/clear/attach update it with no extra call sites.
func _refresh_who_button() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_who_visible(who_enabled)
	_refresh_title_button()

## Title button mirrors /title exactly; it only shows on a titles_v1
## server, since the server refuses it otherwise. Chained off the who
## refresh so welcome/clear/attach update it with no extra call sites.
func _refresh_title_button() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_title_visible(titles_enabled)

## Ready / Not Ready buttons mirror /ready + /notready exactly; the
## bar only shows while a check is pending on a ready-check server.
## Routed through the loot/ping refresh chain so leave/kick/clear
## hide it with no extra call sites.
func _refresh_ready_buttons(from_name: String = "") -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_ready_visible(ready_check_enabled and not pending_ready_check.is_empty(), from_name)
	_refresh_duel_buttons()

## The server discards expired offers without a recipient packet. Match
## the party-invite prompt lifecycle: retire the local challenge once when
## its issued deadline passes, even while the player never touches the UI.
## An active tap-spar is separate; only the incoming offer is cleared here.
func _expire_duel_challenge() -> bool:
	if pending_duel_challenge.is_empty() or pending_duel_expires_at <= 0.0:
		return false
	if Time.get_unix_time_from_system() * 1000.0 < pending_duel_expires_at:
		return false
	pending_duel_challenge = ""
	pending_duel_expires_at = 0.0
	_refresh_duel_buttons()
	if is_instance_valid(chat_ui):
		chat_ui.show_notice("That duel challenge has expired")
	return true

## Accept / Decline buttons mirror /duel accept + /duel decline
## exactly; the bar only shows while a challenge is pending on a
## duel server. Wave 87: while a duel runs the same bar relabels to
## Tap! / Leave (/duel tap + /duel leave). Chained off the ready
## refresh so clear/welcome hide it with no extra call sites;
## answering also refreshes directly because it consumes the
## pending challenge.
func _refresh_duel_buttons(from_name: String = "") -> void:
	if chat_ui == null or not is_instance_valid(chat_ui):
		return
	if duel_enabled and not pending_duel_challenge.is_empty():
		chat_ui.set_duel_visible(true, from_name)
	elif duel_enabled and not duel_opponent_name.is_empty():
		chat_ui.set_duel_visible(true, duel_opponent_name, true)
	else:
		chat_ui.set_duel_visible(false)

func _attach_chat() -> void:
	if chat_ui != null and is_instance_valid(chat_ui):
		return
	chat_ui = ChatUI.new()
	# Touch: dock starts collapsed so it does not cover touch controls;
	# Enter or the Chat toggle opens it (wave 28).
	if game != null and game.hud != null and game.hud.touch != null:
		chat_ui.start_collapsed = game.hud.touch.active
	add_child(chat_ui)
	if game != null and game.hud != null:
		chat_ui.visible = not game.hud.hud_hidden
	# One bottom-left log: HUD system/combat lines render in the dock
	# while it is attached; the HUD label resumes solo (wave 28).
	if game != null and game.hud != null:
		game.hud.system_sink = chat_ui.add_system_line
	chat_ui.submitted.connect(_submit_chat)
	chat_ui.quick_actions_opened.connect(func():
		if is_instance_valid(game) and is_instance_valid(game.hud):
			game.hud.touch.release()
			game.hud._process(0.0))
	chat_ui.phrase_chosen.connect(func(phrase: String): _submit_chat(chat_ui.send_channel(), "/say " + phrase))
	chat_ui.set_phrases(chat_phrases if safe_chat else {})
	chat_ui.player_action.connect(_on_player_action)
	chat_ui.invite_responded.connect(_on_invite_responded)
	chat_ui.loot_roll_chosen.connect(func(choice: String): _submit_chat("nearby", "/roll " + choice))
	chat_ui.emote_chosen.connect(func(emote: String): _submit_chat("nearby", "/" + emote))
	chat_ui.ping_chosen.connect(func(kind: String): _submit_chat("nearby", "/ping " + kind))
	chat_ui.away_chosen.connect(func(): _submit_chat("nearby", "/back" if self_away else "/away"))
	chat_ui.who_chosen.connect(func(): _submit_chat("nearby", "/who"))
	chat_ui.title_list_requested.connect(func(): _submit_chat("nearby", "/title"))
	chat_ui.title_chosen.connect(func(title_id: String): _submit_chat("nearby", "/title " + title_id))
	chat_ui.ready_chosen.connect(func(ready: bool): _submit_chat("nearby", "/ready" if ready else "/notready"))
	chat_ui.duel_chosen.connect(func(accepted: bool): _submit_chat("nearby", "/duel accept" if accepted else "/duel decline"))
	chat_ui.duel_running_chosen.connect(func(tap: bool): _submit_chat("nearby", "/duel tap" if tap else "/duel leave"))
	chat_ui.mail_requested.connect(func():
		if mail_enabled:
			_send({"type":"mail_list"})
		else:
			chat_ui.show_notice("Mail requires a verified account and enabled social storage."))
	chat_ui.set_mail_unread(mail_unread)
	_refresh_loot_buttons()
	_refresh_social_status()
	chat_ui.show_notice(COMMANDS_NOTICE)

func _warn(msg: String) -> void:
	if game != null and game.hud != null:
		game.hud.toast(msg)
	else:
		print("[Bellroot World] ", msg)

func _send(payload: Dictionary) -> void:
	if persistent_mode:
		var kind := str(payload.get("type", ""))
		if kind in ["save_peek", "save_put", "save_get", "position"] or kind.begins_with("trade_") or kind.begins_with("commission_") or kind.begins_with("market_"):
			return
		if not realm_can_play() and not kind in ["join", "character_create", "character_select"]:
			return
		if kind == "join" and (payload.get("realm_mode") != REALM_MODE or not payload.has("oidc_token") or payload.has("session")):
			return
	if (home_active() or housing_pending) and not payload.get("type","") in ["home_enter","guild_hall_enter","home_input","home_leave"]:return
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify(payload))

func _set_mail_unread(count: int) -> void:
	mail_unread = maxi(0, count)
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.set_mail_unread(mail_unread)

func _clear() -> void:
	realm_watchdog_deadline_msec = 0
	realm_watchdog_ack_seq = -1
	realm_ready = false
	realm_selected = false
	realm_pending_character = ""
	lebellia_calendar.clear()
	shared_collection.clear()
	_clear_settlement()
	settlement_enabled=false
	_close_home()
	housing_enabled=false
	guild_hall_enabled=false
	if is_instance_valid(game) and is_instance_valid(game.world):
		Fen.set_shared(game,false)
	connected = false
	connecting = false
	large_cloud_save=false
	joined = false
	peer_id = ""
	for actor in peers.values():
		if is_instance_valid(actor):
			actor.queue_free()
	peers.clear()
	peer_names.clear()
	pending_party_invite = ""
	pending_party_invite_expires_at = 0.0
	party_member_count = 0
	party_members = []
	party_leader_id = ""
	ready_check_enabled = false
	pending_ready_check = ""
	duel_enabled = false
	pending_duel_challenge = ""
	pending_duel_expires_at = 0.0
	duel_opponent_name = ""
	encounter_state.clear()
	living_enabled=false
	if living_view!=null and is_instance_valid(living_view):
		living_view.queue_free()
	living_view=null
	economy_enabled = false
	marketplace_enabled=false
	commission_enabled=false
	if economy_ui != null and is_instance_valid(economy_ui):
		economy_ui.queue_free()
	economy_ui = null
	social_enabled = false
	ignore_enabled = false
	friend_notes_enabled = false
	friend_notes.clear()
	muted_peer_ids.clear()
	ignored_handles.clear()
	blocked_handles.clear()
	mail_enabled = false
	guild_presence_enabled = false
	guild_motd_enabled = false
	guild_events_enabled = false
	guild_event_remind_enabled = false
	guild_event_ids = []
	guild_event_filter_query = ""
	who_enabled = false
	who_names.clear()
	lfg_enabled = false
	lfg_names.clear()
	inspect_enabled = false
	titles_enabled = false
	peer_titles.clear()
	away_enabled = false
	peer_away.clear()
	self_away = false
	markers_enabled = false
	party_markers.clear()
	ping_enabled = false
	banner_enabled = false
	party_banner = ""
	party_banner_by = ""
	loot_enabled = false
	party_loot_rule = "free_for_all"
	party_loot_turn_name = ""
	_refresh_loot_buttons()
	mail_ids = []
	_set_mail_unread(0)
	if social_ui != null and is_instance_valid(social_ui):
		social_ui.queue_free()
	social_ui = null
	dungeons_enabled = false
	if dungeon_ui != null and is_instance_valid(dungeon_ui):
		dungeon_ui.queue_free()
	dungeon_ui = null
	if encounter_actor != null and is_instance_valid(encounter_actor):
		encounter_actor.queue_free()
	encounter_actor = null
	bell_state.clear()
	shared_skills_enabled = false
	extended_skills_enabled = false
	appearance_enabled = false
	field_wardrobe_enabled = false
	shared_wardrobe_owned.clear()
	shared_wardrobe_locked.clear()
	companion_visual_enabled=false
	chorling_authority=false
	chorling_forms_enabled=false
	shared_chorlings={}
	chorling_ready_at=0
	last_sent_companion="?"
	last_sent_look = ""
	appearance_elapsed = 0.0
	authed = false
	awaiting_character = false
	applied_rewards.clear()
	_cloud_reset()
	last_server_position = Vector2.ZERO
	last_ack_msec = 0
	last_ack_seq = -1
	motion.reset()
	if encounter_ui != null and is_instance_valid(encounter_ui):
		encounter_ui.queue_free()
		encounter_ui = null
	if game != null and is_instance_valid(game) and game.hud != null and is_instance_valid(game.hud):
		game.hud.system_sink = Callable()
	if chat_ui != null and is_instance_valid(chat_ui):
		chat_ui.queue_free()
		chat_ui = null
	if progression_ui != null and is_instance_valid(progression_ui):
		progression_ui.queue_free()
		progression_ui = null
	if bell_ui != null and is_instance_valid(bell_ui):
		bell_ui.queue_free()
		bell_ui = null
	if bell_marker != null and is_instance_valid(bell_marker):
		bell_marker.queue_free()
		bell_marker = null
	socket = WebSocketPeer.new()

func _exit_tree() -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Leaving Bellroot")
	_clear()
	if connection_ui != null and is_instance_valid(connection_ui):
		connection_ui.queue_free()
		connection_ui = null

func _process(delta: float) -> void:
	if realm_stopped: return
	_expire_party_invite()
	_expire_duel_challenge()
	if qa_expedition:
		_qa_process(delta)
		return
	if regional_suspended and not connected and not connecting:
		map_check-=delta
		if map_check<=0.0:
			map_check=1.0
			if _map_id()!=unsupported_region:
				unsupported_region=""
			if not _map_id().is_empty() and _map_id()!=unsupported_region:
				regional_suspended=false
				unsupported_region=""
				reconnect_attempts=0
				activate()
		return
	if retry_remaining >= 0.0:
		retry_remaining -= delta
		if retry_remaining <= 0.0:
			retry_remaining = -1.0
			activate()
		return
	if character_retry_remaining > 0.0:
		character_retry_remaining -= delta
		if character_retry_remaining <= 0.0 and connected and joined and not character_retry_packet.is_empty():
			_send(character_retry_packet)
	if save_retry_remaining > 0.0:
		save_retry_remaining -= delta
		if save_retry_remaining <= 0.0 and connected and joined and authed and not cloud_ready:
			_send({"type":"save_get"})
	if not connecting and not connected:
		return
	socket.poll()
	var state := socket.get_ready_state()
	# Before consuming a potentially stale queue, stop this generation and
	# reselect the pinned character. No local prediction/actions after timeout.
	if realm_watchdog_expired(Time.get_ticks_msec()):
		_realm_retry_timeout()
		return
	if state == WebSocketPeer.STATE_CLOSED:
		_clear()
		_retry_later()
		if reconnect_attempts <= 3:
			_warn("Realm disconnected; movement paused" if persistent_mode else "Reconnecting to the shared world; local progress continues")
		return
	if connecting:
		elapsed += delta
		if elapsed > HOSTED_TIMEOUT:
			_clear()
			_retry_later()
			if reconnect_attempts <= 3:
				_warn("Shared-world connection timed out; retrying")
			return
		if state == WebSocketPeer.STATE_OPEN and not joined:
			joined = true
			joined_map = _map_id()
			if joined_map.is_empty():
				socket.close(1000,"solo region")
				_clear()
				regional_suspended=true
				return
			var request := _join_request()
			if persistent_mode and request.is_empty():
				_realm_stop("Authenticated realm token required")
				return
			_send(request)
	if state == WebSocketPeer.STATE_OPEN and joined:
		map_check -= delta
		if map_check <= 0.0:
			map_check = 1.0
			if joined_map != "" and _map_id() != joined_map:
				# Crossed to another map (sky ferry, cloud save): rejoin that map's population.
				socket.close(1000, "map change")
				_clear()
				reconnect_attempts = 0
				_retry_later()
				return
	if state != WebSocketPeer.STATE_OPEN:
		return
	var packet_budget:=192
	var packet_deadline:=Time.get_ticks_usec()+3000
	while socket.get_available_packet_count() > 0 and packet_budget>0 and Time.get_ticks_usec()<packet_deadline:
		packet_budget-=1
		var data: Variant = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if data is Dictionary:
			_receive(data)
			if realm_stopped: return
	if housing_pending and Time.get_ticks_msec()>housing_deadline:
		# Connection may have entered the room even if its reply was lost.
		# Reconnect instead of resuming outdoor actions on an uncertain socket.
		socket.close(1000,"cottage entry timeout")
		_clear()
		_retry_later()
		return
	if home_active() or housing_pending:
		if is_instance_valid(settlement_view):settlement_view.set_context(false,Vector2.ZERO)
		return
	ui_refresh_elapsed+=delta
	var refresh_ui:=ui_refresh_elapsed>=0.10
	if refresh_ui:
		ui_refresh_elapsed=0.0
	if refresh_ui and is_instance_valid(settlement_view) and is_instance_valid(game) and is_instance_valid(game.player):
		var modal:bool=settlement_view.is_open()
		var other_panel:bool=(is_instance_valid(dungeon_ui) and dungeon_ui.panel.visible) or (is_instance_valid(economy_ui) and economy_ui.panel.visible) or (is_instance_valid(social_ui) and social_ui.panel.visible)
		var here:Vector2=last_server_position if server_input_mode else Vector2(game.player.global_position.x,game.player.global_position.z)
		settlement_view.set_context(connected and not awaiting_character and not other_panel and _map_id()=="chimecross" and not game.in_combat() and (modal or not game.input_locked()),here)
	if refresh_ui and living_view!=null and is_instance_valid(living_view) and game!=null and game.player!=null:
		living_view.set_player(game.player.global_position)
		living_view.suppress(dungeon_ui!=null and is_instance_valid(dungeon_ui) and dungeon_ui.panel.visible)
	if refresh_ui and connected and not bell_state.is_empty() and bell_ui != null and is_instance_valid(bell_ui) and game != null and game.player != null:
		var bell_pos := Vector2(float(bell_state.get("x", 2.2)), float(bell_state.get("z", 1.8)))
		var player_pos := Vector2(game.player.global_position.x, game.player.global_position.z)
		bell_ui.apply_state(bell_state, server_input_mode, player_pos.distance_to(bell_pos) <= 3.0, identity)
	if refresh_ui and connected and not encounter_state.is_empty() and encounter_ui != null and is_instance_valid(encounter_ui) and game != null and game.player != null:
		var p: Vector3 = game.player.global_position
		var target := Vector2(float(encounter_state.get("x", 5.0)), float(encounter_state.get("z", 4.0)))
		encounter_ui.apply_state(encounter_state, server_input_mode, Vector2(p.x,p.z).distance_to(target) <= 4.5)
	link_refresh_elapsed+=delta
	if connected and link_refresh_elapsed>=1.0:
		link_refresh_elapsed=0.0
		_set_link("realm_wait" if persistent_mode and not realm_can_play() else ("realm_online" if persistent_mode else "connected"),_connection_detail())
	if connected and game != null and game.player != null:
		_cloud_tick(delta)
		if not persistent_mode and (appearance_enabled or companion_visual_enabled) and not awaiting_character:
			appearance_elapsed += delta
			if appearance_elapsed >= 1.0:
				appearance_elapsed = 0.0
				var look := _equipped_look()
				if appearance_enabled and not look.is_empty() and look != last_sent_look:
					last_sent_look = look
					_send({"type":"appearance","look":look})
				var companion:=_companion_look()
				if companion_visual_enabled and not chorling_authority and companion!=last_sent_companion:
					last_sent_companion=companion
					_send({"type":"companion_appearance","companion":companion})
		if server_input_mode and not awaiting_character and _map_id()==joined_map and (not persistent_mode or realm_can_play()):
			var local: Vector3=game.player.global_position
			motion.record(Time.get_ticks_msec(),Vector2(local.x,local.z))
			var v: Vector3=game.player.velocity if not get_tree().paused and not settlement_open() else Vector3.ZERO
			var direction: Vector2=(Vector2(v.x,v.z)/MotionSync.MAX_SPEED).limit_length(1.0)
			if motion.should_send(delta,direction) and socket.get_current_outbound_buffered_amount()<8192 and not awaiting_character:
				input_sequence+=1
				var p: Vector3=game.player.global_position
				motion.sent(input_sequence,Time.get_ticks_msec(),Vector2(p.x,p.z),direction)
				_send({"type":"input","seq":input_sequence,"dx":direction.x,"dz":direction.y})
		elif not server_input_mode and _map_id()==joined_map:
			send_elapsed+=delta
			if send_elapsed>=0.2:
				send_elapsed=0.0
				var pos: Vector3=game.player.global_position
				_send({"type":"position","x":pos.x,"z":pos.z})

func physics_correction(delta: float) -> void:
	if uses_authoritative_movement() and game != null and game.player != null and last_ack_msec>0 and Time.get_ticks_msec()-last_ack_msec<1500:
		var offset:=motion.step(delta)
		if offset!=Vector2.ZERO:
			var before: Vector3=game.player.global_position
			game.player.move_and_collide(Vector3(offset.x,0.0,offset.y))
			var after: Vector3=game.player.global_position
			motion.commit(offset,Vector2(after.x-before.x,after.z-before.z))

func _receive(data: Dictionary) -> void:
	if realm_watchdog_expired(Time.get_ticks_msec()): return
	if persistent_mode and not connected and not str(data.get("type", "")) in ["welcome", "error"]: return
	match str(data.get("type","")):
		"welcome":
			if persistent_mode:
				if connected or not authed or not realm_welcome_valid(data) or (not realm_bound_account.is_empty() and str(data.get("id")) != realm_bound_account):
					_realm_stop("Persistent account identity or protocol mismatch")
					return
				realm_bound_account = str(data.get("id"))
			if joined_map!="" and _map_id()!=joined_map:
				socket.close(1000,"stale region welcome")
				_clear()
				reconnect_attempts=0
				_retry_later()
				return
			safe_chat = bool(data.get("safe_chat", false))
			if game != null and game.town != null and not game.town.deed_done.is_connected(_on_deed_done):
				game.town.deed_done.connect(_on_deed_done)
			# Strict realm sends are gated until verified character progression.
			if safe_chat and not persistent_mode:
				_send.call_deferred({"type":"chat_mode","free":free_chat})
			if not joined_map.is_empty() and str(data.get("map",joined_map))!=joined_map:
				unsupported_region=joined_map
				socket.close(1000,"region not supported")
				_clear()
				regional_suspended=true
				_set_link("offline","Local exploration / shared region unavailable")
				return
			if joined_map=="willowmere_fen" and not _feature(data, "willowmere_fen_v1"):
				unsupported_region=joined_map
				socket.close(1000,"Fen capability missing")
				_clear()
				regional_suspended=true
				_set_link("offline","Shared Fen unavailable; local chapter remains safe")
				return
			if joined_map=="cloudgrove":
				silverwind_support=1 if _feature(data, "silverwind_v1") else 0
				if silverwind_support==0 and _map_id().is_empty():
					socket.close(1000,"extension not supported")
					_clear()
					regional_suspended=true
					_set_link("offline","Silverwind local exploration / server update needed")
					return
			peer_id = str(data.get("id",""))
			if peer_id.is_empty():
				return
			connected = true
			connecting = false
			if _feature(data, "world_chat_v1"):
				_attach_chat()
			if _feature(data, "shared_encounter_v1"):
				_attach_encounter()
			if _feature(data, "world_interactables_v1"):
				_attach_bell()
			server_input_mode = str(data.get("movement_protocol", "legacy")) == "input_v1"
			awaiting_character = authed and _feature(data, "character_storage_v1")
			large_cloud_save=_feature(data, "large_cloud_save_v1")
			create_attempts = 0
			shared_skills_enabled = _feature(data, "shared_skill_cast_v1")
			extended_skills_enabled = _feature(data, "extended_skills_v1")
			dungeons_enabled = _feature(data, "dungeons_v1")
			social_enabled = _feature(data, "persistent_social_v1")
			mail_enabled = _feature(data, "mail_v1")
			if social_ui != null and is_instance_valid(social_ui):social_ui.mail_enabled=mail_enabled
			guild_presence_enabled = _feature(data, "guild_presence_v1")
			guild_motd_enabled = _feature(data, "guild_motd_v1")
			guild_events_enabled = _feature(data, "guild_events_v1")
			guild_event_remind_enabled = _feature(data, "guild_event_remind_v1")
			if social_ui != null and is_instance_valid(social_ui): social_ui.guild_motd_enabled=guild_motd_enabled
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.guild_events_enabled=guild_events_enabled
				social_ui.guild_event_remind_enabled=guild_event_remind_enabled
			who_enabled = _feature(data, "who_v1")
			lfg_enabled = _feature(data, "lfg_v1")
			if social_ui != null and is_instance_valid(social_ui):social_ui.lfg_enabled=lfg_enabled
			ready_check_enabled = _feature(data, "ready_check_v1")
			duel_enabled = _feature(data, "duel_v1")
			inspect_enabled = _feature(data, "inspect_v1")
			titles_enabled = _feature(data, "titles_v1")
			away_enabled = _feature(data, "away_status_v1")
			markers_enabled = _feature(data, "party_markers_v1")
			ping_enabled = _feature(data, "party_ping_v1")
			_refresh_ping_button()
			banner_enabled = _feature(data, "party_banner_v1")
			loot_enabled = _feature(data, "loot_rules_v1")
			ignore_enabled = _feature(data, "friends_ignore_v1")
			friend_notes_enabled = _feature(data, "friend_notes_v1")
			if social_ui != null and is_instance_valid(social_ui): social_ui.friend_notes_enabled=friend_notes_enabled
			housing_enabled = _feature(data, "shared_housing_v1")
			guild_hall_enabled = _feature(data, "guild_hall_v1")
			economy_enabled = _feature(data, "economy_v1")
			marketplace_enabled=economy_enabled and _feature(data, "marketplace_v1")
			commission_enabled=economy_enabled and _feature(data, "commission_v1")
			settlement_enabled=_feature(data, "settlements_v1")
			_attach_settlement()
			living_enabled = _feature(data, "living_world_v1")
			if living_enabled:
				_attach_living()
			if economy_enabled and chat_ui != null:
				chat_ui.show_notice("Economy: /inventory, /market, /craft, /trade"+(", /commission" if commission_enabled else ""))
			if social_enabled:
				_send({"type":"social_get"})
			if social_enabled and chat_ui != null:
				chat_ui.show_notice("Social: /friends, /guild, /g message" + (", /mail, /guild roster" if mail_enabled else "") + (", /motd" if guild_motd_enabled else "") + (", /events" if guild_events_enabled else ""))
				if data.get("rendezvous_unavailable",false):
					chat_ui.show_notice("Rendezvous expired or friend's instance is full.")
			appearance_enabled = _feature(data, "world_appearance_v1")
			field_wardrobe_enabled = _feature(data, "field_wardrobe_v1")
			companion_visual_enabled=_feature(data, "companion_visual_v1")
			chorling_authority=_feature(data, "chorling_authority_v1")
			chorling_forms_enabled=_feature(data, "chorling_forms_v1")
			last_sent_companion="?"
			last_sent_look = ""
			if server_input_mode:
				var spawn: Dictionary = data.get("spawn", {})
				last_server_position = Vector2(float(spawn.get("x", 0.6)), float(spawn.get("z", 1.8)))
				var p: Vector3 = game.player.global_position
				var destination:=Vector3(float(spawn.get("x",0.6)),p.y,float(spawn.get("z",1.8)))
				game.world.region_stream.update(destination)
				game.player.global_position=destination
			if fen_active():
				Fen.set_shared(game,true)
			if not persistent_mode: reconnect_attempts = 0
			retry_remaining = -1.0
			if data.get("guest_session", "") is String:
				_store_guest(str(data.get("guest_session", "")))
			for entry in data.get("players",[]):
				if entry is Dictionary:
					_presence(entry)
			_refresh_social_status()
			_set_link("realm_wait" if persistent_mode else "connected", _connection_detail())
			_warn("Account verified; choosing realm character" if persistent_mode else "Connected: other adventurers can now appear in the world")
		"account_ready":
			shared_collection.clear()
			var characters: Array = _rows(data.get("characters", []))
			if persistent_mode:
				if not connected or not authed or realm_selected or not data.get("characters") is Array:
					_realm_stop("Unexpected account selection")
					return
				if characters.is_empty():
					if not realm_bound_character.is_empty() or create_attempts > 0:
						_realm_stop("Realm character unavailable")
						return
					create_attempts += 1
					character_retry_packet = {"type":"character_create","handle":identity,"calling":str(game.player.class_id)}
				else:
					realm_pending_character = realm_pick(characters, identity)
					if realm_pending_character.is_empty():
						_realm_stop("Choose the exact account character name")
						return
					character_retry_packet = {"type":"character_select","character_id":realm_pending_character}
				_send(character_retry_packet)
				return
			if characters.is_empty():
				_create_character()
			else:
				var pick: Dictionary = {}
				for entry in characters:
					if entry is Dictionary and (pick.is_empty() or str(entry.get("handle", "")).to_lower() == identity.to_lower()):
						pick = entry
				character_retry_packet = {"type":"character_select","character_id":str(pick.get("character_id", ""))}
				_send(character_retry_packet)
		"character_created":
			pass
		"character_selected":
			character_retry_packet = {}
			character_retry_count = 0
			character_retry_remaining = 0.0
			save_retry_count = 0
			if joined_map!="" and _map_id()!=joined_map:
				socket.close(1000,"stale region selection")
				_clear()
				reconnect_attempts=0
				_retry_later()
				return
			if economy_ui != null and is_instance_valid(economy_ui):
				economy_ui.queue_free()
				economy_ui = null
			_clear_settlement()
			_attach_settlement()
			var saved: Dictionary = _dict(data.get("character", {}))
			if persistent_mode:
				if not connected or not authed or realm_pending_character.is_empty() or str(saved.get("character_id","")) != realm_pending_character or saved.get("region_id") != "chimecross" or not preload("res://scripts/data.gd").CLASSES.has(saved.get("calling", "")):
					_realm_stop("Unexpected realm character selection")
					return
				realm_bound_character = realm_pending_character
				realm_selected_calling = str(saved.calling)
				realm_selected = true
				game.realm_apply_character(realm_selected_calling, str(saved.get("handle")))
			identity = str(saved.get("handle", identity))
			awaiting_character = false
			motion.reset()
			last_ack_seq=-1
			last_ack_msec=0
			last_sent_companion="?"
			last_sent_look = ""
			if game != null and game.player != null:
				var saved_x := float(saved.get("pos_x", 0.6))
				var saved_z := float(saved.get("pos_z", 1.8))
				last_server_position = Vector2(saved_x, saved_z)
				var here: Vector3 = game.player.global_position
				var destination:=Vector3(saved_x,here.y,saved_z)
				# On a story map the hero stays where the story put them.
				if joined_map not in STORY_MAPS:
					game.world.region_stream.update(destination)
					game.player.global_position=destination
			if fen_active():
				Fen.set_shared(game,true)
			_set_link("realm_wait" if persistent_mode else "connected", _connection_detail())
			_warn("Signed in as %s" % identity)
			if persistent_mode: return
			_cloud_reset()
			var chosen: Variant = data.get("character", {})
			cloud_character = str(chosen.get("character_id", "")) if chosen is Dictionary else ""
			_send({"type":"save_get"})
		"save_state":
			_cloud_received(data)
		"save_ok":
			cloud_revision = int(data.get("revision", cloud_revision))
			cloud_uploaded_stamp = cloud_pending_stamp
			cloud_pending = false
			_mark_synced(cloud_pending_stamp)
		"save_rejected":
			_save_rejected(data)
		"save_conflict":
			# Another device saved first: re-read and let the normal rules decide.
			cloud_pending = false
			cloud_ready = false
			_send({"type":"save_get"})
		"home_entered":
			if not housing_pending or not (guild_hall_enabled if data.get("kind","home")=="guild" else housing_enabled) or home_active():return
			housing_pending=false
			if is_instance_valid(social_ui):social_ui.panel.hide()
			home_previous_pause=get_tree().paused
			get_tree().paused=true
			home_ui=preload("res://scripts/world_home_ui.gd").new()
			home_ui.process_mode=Node.PROCESS_MODE_ALWAYS
			add_child(home_ui)
			home_ui.requested.connect(func(packet:Dictionary):_send(packet))
			home_ui.apply_state(data,identity,str(game.player.class_id))
		"home_state":
			if home_active():home_ui.apply_state(data,identity,str(game.player.class_id))
		"home_left":
			if home_active():
				_close_home()
				var here:Vector3=game.player.global_position
				var destination:=Vector3(float(data.get("x",here.x)),here.y,float(data.get("z",here.z)))
				game.world.region_stream.update(destination)
				game.player.global_position=destination
				last_server_position=Vector2(destination.x,destination.z)
				input_sequence=maxi(input_sequence,int(data.get("seq",-1)))
				if data.get("reason","")=="access_revoked":_warn("Room access ended; returned outdoors.")
		"position_ack":
			if server_input_mode and not awaiting_character and not home_active() and not housing_pending and game!=null and game.player!=null:
				if joined_map!="" and _map_id()!=joined_map:
					return
				if persistent_mode:
					var seq_value: Variant = data.get("seq")
					var x_value: Variant = data.get("x")
					var z_value: Variant = data.get("z")
					if not (seq_value is int or seq_value is float) or not (x_value is int or x_value is float) or not (z_value is int or z_value is float):
						return
					if not is_finite(float(seq_value)) or not is_finite(float(x_value)) or not is_finite(float(z_value)) or float(seq_value) != floorf(float(seq_value)) or float(seq_value) < -1.0 or float(seq_value) > float(input_sequence):
						return
				var ack_seq:=int(data.get("seq",-1))
				var server_pos:=Vector2(float(data.get("x",0.0)),float(data.get("z",0.0)))
				var here: Vector3=game.player.global_position
				var v: Vector3=game.player.velocity
				var age_ms := _num(data.get("input_age_ms", -1), -1) if persistent_mode else int(data.get("input_age_ms", -1))
				if motion.acknowledge(ack_seq,Time.get_ticks_msec(),server_pos,Vector2(here.x,here.z),Vector2(v.x,v.z).length()>0.05,age_ms):
					last_ack_seq=ack_seq
					last_ack_msec=Time.get_ticks_msec()
					last_server_position=server_pos
					_realm_record_ack(ack_seq, last_ack_msec)
		"companion_state":
			if chorling_authority:
				_shared_chorling_state(data)
		"chorling_assist", "living_chorling_assist":
			if chorling_authority:
				chorling_ready_at=Time.get_ticks_msec()+int(data.get("cooldown_ms",0))
				_warn(str(data.get("name","Chorling assist")))
		"progression_state":
			if persistent_mode:
				if not realm_selected or not connected: return
				if data.get("scope") != "verified_character" or not (data.get("level") is int or data.get("level") is float) or not (data.get("xp") is int or data.get("xp") is float) or not (data.get("coins") is int or data.get("coins") is float):
					_realm_stop("Verified progression unavailable")
					return
				game.realm_apply_progression(data)
				var first_realm_ready := not realm_ready
				if first_realm_ready:
					reconnect_attempts = 0
					realm_watchdog_ack_seq = -1
					realm_watchdog_deadline_msec = Time.get_ticks_msec() + REALM_ACK_TIMEOUT_MS
				realm_ready = true
				_set_link("realm_online", "Verified account realm")
				if first_realm_ready and safe_chat:
					_send({"type":"chat_mode","free":free_chat})
			var collection:Variant=data.get("collection",null)
			var next_collection:Dictionary=collection.duplicate(true) if data.get("scope","")=="verified_character" and collection is Dictionary and collection.get("ready",false)==true else {}
			var collection_changed:=next_collection!=shared_collection
			shared_collection=next_collection
			if collection_changed and is_instance_valid(game.hud.windows) and game.hud.windows.visible and game.hud.windows.mode=="journal":
				game.hud.windows.redraw.call_deferred()
			if data.get("wardrobe") is Dictionary:
				shared_wardrobe_owned = data.wardrobe.get("owned",[])
				shared_wardrobe_locked = data.wardrobe.get("locked",[])
				last_sent_look = ""
			if chorling_authority and data.get("chorlings") is Dictionary:
				_shared_chorling_state(data.chorlings)
			if encounter_ui != null and is_instance_valid(encounter_ui):
				encounter_ui.apply_loadout(data.get("loadout", {}))
			_attach_progression()
			if progression_ui != null and is_instance_valid(progression_ui):
				progression_ui.apply_state(data)
		"progression_reward":
			_attach_progression()
			_apply_server_reward(data)
			if progression_ui != null and is_instance_valid(progression_ui):
				progression_ui.show_reward(data)
			if chat_ui != null and is_instance_valid(chat_ui):
				var earned: Dictionary = data.get("earned", {})
				var source := str(data.get("source", "grove_sentinel"))
				var label := "Harmony Bell" if source == "chimecross_harmony_bell" else ("Sky Warden" if source == "sky_warden" else ("Underroot Vault" if source == "underroot_vault" else "Grove Sentinel"))
				if source.begins_with("exploration:"):
					label="Discovered "+str(data.get("name","a new place"))
					if bool(data.get("shared", false)):
						label+=" (shared by "+str(data.get("discovered_by","a party member"))+")"
				elif source not in ["chimecross_harmony_bell","sky_warden","underroot_vault","grove_sentinel"]:
					label=source.replace("_"," ").capitalize()
				chat_ui.show_notice("%s: +%d XP, +%d Bells%s" % [label, int(earned.get("xp", 0)), int(earned.get("coins", 0)), ", +1 Sentinel Leaf" if int(earned.get("sentinel_leaf", 0)) > 0 else ""])
				# Server-authored material hint on gather-site discoveries:
				# ties exploration to crafting (signature materials teach recipes).
				var hint := str(data.get("hint", ""))
				if source.begins_with("exploration:") and hint != "":
					chat_ui.show_notice(hint)
		"world_interactable_state":
			if data.get("id", "") == "chimecross_harmony_bell":
				bell_state = data.duplicate()
		"world_interaction_event":
			if data.get("id", "") == "chimecross_harmony_bell":
				if bell_ui != null and is_instance_valid(bell_ui):
					bell_ui.show_event(data)
				if str(data.get("event", "")) == "harmony_activated":
					if bell_marker != null and is_instance_valid(bell_marker):
						bell_marker.celebrate()
					if game != null and game.combat != null:
						game.combat.ring(Vector3(2.2, 0.65, 1.8), 2.6, Color("eac77b"))
					if chat_ui != null and is_instance_valid(chat_ui):
						chat_ui.show_notice("Chimecross Harmony awakened by two adventurers!")
		"living_travel":
			if game!=null and game.player!=null and game.dungeon!=null and not game.dungeon.inside() and not game.in_combat():
				var target:=str(data.get("region",""))
				if target=="reedmarsh" and game.player.level<12:
					_warn("The marsh route opens at local level 12.")
					return
				var spawn: Dictionary=data.get("spawn",{})
				if target in ["chimecross","reedmarsh"] and spawn.has("x") and spawn.has("z"):
					game.dungeon._move(Vector3(float(spawn.x),0,float(spawn.z)))
					_warn("Waystone route: "+target.capitalize())
		"living_state":
			_attach_living()
			living_view.apply_world(data)
		"living_guide":
			if living_view!=null:
				living_view.show_guide(str(data.get("name","Guide")),str(data.get("text","")))
		"living_encounter_state":
			_attach_living()
			living_view.apply_enemy(data)
		"living_encounter_resources":
			if chorling_authority and data.has("chorling_remaining_ms"):
				chorling_ready_at=Time.get_ticks_msec()+int(data.chorling_remaining_ms)
			if living_view!=null:
				living_view.apply_resources(data)
		"living_encounter_hit":
			if game!=null and game.combat!=null and living_view!=null:
				var id:=str(data.get("enemy_id",""))
				if living_view.actors.has(id):
					game.combat.ring(living_view.actors[id].position+Vector3(0,.15,0),.7,Color("f2d281"))
		"living_encounter_pulse":
			if game!=null and game.combat!=null:
				game.combat.ring(Vector3(float(data.get("x",0)),.15,float(data.get("z",0))),float(data.get("radius",2.8)),Color("ed9864"))
		"settlement_state":
			if settlement_enabled:
				_attach_settlement()
				if is_instance_valid(settlement_view):settlement_view.apply_state(data)
		"settlement_personal":
			if is_instance_valid(settlement_view):settlement_view.apply_personal(data)
		"settlement_result":
			if is_instance_valid(settlement_view):settlement_view.apply_result(data)
		"settlement_error":
			if is_instance_valid(settlement_view):settlement_view.apply_error(data)
		"lebellia_state":
			if joined_map=="lebellia" and _map_id()=="lebellia":
				lebellia_calendar=data.duplicate(true)
				preload("res://scripts/lebellia.gd").decorate_season(game.world,str(data.get("season","")))
				if is_instance_valid(game.hud.windows) and game.hud.windows.visible and game.hud.windows.mode=="lebellia":game.hud.windows.redraw.call_deferred()
		"market_result":
			if marketplace_enabled and is_instance_valid(economy_ui):economy_ui.market_result(data)
		"market_error":
			if marketplace_enabled and is_instance_valid(economy_ui):economy_ui.market_error(data)
		"economy_state":
			_attach_economy()
			economy_ui.apply_state(data)
			var learned: Array = data.get("learned_recipes", [])
			if not learned.is_empty():
				var names: Array[String] = []
				for entry in learned:
					if entry is Dictionary:
						names.append(str(entry.get("name", entry.get("id", "recipe"))))
				if not names.is_empty():
					_warn("Recipe learned: " + ", ".join(names))
					if chat_ui != null and is_instance_valid(chat_ui):
						chat_ui.show_notice("Recipe learned: " + ", ".join(names) + " — see Crafting in your Field Satchel.")
		"economy_notice":
			if economy_ui != null and is_instance_valid(economy_ui):
				economy_ui.notice(str(data.get("notice","")))
		"trade_state":
			_attach_economy()
			var needs_inventory: bool = economy_ui.state.is_empty()
			economy_ui.apply_trade(data)
			if needs_inventory:
				_send({"type":"economy_get"})
		"commission_state":
			if commission_enabled:
				_attach_economy()
				var needs_bag: bool = economy_ui.state.is_empty()
				economy_ui.apply_commission(data)
				if needs_bag:
					_send({"type":"economy_get"})
		"commission_closed":
			if economy_ui != null and is_instance_valid(economy_ui):
				economy_ui.close_commission(str(data.get("notice","Commission closed.")))
		"trade_closed":
			if economy_ui != null and is_instance_valid(economy_ui):
				economy_ui.close_trade(str(data.get("notice","Trade closed.")))
		"social_state":
			_attach_social()
			friend_notes.clear()
			for f in data.get("friends", []):
				if f is Dictionary and not str(f.get("note", "")).is_empty():
					friend_notes[str(f.get("handle", ""))] = str(f.get("note", ""))
			ignored_handles.clear()
			for h in _rows(data.get("mutes", [])):
				if h is String and not h.is_empty():
					ignored_handles[h.to_lower()] = true
			blocked_handles.clear()
			for h in _rows(data.get("blocks", [])):
				if h is String and not h.is_empty():
					blocked_handles[h.to_lower()] = true
			social_ui.viewed_home={}
			social_ui.apply_state(data)
		"social_home_view":
			_attach_social()
			social_ui.show_home(data)
		"social_notice":
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.notice(str(data.get("notice","")))
			if chat_ui != null and is_instance_valid(chat_ui) and not str(data.get("notice","")).is_empty():
				chat_ui.show_notice(str(data.get("notice","")))
		"social_meet_invite":
			_attach_social()
			social_ui.meet_invite(data)
		"social_rendezvous":
			meet_ticket = str(data.get("ticket",""))
			meet_region = str(data.get("region",""))
			if joined_map == meet_region:
				socket.close(1000,"friend rendezvous")
				_clear()
				reconnect_attempts = 0
				_retry_later()
			else:
				if chat_ui != null:
					chat_ui.show_notice("Friend accepted. Travel to "+meet_region+" by ferry within two minutes.")
		"dungeon_state":
			_attach_dungeon()
			dungeon_ui.apply_state(data)
		"dungeon_closed":
			if dungeon_ui != null and is_instance_valid(dungeon_ui):
				dungeon_ui.close_panel()
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice(str(data.get("notice", "Expedition closed.")))
		"encounter_resources":
			if chorling_authority and data.has("chorling_remaining_ms"):
				chorling_ready_at=Time.get_ticks_msec()+int(data.chorling_remaining_ms)
			if encounter_ui != null and is_instance_valid(encounter_ui):
				encounter_ui.apply_resources(data)
		"encounter_state":
			if not str(data.get("id", "")) in ["grove_sentinel", "sky_warden"]:
				return
			var pulse_started := data.get("pulse") is Dictionary and not (encounter_state.get("pulse") is Dictionary)
			encounter_state = data.duplicate()
			if encounter_actor == null or not is_instance_valid(encounter_actor):
				var actor := Visual.new()
				actor.configure(str(data.get("name", "Grove Sentinel")), str(data.get("art", "golem")), true)
				actor.process_mode = Node.PROCESS_MODE_ALWAYS
				add_child(actor)
				encounter_actor = actor
			encounter_actor.apply_snapshot(data)
			encounter_actor.visible = int(data.get("hp", 0)) > 0
			if pulse_started and game != null and game.combat != null:
				var center := Vector3(float(data.get("x", 5.0)), 0.65, float(data.get("z", 4.0)))
				game.combat.ring(center, float(data.pulse.get("radius", 2.8)), Color("efcf86"))
		"encounter_support_event":
			if encounter_ui != null and is_instance_valid(encounter_ui):
				encounter_ui.show_support(data)
		"encounter_tactic", "living_encounter_tactic":
			if game!=null and game.combat!=null:
				var center:=Vector3(float(encounter_state.get("x",5.0)),.15,float(encounter_state.get("z",4.0)))
				if living_view!=null and living_view.actors.has(str(data.get("enemy_id",""))):
					center=living_view.actors[str(data.enemy_id)].position+Vector3(0,.15,0)
				var tint:=Color("a1dfc2") if data.get("effect","")=="ward" else Color("b4c4f5")
				game.combat.ring(center,1.4,tint)
			if chat_ui!=null:
				chat_ui.show_notice(str(data.get("source_name","Ally"))+" used "+str(data.get("ability_name","Tactical art")))
		"encounter_pulse":
			if game != null and game.combat != null:
				var center := Vector3(float(data.get("x", 5.0)), 0.65, float(data.get("z", 4.0)))
				game.combat.ring(center, float(data.get("radius", 2.8)), Color("f4a76b"))
		"encounter_hit":
			if encounter_ui != null and is_instance_valid(encounter_ui):
				encounter_ui.show_hit(data)
			if bool(data.get("action", "") == "skill") and game != null and game.combat != null:
				var center := Vector3(float(encounter_state.get("x", 5.0)), 0.65, float(encounter_state.get("z", 4.0)))
				game.combat.ring(center, 1.3, Color("efcf86"))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.add_message(str(encounter_state.get("name", "Grove Sentinel")), "%s struck for %d damage%s" % [str(data.get("source_name", "Adventurer")), int(data.get("damage", 0)), " — defeated!" if bool(data.get("defeated", false)) else ""], "event")
		"party_invite":
			pending_party_invite = str(data.get("invite_id", ""))
			pending_party_invite_expires_at = float(data.get("expires_at", 0.0))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_party_invite(str(data.get("name", "Adventurer")))
				chat_ui.show_notice("%s invited you to a party. Tap Accept or Decline, or type /accept or /decline." % str(data.get("name", "Adventurer")))
		"party_invite_sent":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Party invitation sent")
		"party_state":
			party_members = data.get("members", []) if data.get("members") is Array else []
			party_leader_id = str(data.get("leader", ""))
			party_member_count = party_members.size()
			_refresh_social_status()
			_refresh_ping_button()
			if chat_ui != null and is_instance_valid(chat_ui):
				var member_names: Array[String] = []
				for member in _rows(data.get("members")):
					if member is Dictionary:
						member_names.append(str(member.get("name", "Adventurer")) + (" (leader)" if str(member.get("id", "")) == party_leader_id else "") + ("" if _flag(member.get("online"), true) else " (away)"))
				var party_line := "Party: " + ", ".join(member_names)
				if not party_banner.is_empty():
					party_line += " — Banner: " + party_banner
				chat_ui.show_notice(party_line)
		"party_left":
			party_member_count = 0
			party_members = []
			party_leader_id = ""
			pending_ready_check = ""
			_apply_party_markers([])
			party_banner = ""
			party_banner_by = ""
			party_loot_rule = "free_for_all"
			party_loot_turn_name = ""
			_refresh_loot_buttons()
			_refresh_social_status()
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("You left the party")
		"party_kicked":
			party_member_count = 0
			party_members = []
			party_leader_id = ""
			pending_ready_check = ""
			_apply_party_markers([])
			party_banner = ""
			party_banner_by = ""
			party_loot_rule = "free_for_all"
			party_loot_turn_name = ""
			_refresh_loot_buttons()
			_refresh_social_status()
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("You were removed from the party by %s" % str(data.get("name", "the party leader")))
		"party_kick_sent":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Removed %s from the party" % str(data.get("name", "Adventurer")))
		"party_promote_sent":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s now leads the party" % str(data.get("name", "Adventurer")))
		"party_invite_declined":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s declined your party invitation" % str(data.get("name", "Adventurer")))
		"party_markers":
			var marker_rows: Array = data.get("markers", []) if data.get("markers") is Array else []
			_apply_party_markers(marker_rows)
			if chat_ui != null and is_instance_valid(chat_ui):
				if marker_rows.is_empty():
					chat_ui.show_notice("Party markers: none — the leader tags with /mark Name bell")
				else:
					var marker_parts: Array[String] = []
					for row in marker_rows:
						if row is Dictionary:
							marker_parts.append("[%s] %s" % [str(row.get("marker", "")), str(row.get("name", "Adventurer"))])
					chat_ui.show_notice("Party markers: " + ", ".join(marker_parts))
		"party_banner":
			party_banner = str(data.get("text", "")).left(80)
			party_banner_by = str(data.get("by_name", ""))
			if bool(data.get("announce", false)) and chat_ui != null and is_instance_valid(chat_ui):
				if party_banner.is_empty():
					chat_ui.show_notice("Party banner: none — the leader pins a goal with /banner <goal>")
				else:
					var banner_line := "Party banner: " + party_banner
					if not party_banner_by.is_empty():
						banner_line += " (pinned by " + party_banner_by + ")"
					chat_ui.show_notice(banner_line)
		"party_loot_rule":
			party_loot_rule = str(data.get("rule", "free_for_all"))
			var loot_turn: Dictionary = data.get("turn", {}) if data.get("turn") is Dictionary else {}
			party_loot_turn_name = str(loot_turn.get("name", ""))
			_refresh_loot_buttons()
			if bool(data.get("announce", false)) and chat_ui != null and is_instance_valid(chat_ui):
				var loot_label: String = {"free_for_all": "free-for-all (first to a drop keeps it)", "round_robin": "round-robin (take turns picking)", "need_greed": "need/greed (tap Need / Greed / Pass above chat, or /roll need, /roll greed, or /roll pass)"}.get(party_loot_rule, party_loot_rule)
				var loot_line := "Party loot: " + loot_label
				if party_loot_rule == "round_robin" and not party_loot_turn_name.is_empty():
					loot_line += " — next pick: " + party_loot_turn_name
				var loot_by := str(data.get("by_name", ""))
				if not loot_by.is_empty():
					loot_line += " (set by " + loot_by + ")"
				chat_ui.show_notice(loot_line)
		"party_loot_roll":
			if chat_ui != null and is_instance_valid(chat_ui):
				if str(data.get("choice", "")) == "pass":
					chat_ui.show_notice("%s passes on loot" % str(data.get("name", "Adventurer")))
				else:
					chat_ui.show_notice("%s rolls %s: %d" % [str(data.get("name", "Adventurer")), str(data.get("choice", "")).capitalize(), int(data.get("roll", 0))])
		"party_ping":
			var ping_kind_in := str(data.get("kind", ""))
			if ping_kind_in in PARTY_PING_KINDS:
				var ping_name := str(data.get("name", "Adventurer"))
				if chat_ui != null and is_instance_valid(chat_ui):
					chat_ui.show_notice("Party ping: %s — %s" % [ping_name, str(PARTY_PING_LABELS.get(ping_kind_in, ping_kind_in))])
				# Nameplate flash: payloads carry name + kind only, so resolve
				# the actor through the party roster (ambiguous name: notice only).
				var ping_actor_id := ""
				var ping_ambiguous := false
				for member in party_members:
					if member is Dictionary and str(member.get("name", "")).to_lower() == ping_name.to_lower():
						if not ping_actor_id.is_empty():
							ping_ambiguous = true
						ping_actor_id = str(member.get("id", ""))
				if not ping_ambiguous and peers.has(ping_actor_id):
					var ping_actor = peers[ping_actor_id]
					if is_instance_valid(ping_actor) and ping_actor.has_method("set_ping"):
						ping_actor.set_ping(ping_kind_in)
		"party_ready_check":
			pending_ready_check = str(data.get("check_id", ""))
			if chat_ui != null and is_instance_valid(chat_ui):
				var ready_names: Array[String] = []
				var waiting_names: Array[String] = []
				var not_ready_names: Array[String] = []
				for member in _rows(data.get("members")):
					if member is Dictionary:
						var member_name := str(member.get("name", "Adventurer"))
						if member.get("ready") == true:
							ready_names.append(member_name)
						elif member.get("ready") == false:
							not_ready_names.append(member_name)
						else:
							waiting_names.append(member_name)
				var parts: Array[String] = []
				if not ready_names.is_empty():
					parts.append("ready: " + ", ".join(ready_names))
				if not not_ready_names.is_empty():
					parts.append("not ready: " + ", ".join(not_ready_names))
				if not waiting_names.is_empty():
					parts.append("waiting on: " + ", ".join(waiting_names))
				chat_ui.show_notice("Ready check from %s — %s. Tap Ready or Not Ready, or answer /ready or /notready." % [str(data.get("name", "the party leader")), "; ".join(parts)])
			_refresh_ready_buttons(str(data.get("name", "")))
		"party_ready_result":
			pending_ready_check = ""
			_refresh_ready_buttons()
			if chat_ui != null and is_instance_valid(chat_ui):
				if bool(data.get("all_ready", false)):
					chat_ui.show_notice("Ready check: everyone is ready (%d/%d) — go!" % [int(data.get("ready_count", 0)), int(data.get("total", 0))])
				else:
					var not_ready: Array = data.get("not_ready", []) if data.get("not_ready") is Array else []
					chat_ui.show_notice("Ready check: %d/%d ready%s — not ready: %s" % [int(data.get("ready_count", 0)), int(data.get("total", 0)), " (timed out)" if bool(data.get("expired", false)) else "", ", ".join(not_ready.map(func(n): return str(n)))])
		"duel_challenge":
			pending_duel_challenge = str(data.get("challenge_id", ""))
			pending_duel_expires_at = float(data.get("expires_at", 0.0))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s challenges you to a friendly tap-spar (first to %d gentle taps, no harm done). Tap Accept or Decline, or type /duel accept or /duel decline." % [str(data.get("name", "Adventurer")), int(data.get("target_taps", 3))])
			_refresh_duel_buttons(str(data.get("name", "")))
		"duel_challenge_sent":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Duel challenge sent to %s — they can accept or decline freely" % str(data.get("name", "Adventurer")))
		"duel_declined":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s declined the duel — no hard feelings" % str(data.get("name", "Adventurer")))
		"duel_decline_sent":
			pass # the /duel decline command already noticed locally
		"duel_left":
			pending_duel_challenge = ""
			pending_duel_expires_at = 0.0
			_refresh_duel_buttons()
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Duel challenge withdrawn")
		"duel_started":
			pending_duel_challenge = ""
			pending_duel_expires_at = 0.0
			_refresh_duel_buttons()
			duel_opponent_name = str(data.get("opponent", "Adventurer"))
			_refresh_duel_buttons()
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Tap-spar with %s begins — first to %d gentle taps. Stay close and tap Tap! (or /duel tap)!" % [duel_opponent_name, int(data.get("target_taps", 3))])
		"duel_tap":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s lands a gentle tap — you %d, %s %d (first to %d)" % [str(data.get("name", "Adventurer")), int(data.get("your_taps", 0)), str(data.get("opponent", "Adventurer")), int(data.get("opponent_taps", 0)), int(data.get("target_taps", 3))])
		"duel_ended":
			var duel_opponent := duel_opponent_name
			duel_opponent_name = ""
			_refresh_duel_buttons()
			if chat_ui != null and is_instance_valid(chat_ui):
				var duel_winner_value: Variant = data.get("winner", null)
				var duel_winner := "" if duel_winner_value == null else str(duel_winner_value)
				var duel_reason := str(data.get("reason", ""))
				if not duel_winner.is_empty():
					var winner_taps := int(data.get("opponent_taps", 0)) if duel_winner == duel_opponent else int(data.get("your_taps", 0))
					var loser_taps := int(data.get("your_taps", 0)) if duel_winner == duel_opponent else int(data.get("opponent_taps", 0))
					chat_ui.show_notice("Tap-spar over — %s wins %d–%d. Well played, both!" % [duel_winner, winner_taps, loser_taps])
				elif duel_reason == "time":
					chat_ui.show_notice("Tap-spar over — time! A friendly draw at %d–%d" % [int(data.get("your_taps", 0)), int(data.get("opponent_taps", 0))])
				elif duel_reason == "distance":
					chat_ui.show_notice("Tap-spar over — you wandered too far apart")
				elif duel_reason == "unavailable":
					chat_ui.show_notice("That duel could not start")
				else:
					chat_ui.show_notice("Tap-spar over — %s stepped away" % str(data.get("opponent", "Adventurer")))
		"chat_mute_ack":
			var ack_id := str(data.get("id", ""))
			var ack_muted: bool = data.get("muted", false) is bool and data.get("muted", false)
			if ack_muted:
				muted_peer_ids[ack_id] = true
			else:
				muted_peer_ids.erase(ack_id)
			if chat_ui != null and is_instance_valid(chat_ui):
				var ack_name := str(peer_names.get(ack_id, ""))
				chat_ui.show_notice(("Muted %s — you will not see their chat" % ack_name) if ack_muted and not ack_name.is_empty() else (("Unmuted %s" % ack_name) if not ack_name.is_empty() else "Mute preference updated"))
		"chat_report_ack":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Report noted for this server session")
		"mail_report_ack":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Letter reported — noted for this server session")
		"mail_notice":
			_set_mail_unread(_num(data.get("unread", 0)))
			if mail_unread > 0 and chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("You have %d unread letter%s — /mail list to read" % [mail_unread, "" if mail_unread == 1 else "s"])
		"mail_sent":
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.apply_mail_sent(str(data.get("handle", "")))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Letter sent to " + str(data.get("handle", "Adventurer")))
		"mail_list":
			mail_ids = []
			var letters: Array = _dict_rows(data.get("letters"))
			if data.has("unread"):
				_set_mail_unread(_num(data.get("unread")))
			else:
				_set_mail_unread(letters.filter(func(l): return l is Dictionary and not _flag(l.get("read"))).size())
			for letter in letters:
				if letter is Dictionary:
					mail_ids.append(str(letter.get("id", "")))
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.apply_mail(data)
			if chat_ui != null and is_instance_valid(chat_ui):
				if letters.is_empty():
					chat_ui.show_notice("Your mailbox is empty. Send one from the Mail tab, or /mail send Name message")
				else:
					chat_ui.show_notice("Mailbox (%d) — /mail read N, /mail delete N:" % letters.size())
					for i in letters.size():
						var letter: Dictionary = _dict(letters[i])
						chat_ui.show_notice("%d. %s%s: %s" % [i + 1, "• " if not _flag(letter.get("read")) else "", str(letter.get("from", "Adventurer")), str(letter.get("preview", ""))])
		"mail_letter":
			if data.has("unread"):
				_set_mail_unread(_num(data.get("unread")))
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.apply_mail_letter(data)
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.add_message(str(data.get("from", "Adventurer")), str(data.get("text", "")), "mail")
		"mail_deleted":
			mail_ids.erase(str(data.get("id", "")))
			if social_ui != null and is_instance_valid(social_ui):
				social_ui.apply_mail_deleted(str(data.get("id", "")))
			if data.has("unread"):
				_set_mail_unread(_num(data.get("unread")))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Letter deleted (%d remaining)" % _num(data.get("remaining")))
		"guild_presence":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Guild — " + str(data.get("name", "your guild")) + ":")
				for member in _rows(data.get("members")):
					if member is Dictionary:
						var seen := ""
						if not _flag(member.get("online")) and member.get("last_seen") != null:
							seen = " (last seen " + Time.get_datetime_string_from_unix_time(int(_num(member.get("last_seen")) / 1000)).replace("T", " ") + " UTC)"
						chat_ui.show_notice("%s %s (%s)%s" % ["●" if _flag(member.get("online")) else "○", str(member.get("handle", "Adventurer")), str(member.get("role", "member")), seen])
		"guild_presence_event":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("%s %s the shared world" % [str(data.get("handle", "A guildmate")), "joined" if _flag(data.get("online")) else "left"])
			if social_panel_open() and social_ui.section == "guild":
				_send({"type":"social_get"})
		"guild_motd_event":
			if chat_ui != null and is_instance_valid(chat_ui):
				var motd_text := str(data.get("text", ""))
				if motd_text.is_empty():
					chat_ui.show_notice("Your guild message of the day was cleared.")
				else:
					var motd_by := str(data.get("by", ""))
					chat_ui.show_notice("Guild message of the day: " + motd_text + ((" — " + motd_by) if not motd_by.is_empty() else ""))
			if social_panel_open() and social_ui.section == "guild":
				_send({"type":"social_get"})
		"guild_events":
			if social_ui != null and is_instance_valid(social_ui):social_ui.apply_guild_events(data)
			guild_event_ids = []
			var board: Array = _dict_rows(data.get("events"))
			for ev0 in board:
				if ev0 is Dictionary: guild_event_ids.append(_num(ev0.get("id")))
			if chat_ui != null and is_instance_valid(chat_ui):
				var query := guild_event_filter_query
				guild_event_filter_query = ""
				if board.is_empty():
					chat_ui.show_notice("No guild events posted — add one with /event post Title | when | note")
				else:
					var shown := 0
					for ev0 in board:
						if ev0 is Dictionary and guild_event_matches(ev0, query):
							shown += 1
					if query.strip_edges().is_empty():
						chat_ui.show_notice("Guild events (%s):" % str(data.get("name", "your guild")))
					else:
						chat_ui.show_notice("Guild events (%s, %d of %d matching \"%s\") — numbers unchanged:" % [str(data.get("name", "your guild")), shown, board.size(), query.strip_edges()])
						if shown == 0:
							chat_ui.show_notice("No guild events match — /events shows the whole board.")
					for i in board.size():
						var ev: Dictionary = _dict(board[i])
						var line := "%d. %s — %s (by %s)" % [i + 1, str(ev.get("title", "")), str(ev.get("when", "")), str(ev.get("by", ""))]
						if not str(ev.get("note", "")).is_empty(): line += " · " + str(ev.get("note", ""))
						var going: Array = _rows(ev.get("rsvps")).map(func(n): return str(n))
						line += " · going: " + (", ".join(going) if not going.is_empty() else "nobody yet")
						if _flag(ev.get("rsvped")): line += " (you are signed up)"
						line += " · /event rsvp %d" % (i + 1)
						if _flag(ev.get("can_remind")) and guild_event_remind_enabled: line += ", /event remind %d" % (i + 1)
						if _flag(ev.get("can_cancel")): line += ", /event cancel %d" % (i + 1)
						if guild_event_matches(ev, query):
							chat_ui.show_notice(line)
		"guild_event_reminder":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Guild event reminder: %s — %s (from %s). You are signed up; /events shows the board." % [str(data.get("title", "")), str(data.get("when", "")), str(data.get("by", ""))])
		"guild_event_notice":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("New guild event: %s — %s (by %s). /events to see the board." % [str(data.get("title", "")), str(data.get("when", "")), str(data.get("by", ""))])
		"who":
			who_names.clear()
			var players: Array = _dict_rows(data.get("players"))
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice("Online in the shared world (%d):" % _num(data.get("total"), players.size()))
				for entry in players:
					if entry is Dictionary:
						var line := "● " + str(entry.get("name", "Adventurer"))
						var who_title := str(entry.get("title", ""))
						if not who_title.is_empty():
							line += ", " + who_title
						var calling := str(entry.get("class_id", "")).replace("_", " ").capitalize()
						var region := str(entry.get("region", "")).replace("_", " ").capitalize()
						if not calling.is_empty():
							line += " — " + calling
						if not region.is_empty():
							line += " · " + region
						if _flag(entry.get("in_party")):
							line += " (in a party)"
						if _flag(entry.get("away")):
							line += " (away: " + str(entry.get("away_message", "")) + ")"
						if _flag(entry.get("self")):
							line += " (you)"
						chat_ui.show_notice(line)
				if _flag(data.get("truncated")):
					chat_ui.show_notice("…and more — filter with /who name-or-region")
				chat_ui.show_notice("Whisper anyone listed with /w Name message")
			for entry in players:
				if entry is Dictionary and str(entry.get("id", "")) != peer_id:
					who_names[str(entry.get("id", ""))] = str(entry.get("name", ""))
		"inspect":
			if chat_ui != null and is_instance_valid(chat_ui):
				var card := "● " + str(data.get("name", "Adventurer"))
				var card_title := str(data.get("title", ""))
				if not card_title.is_empty():
					card += ", " + card_title
				var card_calling := str(data.get("class_id", "")).replace("_", " ").capitalize()
				if not card_calling.is_empty():
					card += " — " + card_calling
				if data.get("level") != null:
					card += " Lv" + str(int(data.level))
				var card_region := str(data.get("region", "")).replace("_", " ").capitalize()
				if not card_region.is_empty():
					card += " · " + card_region
				if bool(data.get("self", false)):
					card += " (you)"
				chat_ui.show_notice(card)
				var card_bits: Array[String] = []
				var companion := str(data.get("companion", "")).capitalize()
				if not companion.is_empty():
					card_bits.append("companion " + companion)
				if bool(data.get("same_party", false)):
					card_bits.append("in your party")
				elif bool(data.get("in_party", false)):
					card_bits.append("in a party")
				if bool(data.get("looking_for_group", false)):
					card_bits.append("looking for a group — /invite or /w them")
				if bool(data.get("away", false)):
					card_bits.append("away: " + str(data.get("away_message", "")))
				chat_ui.show_notice("  " + (" · ".join(card_bits) if not card_bits.is_empty() else "wandering the roots"))
		"title":
			if chat_ui != null and is_instance_valid(chat_ui):
				var worn := str(data.get("title", ""))
				chat_ui.show_notice("Your title: " + (worn if not worn.is_empty() else "none — /title sprout to wear one"))
				for entry in data.get("titles", []):
					if entry is Dictionary:
						var mark := "● " if bool(entry.get("earned", false)) else "○ "
						var row := mark + str(entry.get("label", "")) + " — " + str(entry.get("requirement", ""))
						if str(entry.get("id", "")) == str(data.get("selected", "")):
							row += " (wearing)"
						chat_ui.show_notice(row)
				chat_ui.show_notice("Wear one with /title bell friend, the Title button in chat, or /title clear")
				chat_ui.show_title_picker(data.get("titles", []), str(data.get("selected", "")), worn)
				if is_instance_valid(game) and is_instance_valid(game.hud):
					game.hud.touch.release()
					game.hud._process(0.0)
		"title_event":
			var title_id := str(data.get("id", ""))
			var title_text := str(data.get("title", ""))
			if title_text.is_empty():
				peer_titles.erase(title_id)
			else:
				peer_titles[title_id] = title_text
			var titled_actor = peers.get(title_id)
			if titled_actor != null and is_instance_valid(titled_actor) and titled_actor.has_method("set_title"):
				titled_actor.set_title(title_text)
		"away":
			# Wave 90: label state comes from the ack, not the tap, so
			# a cooldown refusal cannot strand the button on Back.
			self_away = bool(data.get("away", false))
			_refresh_away_button()
			if chat_ui != null and is_instance_valid(chat_ui):
				if bool(data.get("away", false)):
					var away_line := "You are away: " + str(data.get("away_message", "")) + " — /back when you return"
					if _flag(data.get("hidden")):
						away_line += " (your presence is hidden, so others will not see this)"
					chat_ui.show_notice(away_line)
				else:
					chat_ui.show_notice("Welcome back — away status cleared")
		"away_event":
			var away_id := str(data.get("id", ""))
			if bool(data.get("away", false)):
				peer_away[away_id] = true
			else:
				peer_away.erase(away_id)
			var away_actor = peers.get(away_id)
			if away_actor != null and is_instance_valid(away_actor) and away_actor.has_method("set_away"):
				away_actor.set_away(bool(data.get("away", false)))
		"away_notice":
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.show_notice(str(data.get("name", "They")) + " is away: " + str(data.get("message", "")))
		"lfg":
			lfg_names.clear()
			var seekers: Array = _dict_rows(data.get("players"))
			if chat_ui != null and is_instance_valid(chat_ui):
				if seekers.is_empty():
					chat_ui.show_notice("Nobody is looking for a group right now — list yourself with /lfg what-you-want-to-run")
				else:
					chat_ui.show_notice("Looking for a group (%d):" % _num(data.get("total"), seekers.size()))
					for entry in seekers:
						if entry is Dictionary:
							var line := "● " + str(entry.get("name", "Adventurer"))
							var lfg_title := str(entry.get("title", ""))
							if not lfg_title.is_empty():
								line += ", " + lfg_title
							var calling := str(entry.get("class_id", "")).replace("_", " ").capitalize()
							var region := str(entry.get("region", "")).replace("_", " ").capitalize()
							if not calling.is_empty():
								line += " — " + calling
							if entry.get("level") != null:
								line += " Lv" + str(_num(entry.get("level")))
							if not region.is_empty():
								line += " · " + region
							var note := str(entry.get("note", ""))
							line += " — " + (note if not note.is_empty() else "looking for a party")
							line += " (%d min left)" % _num(entry.get("minutes_left"))
							if _flag(entry.get("self")):
								line += " (you)"
							chat_ui.show_notice(line)
					if _flag(data.get("truncated")):
						chat_ui.show_notice("…and more — filter with /lfg list name-region-or-note")
					chat_ui.show_notice("Whisper a seeker with /w Name message, or /invite Name when you are nearby")
					if not _flag(data.get("self_listed")):
						chat_ui.show_notice("List yourself with /lfg what-you-want-to-run (30 minutes, /lfg off to clear)")
			for entry in seekers:
				if entry is Dictionary and str(entry.get("id", "")) != peer_id:
					lfg_names[str(entry.get("id", ""))] = str(entry.get("name", ""))
			if social_ui != null and is_instance_valid(social_ui):social_ui.apply_lfg(data)
		"lfg_ack":
			if social_ui != null and is_instance_valid(social_ui):social_ui.apply_lfg_ack(data)
			if chat_ui != null and is_instance_valid(chat_ui):
				if _flag(data.get("listed")):
					var note := str(data.get("note", ""))
					chat_ui.show_notice("You are listed as looking for a group%s for %d minutes — /lfg off clears it, joining a party clears it too" % [(" — " + note) if not note.is_empty() else "", _num(data.get("minutes_left"), 30)])
					if _flag(data.get("hidden")):
						chat_ui.show_notice("Note: your presence is set to hidden, so other players will not see your listing until you share presence again")
				elif _flag(data.get("was_listed")):
					chat_ui.show_notice("Your looking-for-group listing is cleared")
				else:
					chat_ui.show_notice("You were not listed as looking for a group")
		"party_deed":
			if game != null and game.town != null:
				game.town.credit_kill(str(data.get("kind","")), bool(data.get("discord",false)), bool(data.get("aloft",false)))
		"chat_mode":
			chat_phrases = data.get("phrases", {})
			if chat_ui != null and is_instance_valid(chat_ui):
				chat_ui.set_phrases(chat_phrases if safe_chat else {})
				chat_ui.show_notice("Typed chat is on. Never share your name, address, phone or school." if free_chat else "Typed chat is off. Tap Say for set phrases.")
		"chat_history":
			if chat_ui != null and is_instance_valid(chat_ui):
				for chat in _rows(data.get("messages")):
					if chat is Dictionary:
						chat_ui.add_message(str(chat.get("name", "")), str(chat.get("text", "")), str(chat.get("channel", "world")))
		"chat":
			if str(data.get("channel", "")) == "whisper":
				if str(data.get("id", "")) == peer_id:
					# Own echo: label with the recipient so the thread reads clearly.
					if chat_ui != null and is_instance_valid(chat_ui):
						chat_ui.add_message("→ " + str(data.get("target_name", "Adventurer")), str(data.get("text", "")), "whisper")
				else:
					peer_names[str(data.get("id", ""))] = str(data.get("name", ""))
					last_whisper_from_id = str(data.get("id", ""))
					last_whisper_from_name = str(data.get("name", ""))
					if chat_ui != null and is_instance_valid(chat_ui):
						chat_ui.add_message(str(data.get("name", "Adventurer")), str(data.get("text", "")), "whisper")
			else:
				peer_names[str(data.get("id", ""))] = str(data.get("name", ""))
				if chat_ui != null and is_instance_valid(chat_ui):
					chat_ui.add_message(str(data.get("name", "Adventurer")), str(data.get("text", "")), str(data.get("channel", "world")))
		"emote":
			peer_names[str(data.get("id", ""))] = str(data.get("name", ""))
			if chat_ui != null and is_instance_valid(chat_ui):
				var line := str(data.get("text", ""))
				if not str(data.get("target_name", "")).is_empty():
					line += " at " + str(data.get("target_name", ""))
				chat_ui.add_message(str(data.get("name", "Adventurer")), line, "emote")
		"player_join":
			if data.get("player") is Dictionary:
				_presence(data.player)
		"player_appearance":
			var id := str(data.get("id", ""))
			if peers.has(id) and is_instance_valid(peers[id]):
				peers[id].apply_snapshot(data)
		"player_moves":
			var moves: Variant=data.get("players",[])
			if moves is Array and moves.size()<=60:
				for move in moves:
					if move is Array and move.size()==3:
						var id:=str(move[0])
						if peers.has(id) and is_instance_valid(peers[id]):
							peers[id].apply_snapshot({"x":float(move[1]),"z":float(move[2])})
		"player_move":
			var id: String = str(data.get("id",""))
			if peers.has(id) and is_instance_valid(peers[id]):
				peers[id].apply_snapshot({"x":float(data.get("x",0.0)),"z":float(data.get("z",0.0))})
		"player_leave":
			var id: String = str(data.get("id",""))
			if peers.has(id):
				peer_names.erase(id)
				if is_instance_valid(peers[id]):
					peers[id].queue_free()
				peers.erase(id)
			_refresh_social_status()
		"error":
			if economy_ui != null and is_instance_valid(economy_ui) and str(data.get("code","")).begins_with("economy_"):
				economy_ui.notice(str(data.get("code","")).replace("_"," "))
			if social_ui != null and is_instance_valid(social_ui) and (str(data.get("code","")).begins_with("social_") or str(data.get("code","")).begins_with("guild_")):
				social_ui.notice(_social_error_text(str(data.get("code",""))))
			var code: String = str(data.get("code", "error"))
			if persistent_mode and (not realm_can_play() or code in ["realm_unavailable", "realm_mode_required", "realm_region_unavailable", "unauthorized", "already_online", "account_required", "character_not_found", "character_storage_unavailable", "account_storage_unavailable", "world_join_unavailable"]):
				_realm_stop("Realm admission or identity unavailable")
				return
			if housing_pending and code.begins_with("social_home_"):
				housing_pending=false
				if is_instance_valid(social_ui):social_ui.notice("Cottage entry unavailable. Check access and doorway.")
				return
			if code == "character_selection_required":
				return
			if code == "character_cooldown" and authed:
				# Transient server attempt window, not an account failure:
				# resend the same create/select shortly (bounded), never
				# demote to guest for a cooldown.
				if character_retry_packet.is_empty() or character_retry_count >= 5:
					_fall_back_to_guest(code)
				else:
					character_retry_count += 1
					character_retry_remaining = 6.0
				return
			if code in ["save_rate_limited", "save_storage_unavailable"]:
				cloud_pending = false
				if code == "save_rate_limited" and authed and not cloud_ready and save_retry_count < 5:
					save_retry_count += 1
					save_retry_remaining = 1.2
				return
			if code == "invalid_save":
				cloud_pending = false
				cloud_blocked = true
				return
			if authed and code == "handle_taken":
				_create_character()
			elif authed and code == "invalid_character":
				identity = "Bellkeeper_%03d" % randi_range(100, 999)
				_create_character()
			elif authed and code in ["unauthorized", "already_online", "account_storage_unavailable", "character_storage_unavailable", "character_region_unavailable", "account_required", "character_not_found", "character_limit"]:
				_fall_back_to_guest(code)
			elif code == "invalid_session" and not guest_session.is_empty():
				_forget_guest()
				_send(_join_request())
			else:
				if code == "progression_save_unavailable":
					_warn("Shared reward could not be saved. No reward was granted.")
				elif chat_ui != null and is_instance_valid(chat_ui) and (code.begins_with("chat_") or code in ["invalid_chat", "party_required", "whisper_unavailable", "invalid_emote", "emote_target_unavailable", "mail_unavailable", "mail_target_unavailable", "mail_inbox_full", "mail_not_found", "invalid_mail", "guild_required", "who_cooldown", "invalid_who", "lfg_cooldown", "invalid_lfg", "lfg_in_party", "lfg_busy", "invalid_title", "title_not_earned", "title_cooldown", "invalid_away", "away_cooldown", "invalid_report", "report_rate_limited", "mute_cooldown"]):
					var friendly: String = {"chat_phrases_only": "Typed chat is off. Tap Say for set phrases, or ask a grown-up about /freechat on", "chat_duplicate": "You just said that — give it a moment or rephrase", "chat_cooldown": "Slow down a breath — chat is cooling down", "invalid_chat": "That message could not be sent", "party_required": "Join a party before using party chat", "whisper_unavailable": "That player is not available to whisper right now", "invalid_emote": "That emote is not known — try /emotes", "emote_target_unavailable": "That player is not nearby enough for an emote", "mail_unavailable": "Mail is not available on this server", "mail_target_unavailable": "No known player by that name to mail", "mail_inbox_full": "Their mailbox is full — try again later", "mail_not_found": "That letter is no longer in your mailbox", "invalid_mail": "That letter could not be sent (keep it under 280 characters, no links)", "guild_required": "You are not in a guild yet", "who_cooldown": "Give the online list a breath — try /who again in a moment", "invalid_who": "Use /who, or /who name-or-region to filter the online list", "lfg_cooldown": "Give the group board a breath — try /lfg list again in a moment", "invalid_lfg": "Use /lfg note (under 80 characters, no links), /lfg list, /lfg panel, or /lfg off", "lfg_in_party": "You are already in a party — leave it before listing as looking for a group", "lfg_busy": "The looking-for-group board is full right now — try again in a little while", "invalid_title": "That title is not known — /title lists the ones you can wear", "title_not_earned": "You have not earned that title yet — /title shows what each one asks", "title_cooldown": "Give titles a breath — try /title again in a moment", "invalid_away": "Use /away note (under 80 characters, no links), or /back to return", "away_cooldown": "Give away status a breath — try /away again in a moment", "invalid_report": "That report could not be sent — use /report Name spam|harassment|abuse|other (account holders stay reportable after logging off), or /mail report N reason before deleting the letter", "report_rate_limited": "Reports are capped for a little while — mute or ignore them meanwhile", "mute_cooldown": "Give mutes a breath — try again in a moment"}.get(code, "That message could not be sent")
					chat_ui.show_notice(friendly)
					if code.begins_with("lfg") or code == "invalid_lfg":
						if social_ui != null and is_instance_valid(social_ui) and social_ui.panel.visible and social_ui.section == "group":
							social_ui.notice(friendly)
					if code.begins_with("mail_") or code == "invalid_mail":
						if social_ui != null and is_instance_valid(social_ui) and social_ui.panel.visible and social_ui.section == "mail":
							social_ui.notice(friendly)
				elif chat_ui != null and is_instance_valid(chat_ui) and code in ["party_target_unavailable", "party_full", "party_invite_cooldown", "party_invites_busy", "invalid_party_invite", "party_kick_unavailable", "party_promote_unavailable", "ready_check_unavailable", "ready_check_active", "ready_check_cooldown", "duel_unavailable", "duel_cooldown", "duel_too_far", "duel_tap_cooldown", "inspect_unavailable", "inspect_cooldown", "party_marker_unavailable", "party_marker_cooldown", "party_loot_unavailable", "party_loot_cooldown", "party_roll_cooldown", "party_ping_unavailable", "party_ping_cooldown", "party_banner_unavailable", "party_banner_cooldown"]:
					chat_ui.show_notice({"party_target_unavailable": "That player cannot be invited right now", "party_full": "That party is full", "party_invite_cooldown": "Invitation already pending — wait a moment", "party_invites_busy": "Too many invitations outstanding", "invalid_party_invite": "That party invitation is no longer valid", "party_kick_unavailable": "Only the party leader can remove a member", "party_promote_unavailable": "Only the party leader can hand over leadership to an online member", "ready_check_unavailable": "No ready check to answer — the party leader starts one with /readycheck while the party is online", "ready_check_active": "A ready check is already running — wait for it to finish", "ready_check_cooldown": "Give the party a breath before the next ready check", "duel_unavailable": "That duel is not available right now", "duel_cooldown": "Give duels a breath — try again in a moment", "duel_too_far": "Too far for a gentle tap — step closer to your sparring partner", "duel_tap_cooldown": "Gentle taps need a breath between them", "inspect_unavailable": "That profile is not available right now — inspect someone nearby or in your party", "inspect_cooldown": "Give profiles a breath — try /inspect again in a moment", "party_marker_unavailable": "Only the party leader can tag online party members — try /mark Name bell, or /marks", "party_marker_cooldown": "Give markers a breath — try again in a moment", "party_loot_unavailable": "Only the party leader can set loot rules — /loot rules shows the current rule, /loot help explains, /loot next passes a round-robin pick", "party_loot_cooldown": "Give loot rules a breath — try again in a moment", "party_roll_cooldown": "Give rolls a breath — try again in a moment", "party_ping_unavailable": "Pings ring your party — join one with someone online, then /ping here (or help, look, ready, wait, go)", "party_ping_cooldown": "Give pings a breath — try again in a moment", "party_banner_unavailable": "Only the party leader can pin the banner — /banner shows the current goal, /banner help explains", "party_banner_cooldown": "Give the banner a breath — try again in a moment"}[code])
				elif chat_ui != null and is_instance_valid(chat_ui) and (code.begins_with("social_") or code.begins_with("guild_")):
					if social_ui == null or not is_instance_valid(social_ui) or not social_ui.panel.visible:
						chat_ui.show_notice(_social_error_text(code))
				else:
					_warn("Shared world: " + code)

static func _social_error_text(code: String) -> String:
	return {
		"social_account_required": "Friends and ignoring need a verified account in the shared world.",
		"social_cooldown": "Give the grove a breath, then try again.",
		"social_invalid_handle": "That handle does not look like a character name.",
		"social_target_unavailable": "No known player by that name — check the spelling.",
		"social_request_unavailable": "That friend request is no longer waiting.",
		"social_request_exists": "You already have a friend link or request with them.",
		"social_request_cooldown": "They declined recently — give it a day before asking again.",
		"social_friend_limit": "Your friends list is full.",
		"social_block_limit": "Your blocked list is full.",
		"social_mute_limit": "Your ignore list is full.",
		"social_mute_unavailable": "Ignoring is not available on this server yet.",
		"social_note_invalid": "That friend note could not be saved (keep it under 120 characters, no links).",
		"social_note_unavailable": "Notes are for accepted friends — add them first, then /note Name your note.",
		"social_note_limit": "Friend notes are full right now — try again later.",
		"social_invalid_action": "That social action is not available.",
		"social_busy": "The grove is busy — try again in a moment.",
		"social_meet_cooldown": "That rendezvous request is already waiting, or was just declined — give it a little while.",
		"social_storage_unavailable": "Social records are unavailable right now — try again shortly.",
		"guild_required": "You are not in a guild yet.",
		"guild_invalid_name_or_member": "That guild name cannot be used, or you are already in a guild.",
		"guild_name_taken": "That guild name is taken.",
		"guild_invite_unavailable": "That guild invitation is no longer available.",
		"guild_invite_limit": "Too many guild invitations are outstanding.",
		"guild_invite_cooldown": "They declined that guild invitation recently — give it a day before asking again.",
		"guild_full": "That guild is full.",
		"guild_permission_denied": "Your guild role cannot do that.",
		"guild_target_unavailable": "That guild member cannot be changed right now.",
		"guild_transfer_required": "Transfer guild leadership before leaving.",
		"guild_motd_invalid": "That message of the day could not be set (keep it under 160 characters, no links).",
		"guild_motd_unavailable": "Guild message of the day is not available on this server yet.",
		"guild_event_invalid": "That event could not be posted (title under 60, when under 40, note under 120 characters, no links).",
		"guild_event_limit": "The guild event board is full for now — cancel an event or wait for one to expire.",
		"guild_event_unavailable": "That guild event is no longer on the board — run /events for the current list.",
		"guild_event_no_rsvps": "Nobody else is signed up for that event yet — /events shows who is going.",
		"guild_event_remind_cooldown": "That event was reminded recently — give it a breath before reminding again.",
	}.get(code, "That could not be completed — try again shortly.")

# party_markers_v1: store id->marker and tag remote nameplates "[bell] Name".
func _apply_party_markers(rows: Array) -> void:
	party_markers.clear()
	for row in rows:
		if row is Dictionary and str(row.get("marker", "")) in PARTY_MARKER_IDS:
			party_markers[str(row.get("id", ""))] = str(row.get("marker", ""))
	for id in peers.keys():
		var actor = peers[id]
		if is_instance_valid(actor) and actor.has_method("set_party_marker"):
			actor.set_party_marker(str(party_markers.get(str(id), "")))

# Wave 65 player-eye: the click/tap-a-player menu existed since wave 27 but
# nothing told a new player about it when another player first appeared
# (only buried in Help). Once ever, name the first peer and the gesture.
func _maybe_first_peer_hint(peer_name: String) -> void:
	if game == null or not is_instance_valid(game) or chat_ui == null:
		return
	if bool(game.flags.get("peer_click_hint_seen", false)):
		return
	game.flags["peer_click_hint_seen"] = true
	game.save_game()
	var verb := "Click"
	if game.hud != null and game.hud.touch != null and game.hud.touch.active:
		verb = "Tap"
	var line := "%s %s (or their nameplate) to invite, whisper, inspect or trade." % [verb, peer_name]
	chat_ui.show_notice(line)
	if game.hud != null:
		game.hud.toast(line)

func _presence(player_data: Dictionary) -> void:
	var id: String = str(player_data.get("id",""))
	if id.is_empty() or id == peer_id:
		return
	peer_names[id] = str(player_data.get("name", "Adventurer"))
	if not peers.has(id):
		var actor := Visual.new()
		actor.presence_only = true
		actor.configure(str(player_data.get("name","Adventurer")),str(player_data.get("class_id","bellstaff")),false,str(player_data.get("look","")))
		actor.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(actor)
		peers[id] = actor
		_maybe_first_peer_hint(str(player_data.get("name", "Adventurer")))
		if actor.has_method("set_party_marker"):
			actor.set_party_marker(str(party_markers.get(id, "")))
		var plate_title := str(player_data.get("title", ""))
		if plate_title.is_empty():
			peer_titles.erase(id)
		else:
			peer_titles[id] = plate_title
		if actor.has_method("set_title"):
			actor.set_title(plate_title)
		if bool(player_data.get("away", false)):
			peer_away[id] = true
		else:
			peer_away.erase(id)
		if actor.has_method("set_away"):
			actor.set_away(bool(player_data.get("away", false)))
	peers[id].apply_snapshot(player_data)
	_refresh_social_status()


# Private native shared expedition, using this node's normal socket and process
# lifecycle. No guest token, cloud save or public activation. The scratch profile
# and explicit QA switch are mandatory; the server must negotiate exclusivity.
const QA_ROUTES=preload("res://scripts/underroot/routes.gd")
var qa_expedition:=false
var qa_ready:=false
var qa_failed:=""
var qa_region:=""
var qa_instance:=""
var qa_revision:=-1
var qa_character:=""
var qa_token:=""
var qa_pending:=""
var qa_deadline:=0
var qa_send_at:=0
var qa_seq:=0
var qa_view:Dictionary={}
var qa_origin:=Vector3.ZERO
var qa_last_result:Dictionary={}
var qa_previous_physics:=true
var qa_exchange_enabled:=false
var qa_economy_enabled:=false
var qa_encounters_enabled:=false
var qa_vault_enabled:=false
var qa_vault_state:Dictionary={}
var qa_vault_refresh_at:=0
const QA_VAULT=preload("res://scripts/underroot/shared_vault_view.gd")
const QA_VAULT_ACTOR=preload("res://scripts/underroot/shared_vault_actor.gd")
var qa_vault_vitals:Dictionary={}
var qa_vault_actor:Node3D
var qa_vault_status:Label3D
var qa_companions_enabled:=false
var qa_companion_state:Dictionary={}
const QA_DISCOVERY=preload("res://scripts/underroot/companion_discovery.gd")
var qa_encounter_view:Node3D
const QA_ENCOUNTERS=preload("res://scripts/underroot/shared_encounter_view.gd")
var qa_economy:Dictionary={}
var qa_supplies:Dictionary={}
var qa_previous_shift:=0
var qa_previous_shift_timer:=0.0

func qa_guard()->bool:
	if not QA_ROUTES.enabled() or not "--qa-underroot-live-client" in OS.get_cmdline_user_args():return false
	if not is_instance_valid(game) or not is_instance_valid(game.player):return false
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):return false
	return game.save_path.simplify_path().replace("\\","/")==scratch.path_join("underroot-wave03.json").simplify_path().replace("\\","/") and _arg("world-url").is_empty() and OS.get_environment("BELLROOT_WORLD_URL").is_empty()

func qa_region_allowed(id:String)->bool:
	return qa_expedition and qa_guard() and qa_ready and id==qa_region

func qa_begin(fixture:Dictionary)->bool:
	if not qa_guard() or connected or connecting or qa_expedition or not game.started or game.in_combat() or game.dungeon.inside():return false
	var url:=str(fixture.get("url",""))
	var token:=str(fixture.get("token",""))
	var character:=str(fixture.get("character",""))
	if not url.begins_with("ws://127.0.0.1:") or not url.ends_with("/world") or token.is_empty() or token.length()>8000 or character.is_empty():return false
	var port:=url.trim_prefix("ws://127.0.0.1:").trim_suffix("/world")
	if not port.is_valid_int() or int(port)<1 or int(port)>65535:return false
	if not game.world.region_stream.registry.enable_underroot_preview():return false
	socket=WebSocketPeer.new()
	if socket.connect_to_url(url)!=OK:return false
	qa_origin=game.player.global_position
	qa_previous_shift=game.refuge_shift
	qa_previous_shift_timer=game.refuge_shift_timer
	game.refuge_shift=0
	game.refuge_shift_timer=0.0
	qa_vault_enabled=false
	_qa_clear_vault()
	qa_vault_refresh_at=0
	qa_companions_enabled=false
	qa_companion_state.clear()
	qa_exchange_enabled=false
	qa_economy_enabled=false
	qa_economy.clear()
	qa_supplies.clear()
	qa_previous_physics=game.player.is_physics_processing()
	game.player.set_physics_process(false)
	game.player.velocity=Vector3.ZERO
	qa_token=token
	qa_character=character
	qa_expedition=true
	qa_ready=false
	qa_failed=""
	qa_revision=-1
	qa_region=""
	qa_instance=""
	qa_pending="join"
	qa_deadline=Time.get_ticks_msec()+12000
	qa_seq=0
	qa_view.clear()
	qa_last_result.clear()
	connecting=true
	joined=false
	return true

func qa_end(reason:String="")->void:
	if not qa_expedition:return
	qa_failed=reason
	qa_encounters_enabled=false
	if is_instance_valid(qa_encounter_view):
		qa_encounter_view.free()
		qa_encounter_view=null
	qa_vault_enabled=false
	_qa_clear_vault()
	qa_vault_refresh_at=0
	qa_companions_enabled=false
	qa_companion_state.clear()
	qa_exchange_enabled=false
	qa_economy_enabled=false
	qa_economy.clear()
	qa_supplies.clear()
	qa_ready=false
	qa_region=""
	qa_instance=""
	qa_revision=-1
	qa_pending=""
	qa_token=""
	qa_view.clear()
	qa_expedition=false
	if socket.get_ready_state()==WebSocketPeer.STATE_OPEN:socket.close(1000,"expedition ended")
	_clear()
	if is_instance_valid(game) and is_instance_valid(game.player):
		game.player.velocity=Vector3.ZERO
		game.player.set_physics_process(qa_previous_physics)
		game.refuge_shift=qa_previous_shift
		game.refuge_shift_timer=qa_previous_shift_timer
		game.hud.close_menus()
		game.hud.dialog_panel.hide()
		game.dungeon._move(qa_origin)
		game.sfx.set_region(game.zone_at(qa_origin))

func _qa_clear_actors()->void:
	for actor in peers.values():
		if is_instance_valid(actor):
			actor.hide()
			actor.queue_free()
	peers.clear()
	peer_names.clear()

func _qa_request(packet:Dictionary)->bool:
	if not qa_expedition or not connected or not qa_pending.is_empty():return false
	qa_pending=str(packet.type)
	qa_deadline=Time.get_ticks_msec()+12000
	_send(packet)
	return true

func qa_can_exchange(offer:String)->bool:
	if not qa_exchange_enabled or not qa_ready or not qa_pending.is_empty() or not game.underroot_provisions_allowed():return false
	if offer=="resin":return not qa_supplies.get("traded_resin",false) and int(qa_supplies.get("silt_pearl",0))>=1
	if offer=="fibre":return not qa_supplies.get("traded_fibre",false) and int(qa_supplies.get("rootglass",0))>=1
	return false

func qa_exchange(offer:String)->bool:
	if not qa_can_exchange(offer):return false
	return _qa_request({"type":"underroot_exchange","offer":offer,"revision":qa_revision,"requestId":"barter_%s_%s" % [qa_revision,Time.get_ticks_msec()]})

func qa_economy_site()->String:
	if not qa_ready or not qa_economy_enabled or not QA_ROUTES.CENTERS.has(qa_region):return ""
	return preload("res://scripts/underroot/deep_catalog.gd").site_at(qa_region,game.player.global_position-QA_ROUTES.CENTERS[qa_region])

func qa_can_craft(id:String)->bool:
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	if not qa_economy_enabled or not qa_pending.is_empty() or qa_economy_site()!="forge" or not "lantern_craft" in qa_economy.get("done",[]) or not catalog.RECIPES.has(id) or int(qa_supplies.get(id,0))!=0:return false
	for mat in catalog.RECIPES[id]:
		if int(qa_supplies.get(mat,0))<int(catalog.RECIPES[id][mat]):return false
	return true

func qa_economy_action(action:String,target:String)->bool:
	if not qa_ready or not qa_economy_enabled:return false
	if action=="visit":
		if qa_economy_site()!=target:return false
	elif qa_economy_site()!="forge":return false
	return _qa_request({"type":"underroot_economy","action":action,"target":target,"revision":qa_revision,"requestId":"economy_%s_%s" % [qa_revision,Time.get_ticks_msec()]})

func qa_companion_action()->Dictionary:
	if not qa_companions_enabled or not qa_ready or qa_region!=QA_DISCOVERY.REGION or not qa_pending.is_empty():return {}
	return QA_DISCOVERY.shared_action(game.player.global_position-QA_ROUTES.CENTERS[qa_region],qa_companion_state)

func qa_companion_interact()->bool:
	var action:=qa_companion_action()
	if action.is_empty():return false
	return _qa_request({"type":"underroot_companion","revision":qa_revision,"requestId":"companion_%s_%s" % [qa_revision,Time.get_ticks_msec()],"operation":action.operation,"target":action.target})

func _qa_clear_vault()->void:
	qa_vault_state.clear()
	qa_vault_vitals.clear()
	if is_instance_valid(qa_vault_actor):qa_vault_actor.free()
	qa_vault_actor=null
	if is_instance_valid(qa_vault_status):qa_vault_status.free()
	qa_vault_status=null

func _qa_apply_vault(data:Dictionary)->bool:
	var v:Variant=data.get("vault_state")
	var health:Variant=data.get("vault_vitals")
	var hazard:Variant=data.get("vault_hazard")
	if not qa_vault_enabled or qa_region!="underroot_vault" or not QA_VAULT.valid_state(v) or not health is Dictionary or health.size()!=4 or not hazard is Dictionary:return false
	if not QA_ENCOUNTERS.number(health.get("hp"),0,100) or int(health.hp)!=health.hp or health.get("max_hp")!=100 or not health.get("downed") is bool or health.downed!=(health.hp==0) or not QA_ENCOUNTERS.number(health.get("recovery_ms"),0,20000):return false
	if not health.downed and health.recovery_ms!=0:return false
	if not qa_vault_state.is_empty() and v.stage<qa_vault_state.stage:return false
	var previous:Dictionary=qa_vault_state
	var was_downed:bool=qa_vault_vitals.get("downed",false)
	if not is_instance_valid(qa_vault_actor):
		qa_vault_actor=QA_VAULT_ACTOR.new()
		add_child(qa_vault_actor)
	if not qa_vault_actor.apply(v,hazard):return false
	if not is_instance_valid(qa_vault_status):
		qa_vault_status=Label3D.new()
		qa_vault_status.name="PrivateVaultVitals"
		qa_vault_status.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		qa_vault_status.font_size=32
		qa_vault_status.outline_size=9
		qa_vault_status.pixel_size=.008
		game.player.add_child(qa_vault_status)
		qa_vault_status.position=Vector3(0,2.3,0)
	qa_vault_status.text="Vault HP %d/100" % int(health.hp) if not health.downed else "Recovering %ds" % int(ceil(float(health.recovery_ms)/1000.0))
	qa_vault_vitals=health.duplicate(true)
	qa_vault_state=v.duplicate(true)
	qa_vault_refresh_at=Time.get_ticks_msec()+500
	if not previous.is_empty() and v.claimed and not previous.get("claimed",false):game.hud.toast("Vault reward recorded — private expedition")
	elif not previous.is_empty() and v.stage>previous.get("stage",0):game.hud.toast("Vault stage cleared")
	elif health.downed!=was_downed:game.hud.toast("Downed — recover before moving" if health.downed else "Recovered")
	return true

func qa_vault_action()->Dictionary:
	if not qa_vault_enabled or not qa_ready or qa_region!="underroot_vault" or not qa_pending.is_empty() or qa_vault_vitals.get("downed",false):return {}
	return QA_VAULT.prompt(qa_vault_state,game.player.global_position-QA_ROUTES.CENTERS[qa_region])

func qa_vault_interact(strike_only:bool=false)->bool:
	if game.input_locked():return false
	var action:=qa_vault_action()
	if action.is_empty() or (strike_only and action.operation!="strike"):return false
	return _qa_request({"type":"underroot_vault","revision":qa_revision,"requestId":"vault_%s_%s" % [qa_revision,Time.get_ticks_msec()],"operation":action.operation,"target":action.target})

func qa_attack_nearest()->bool:
	if qa_vault_enabled and qa_region=="underroot_vault":return qa_vault_interact(true)
	if not qa_ready or not qa_encounters_enabled or not qa_pending.is_empty() or game.input_locked() or not is_instance_valid(qa_encounter_view) or qa_encounter_view.health.get("downed",false):return false
	var target:String=qa_encounter_view.nearest(game.player.global_position)
	if target.is_empty():return false
	qa_seq+=1
	return _qa_request({"type":"underroot_attack","revision":qa_revision,"seq":qa_seq,"target":target})

func qa_travel_at_gate()->bool:
	if not qa_ready or game.input_locked():return false
	var target:=QA_ROUTES.next_at(game.player.global_position)
	if not target in QA_ROUTES.IDS:return false
	return _qa_request({"type":"underroot_travel","target":target,"revision":qa_revision,"requestId":"route_%s_%s" % [qa_revision,Time.get_ticks_msec()]})

func _qa_apply_state(data:Dictionary)->bool:
	if data.get("characterId")!=qa_character or not data.get("position") is Dictionary:return false
	var rev:Variant=data.get("revision")
	if not (rev is int or rev is float) or not is_finite(float(rev)) or int(rev)!=rev or rev<qa_revision:return false
	var pos:Dictionary=data.position
	if not (pos.get("x") is int or pos.get("x") is float) or not (pos.get("z") is int or pos.get("z") is float):return false
	var at:=Vector3(float(pos.x),0,float(pos.z))
	var region:=str(data.get("region",""))
	var inst:=str(data.get("instanceId",""))
	if not at.is_finite() or not region in QA_ROUTES.IDS or QA_ROUTES.at(at)!=region or inst.is_empty():return false
	if not qa_instance.is_empty() and qa_instance!=inst:return false
	var changed:=region!=qa_region
	if changed:
		_qa_clear_vault()
		qa_vault_refresh_at=0
		_qa_clear_actors()
		if is_instance_valid(qa_encounter_view):qa_encounter_view.clear()
	qa_region=region
	qa_instance=inst
	if qa_exchange_enabled:
		var supplies:Variant=data.get("supplies")
		if not supplies is Dictionary:return false
		for key in ["silt_pearl","lantern_resin","rootglass","reed_fibre"]:
			var amount:Variant=supplies.get(key)
			if not (amount is float or amount is int) or not is_finite(float(amount)) or int(amount)!=amount or amount<0 or amount>1000:return false
		for key in ["traded_resin","traded_fibre"]:
			if not supplies.get(key) is bool:return false
		qa_supplies=supplies.duplicate(true)
	if qa_economy_enabled:
		var catalog=preload("res://scripts/underroot/deep_catalog.gd")
		var arsenal=preload("res://scripts/underroot/arsenal.gd")
		var economy:Variant=data.get("economy")
		if not economy is Dictionary:return false
		for key in qa_supplies:
			if key in ["traded_resin","traded_fibre"]:continue
			var v:Variant=qa_supplies[key]
			if not catalog.ITEMS.has(key) or not (v is int or v is float) or not is_finite(float(v)) or int(v)!=v or v<0 or v>1000:return false
		var valid_quests:Array=[]
		for q in catalog.QUESTS:valid_quests.append(q.id)
		for key in ["collected","done","crafted"]:
			var values:Variant=economy.get(key)
			var allowed:Array=catalog.GATHER.keys() if key=="collected" else (valid_quests if key=="done" else catalog.RECIPES.keys())
			if not values is Array or values.size()>allowed.size():return false
			var seen:Dictionary={}
			for id in values:
				if not id in allowed or seen.has(id):return false
				seen[id]=true
		var equipment:Variant=economy.get("equipped")
		if not equipment is Dictionary or equipment.size()>3:return false
		for slot in equipment:
			var id:Variant=equipment[slot]
			if not id is String or not arsenal.GEAR.has(id) or arsenal.GEAR[id].slot!=slot or not arsenal.compatible(id,game.player.class_id) or int(qa_supplies.get(id,0))!=1:return false
		qa_economy=economy.duplicate(true)
	qa_revision=int(rev)
	qa_ready=true
	if changed:
		game.dungeon._move(at)
	else:
		var old:Vector3=game.player.global_position
		game.player.global_position=at
		var delta:=at-old
		if delta.length()>.001:
			game.player.face(delta)
			game.player.animate(.1,true,8.0)
	return game.world.region_stream.live.has(region) and QA_ROUTES.at(game.player.global_position)==region

func _qa_apply_view(data:Dictionary)->bool:
	if not qa_ready or data.get("region")!=qa_region or data.get("instance")!=qa_instance or data.get("revision")!=qa_revision:return false
	var rows:Variant=data.get("players")
	if not rows is Array or rows.size()>29:return false
	var seen:Dictionary={}
	for row in rows:
		if not row is Dictionary or not row.get("id") is String or row.id.is_empty() or seen.has(row.id):return false
		if not (row.get("x") is int or row.get("x") is float) or not (row.get("z") is int or row.get("z") is float):return false
		var at:=Vector3(float(row.x),0,float(row.z))
		if not at.is_finite() or QA_ROUTES.at(at)!=qa_region or at.distance_to(game.player.global_position)>28.1:return false
		seen[row.id]=true
	for row in rows:_presence(row)
	for id in peers.keys():
		if not seen.has(id):
			peers[id].hide()
			peers[id].queue_free()
			peers.erase(id)
			peer_names.erase(id)
	return true

func _qa_receive(data:Dictionary)->void:
	match str(data.get("type","")):
		"welcome":
			if qa_pending!="join" or not _feature(data, "underroot_qa_exclusive_v1"):qa_end("exclusive capability missing");return
			peer_id=str(data.get("id",""))
			qa_encounters_enabled=_feature(data, "underroot_qa_encounters_v1")
			qa_vault_enabled=_feature(data, "underroot_qa_vault_v1")
			qa_companions_enabled=_feature(data, "underroot_qa_companions_v1")
			qa_exchange_enabled=_feature(data, "underroot_qa_exchange_v1")
			qa_economy_enabled=qa_exchange_enabled and _feature(data, "underroot_qa_economy_v1")
			connected=true
			connecting=false
			qa_pending="account"
		"account_ready":
			if qa_pending!="account":return
			var own:=false
			for row in data.get("characters",[]):
				if row is Dictionary and row.get("character_id")==qa_character:own=true
			if not own:qa_end("character unavailable");return
			qa_pending=""
			_qa_request({"type":"character_select","character_id":qa_character})
		"character_selected":
			if qa_pending!="character_select" or data.get("character",{}).get("character_id")!=qa_character:qa_end("selection mismatch");return
			qa_pending=""
			_qa_request({"type":"underroot_snapshot","protocol":"underroot_travel_v1"})
		"underroot_presence":
			qa_view=data
			_qa_apply_view(data)
		"underroot_encounters","underroot_encounter_vitals":
			if not qa_ready or not qa_encounters_enabled:return
			if not is_instance_valid(qa_encounter_view):
				qa_encounter_view=QA_ENCOUNTERS.new()
				add_child(qa_encounter_view)
			if data.type=="underroot_encounters":qa_encounter_view.apply(data,qa_region,qa_instance)
			else:
				var was_downed:bool=qa_encounter_view.health.get("downed",false)
				if qa_encounter_view.apply_health(data,qa_region,qa_instance) and data.downed!=was_downed:
					game.hud.toast("Downed — recover before moving" if data.downed else "Recovered")
		"underroot_result":
			if data.get("action")!=qa_pending:return
			qa_pending=""
			qa_last_result=data
			if data.get("ok")!=true:
				if data.get("code")=="vault_downed" and data.get("characterId")==qa_character and data.get("instanceId")==qa_instance and data.get("region")==qa_region and data.get("revision")==qa_revision:
					if not _qa_apply_vault(data):qa_end("invalid vault vitals");return
					return
				if data.get("action")=="underroot_vault":
					qa_vault_refresh_at=Time.get_ticks_msec()+500
					if data.get("code")=="await_party":game.hud.toast("Hold the final blow — give your ally a chance.")
					elif not data.get("code") in ["attack_cooldown","cooldown"]:game.hud.toast("Vault: "+str(data.get("code","denied")).replace("_"," "))
				if not qa_ready or data.get("code") in ["unauthorized","storage_unavailable","stale_revision"]:qa_end(str(data.get("code","denied")))
				return
			if data.get("action")=="underroot_attack":
				if data.get("defeated")==true:game.hud.toast("Encounter defeated — training only")
				game.sfx.play("ui")
				return
			if data.get("action")=="underroot_companion":
				var state:Variant=data.get("companion_state")
				if not qa_companions_enabled or not QA_DISCOVERY.valid_shared_state(state):qa_end("invalid companion state");return
				var previous:int=qa_companion_state.get("owned",[]).size()
				var prior_notes:Array=qa_companion_state.get("observations",[])
				var initial:bool=qa_companion_state.is_empty()
				qa_companion_state=state.duplicate(true)
				if not initial and state.owned.size()>previous:game.hud.toast("Chorling befriended — private survey")
				elif not initial and state.observations.size()>prior_notes.size():
					for note in state.observations:
						if not note in prior_notes:
							var record:Dictionary=QA_DISCOVERY.Field.RECORDS[note]
							game.hud.show_dialog(record.name,record.note+" | Survey note recorded.")
							break
			if not _qa_apply_state(data):qa_end("invalid state");return
			if data.has("vault_state") and qa_region=="underroot_vault":
				if not _qa_apply_vault(data):qa_end("invalid vault state");return
			if data.get("action")=="underroot_exchange" and not data.get("replayed",false):game.sfx.play("refuge_exchange")
			if data.get("action")=="underroot_economy":
				if qa_economy_site()=="forge" and "lantern_craft" in qa_economy.get("done",[]) and not game.hud.windows.visible:
					game.hud.windows.open("underroot_workbench")
				else:game.hud.toast("Expedition record updated")
			_qa_apply_view(qa_view)
			qa_send_at=Time.get_ticks_msec()+100
		"error":
			qa_end(str(data.get("code","server error")))

func _qa_process(delta:float)->void:
	if not qa_guard():qa_end("guard lost");return
	socket.poll()
	var state:=socket.get_ready_state()
	if state==WebSocketPeer.STATE_CLOSED:qa_end("connection closed");return
	if not qa_pending.is_empty() and Time.get_ticks_msec()>qa_deadline:qa_end("request timeout");return
	if state!=WebSocketPeer.STATE_OPEN:return
	if not joined:
		joined=true
		_send({"type":"join","name":"SurveyFrog","class_id":str(game.player.class_id),"oidc_token":qa_token,"movement_protocol":"input_v1","underroot_qa":"underroot_travel_v1","underroot_qa_exclusive":true})
		qa_token=""
	var budget:=128
	while qa_expedition and socket.get_available_packet_count()>0 and budget>0:
		budget-=1
		var data:Variant=JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if data is Dictionary:_qa_receive(data)
	if not qa_expedition or not qa_ready or not qa_pending.is_empty() or Time.get_ticks_msec()<qa_send_at:return
	if is_instance_valid(qa_encounter_view) and qa_encounter_view.health.get("downed",false):return
	if qa_companions_enabled and qa_companion_state.is_empty():
		_qa_request({"type":"underroot_companion","revision":qa_revision,"requestId":"companion_state","operation":"state","target":""})
		return
	var direction:Vector2=game.player.forced_input
	if direction==Vector2.ZERO and not game.input_locked():
		direction=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
		if direction==Vector2.ZERO:direction=preload("res://scripts/gamepad.gd").move()
		if direction==Vector2.ZERO:direction=game.player.touch_input
	if game.input_locked() or (qa_vault_enabled and qa_vault_vitals.get("downed",false)):direction=Vector2.ZERO
	if qa_vault_enabled and qa_region=="underroot_vault" and direction==Vector2.ZERO and Time.get_ticks_msec()>=qa_vault_refresh_at:
		_qa_request({"type":"underroot_vault","revision":qa_revision,"requestId":"vault_state","operation":"state","target":""})
		return
	if direction==Vector2.ZERO:return
	direction=direction.limit_length(1.0)
	qa_seq+=1
	_qa_request({"type":"underroot_input","revision":qa_revision,"seq":qa_seq,"dx":direction.x,"dz":direction.y})
