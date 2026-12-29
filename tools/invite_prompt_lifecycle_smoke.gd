extends SceneTree
## Real Control lifecycle: both keyboard commands and timeout clear the prompt.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("INVITE_PROMPT_FAIL: " + label)
func _offer(world: Node, invite_id: String, deadline: float) -> void:
	world._receive({"type":"party_invite","invite_id":invite_id,"name":"Fixture Peer","expires_at":deadline})
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	var now := Time.get_unix_time_from_system() * 1000.0
	_offer(world,"accept-keyboard",now+30000.0)
	_check(world.chat_ui.invite_popup.visible,"live prompt visible")
	world._submit_chat("nearby","/accept")
	_check(world.pending_party_invite.is_empty() and world.pending_party_invite_expires_at==0.0,"accept clears pending identity")
	_check(not world.chat_ui.invite_popup.visible,"keyboard accept hides real prompt")
	_offer(world,"decline-keyboard",now+30000.0)
	world._submit_chat("nearby","/decline")
	_check(world.pending_party_invite.is_empty(),"decline clears pending identity")
	_check(not world.chat_ui.invite_popup.visible,"keyboard decline hides real prompt")
	_offer(world,"expires",now-500.0)
	await process_frame
	await process_frame
	_check(world.pending_party_invite.is_empty() and world.pending_party_invite_expires_at==0.0,"expired identity clears without player input")
	_check(not world.chat_ui.invite_popup.visible,"expired prompt disappears without player input")
	_check(world.chat_ui.lines.any(func(l):return l.contains("invitation has expired")),"expiry notice visible")
	var notices: int=world.chat_ui.lines.size()
	for _i in range(3): await process_frame
	_check(world.chat_ui.lines.size()==notices,"one expiry notice only")
	_offer(world,"fresh-after-expiry",Time.get_unix_time_from_system()*1000.0+30000.0)
	_check(world.chat_ui.invite_popup.visible and world.pending_party_invite=="fresh-after-expiry","fresh offer is not suppressed")
	# Actual signal path attached to the same popup (no packet transport).
	var popup := world.chat_ui.invite_popup as PanelContainer
	var row := popup.get_child(0).get_child(1) as HBoxContainer
	var decline := row.get_child(1) as Button
	decline.pressed.emit()
	_check(not popup.visible and world.pending_party_invite.is_empty(),"actual Decline control consumes and closes")
	world.queue_free()
	await process_frame
	print("INVITE_PROMPT_LIFECYCLE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
