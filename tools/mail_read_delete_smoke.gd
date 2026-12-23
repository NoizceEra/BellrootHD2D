extends SceneTree
## In-panel mail Read/Delete (mail_read_delete_v1): Read/Delete buttons
## in the Mail tab emit the EXISTING server ops (mail_read marks read
## and returns mail_letter; mail_delete returns mail_deleted) — no new
## protocol/schema/save state. Delete is destructive and server-backed,
## so it needs an explicit confirm press; Keep cancels. The opened
## letter body renders in-panel, the cached row flips to read, and
## malformed rows/packets (no id, wrong-typed fields) never abort.
## Compose/Reply (mail_compose_v1): the persistent compose row and
## Reply buttons emit the EXISTING mail_send packet the /mail send
## slash command sends; the draft survives until the mail_sent ack.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MAIL_READ_DELETE_FAIL: " + message)
func _texts(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label or child is Button:
			out.append(child.text)
		_texts(child, out)
	return out
func _button(node: Node, text: String) -> Button:
	for child in node.get_children():
		if child is Button and child.text == text:
			return child
		var found := _button(child, text)
		if found != null:
			return found
	return null
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Packet builders: existing ops only, id required.
	var fern := {"id": "a", "from": "Fern", "preview": "the roots", "read": false}
	_check(SocialUI.mail_op_packet("mail_read", fern) == {"type": "mail_read", "id": "a"}, "read packet shape")
	_check(SocialUI.mail_op_packet("mail_delete", fern) == {"type": "mail_delete", "id": "a"}, "delete packet shape")
	_check(SocialUI.mail_op_packet("mail_read", {"from": "NoId"}).is_empty(), "no id, no packet")
	_check(SocialUI.mail_op_packet("mail_send", fern).is_empty(), "unknown op refused")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.mail_enabled = true
	ui.show_section("mail", false)
	ui.apply_mail({"unread": 1, "letters": [fern, {"id": "b", "from": "Bob", "preview": "fen vault", "read": true}, {"from": "Ghost", "preview": "no id row", "read": false}]})
	var texts := _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("Fern")), "letters listed")
	_check(_button(ui.body, "Read") != null and _button(ui.body, "Delete") != null, "Read/Delete buttons present")
	# Read emits the existing op, nothing else.
	_button(ui.body, "Read").pressed.emit()
	_check(sent == [{"type": "mail_read", "id": "a"}], "Read emits mail_read for first letter")
	# Server mail_letter lands: body in panel, row marked read.
	ui.apply_mail_letter({"id": "a", "from": "Fern", "text": "the roots remember everything", "unread": 0})
	texts = _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("the roots remember everything")), "full body shown in panel")
	_check(texts.any(func(t): return t.contains("From Fern")), "sender shown with body")
	_check(not texts.any(func(t): return t.contains("(unread)") and t.contains("Fern")), "opened row no longer unread")
	# Close is session-only.
	_button(ui.body, "Close letter").pressed.emit()
	texts = _texts(ui.body, [])
	_check(not texts.any(func(t): return t.contains("the roots remember everything")), "close hides body")
	_check(sent.size() == 1, "close sends nothing")
	# Delete needs confirm; first press sends nothing.
	_button(ui.body, "Delete").pressed.emit()
	texts = _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("cannot be undone")), "confirm prompt shown")
	_check(sent.size() == 1, "first Delete press sends nothing")
	# Keep cancels.
	_button(ui.body, "Keep letter").pressed.emit()
	_check(sent.size() == 1 and _button(ui.body, "Confirm delete") == null, "Keep cancels delete")
	# Confirm emits the existing delete op.
	_button(ui.body, "Delete").pressed.emit()
	_button(ui.body, "Confirm delete").pressed.emit()
	_check(sent.size() == 2 and sent[1] == {"type": "mail_delete", "id": "a"}, "Confirm emits mail_delete")
	# Delete ack drops row and any open body for it.
	ui.apply_mail_letter({"id": "a", "from": "Fern", "text": "the roots remember everything"})
	ui.apply_mail_deleted("a")
	texts = _texts(ui.body, [])
	_check(not texts.any(func(t): return t.contains("Fern")), "deleted letter and body leave panel")
	# Malformed packet/rows do not abort rendering.
	ui.apply_mail_letter({"id": 42, "from": ["x"], "text": {"bad": true}})
	ui.apply_mail({"letters": "nope"})
	texts = _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("mailbox is empty")), "malformed mailbox renders empty state")
	# Stale open letter cleared when mailbox no longer lists it.
	ui.apply_mail({"letters": [{"id": "b", "from": "Bob", "preview": "fen", "read": true}]})
	ui.apply_mail_letter({"id": "b", "from": "Bob", "text": "fen vault tonight"})
	ui.apply_mail({"letters": []})
	texts = _texts(ui.body, [])
	_check(not texts.any(func(t): return t.contains("fen vault tonight")), "stale open letter cleared on refresh")
	# Compose packet builder: existing mail_send op, guarded inputs.
	_check(SocialUI.mail_send_packet(" Fern ", " tea at dusk ") == {"type": "mail_send", "handle": "Fern", "text": "tea at dusk"}, "compose packet shape")
	_check(SocialUI.mail_send_packet("", "hi").is_empty(), "no recipient, no packet")
	_check(SocialUI.mail_send_packet("Fern Smith", "hi").is_empty(), "spaced handle refused")
	_check(SocialUI.mail_send_packet("Fern", "  ").is_empty(), "blank letter refused")
	# Compose row shows even with an empty mailbox (write-first flow).
	ui.apply_mail({"letters": []})
	texts = _texts(ui.body, [])
	_check(ui.mail_compose_row.visible, "compose row visible in Mail tab")
	_check(texts.any(func(t): return t.contains("Write one above")), "empty mailbox points at compose row")
	# Blank send sends nothing and explains itself.
	var sent_before: int = sent.size()
	ui.mail_to.text = ""
	ui.mail_text.text = ""
	ui.mail_send_button.pressed.emit()
	_check(sent.size() == sent_before, "blank compose sends nothing")
	_check(ui.status.text.contains("who it is to"), "blank compose shows hint")
	# Send emits mail_send; draft kept until the ack.
	ui.mail_to.text = "Fern"
	ui.mail_text.text = "tea at dusk?"
	ui.mail_send_button.pressed.emit()
	_check(sent.size() == sent_before + 1 and sent[sent.size() - 1] == {"type": "mail_send", "handle": "Fern", "text": "tea at dusk?"}, "Send letter emits mail_send")
	_check(ui.mail_text.text == "tea at dusk?", "draft kept until mail_sent ack")
	ui.apply_mail_sent("Fern")
	_check(ui.mail_text.text.is_empty(), "mail_sent ack clears draft")
	_check(ui.status.text.contains("Letter sent to Fern"), "sent notice shown")
	# Reply prefills the recipient and sends nothing by itself.
	ui.apply_mail({"letters": [fern]})
	sent_before = sent.size()
	_check(_button(ui.body, "Reply") != null, "Reply button present")
	_button(ui.body, "Reply").pressed.emit()
	_check(ui.mail_to.text == "Fern", "Reply prefills recipient")
	_check(sent.size() == sent_before, "Reply alone sends nothing")
	print("MAIL_READ_DELETE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
