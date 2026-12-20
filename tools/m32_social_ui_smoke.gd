extends SceneTree
const World = preload("res://scripts/world_presence.gd")
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("M32_UI_FAIL: "+message)
		quit(1)
	return ok
func _labels(ui: Variant) -> Array:
	var texts := []
	for child in ui.body.get_children():
		if child is Label:
			texts.append(child.text)
	return texts
func _find_button(ui: Variant, label: String) -> Button:
	for child in ui.body.get_children():
		if child is Button and child.text==label:
			return child
		if child is HBoxContainer:
			for b in child.get_children():
				if b is Button and b.text==label:
					return b
	return null
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_social()
	await process_frame
	var ui: Variant = world.social_ui
	ui.show_panel()
	var sent := [{}]
	ui.requested.connect(func(packet: Dictionary): sent[0]=packet)
	world._receive({"type":"social_state","show_presence":true,"friends":[{"handle":"Fern","status":"incoming","online":false}],"guild":{"name":"Root Guild","role":"owner","renown":9,"members":[{"handle":"Moss","role":"owner"}]},"blocks":[],"invites":[]})
	# The panel is tabbed (friends/guild/homes): each section renders only
	# its own rows, so walk the tabs instead of expecting one combined list.
	if not _check(ui.panel.visible and ui.section=="friends" and "Fern / wants to be friends" in _labels(ui),"friend rows"):
		return
	var accept: Button = _find_button(ui,"Accept")
	if not _check(accept!=null,"friend consent control"):
		return
	accept.pressed.emit()
	if not _check(sent[0].get("action")=="friend_accept" and sent[0].get("handle")=="Fern","friend request signal"):
		return
	ui.show_section("guild",false)
	if not _check(ui.section=="guild" and "Root Guild / owner / Renown 9" in _labels(ui) and "Moss / owner" in _labels(ui),"guild rows"):
		return
	ui.show_section("homes",false)
	world._receive({"type":"social_state","housing":{"available":true,"owned":true,"privacy":"private","revision":3,"layout":{"lantern":1},"items":[{"id":"lantern","progress":3,"goal":3,"earned":true}]}})
	var place:Button=_find_button(ui,"Place A")
	if not _check(place!=null,"Housing controls render"):return
	place.pressed.emit()
	if not _check(sent[0].get("action")=="home_decor" and sent[0].get("revision")==3 and sent[0].get("slot")==0,"Housing control emits expected revision"):return
	world._receive({"type":"social_home_view","handle":"Fern","layout":{"lantern":0},"read_only":true})
	if not _check(ui.viewed_home.get("handle")=="Fern","Read-only home showcase"):return
	world._receive({"type":"social_state","housing":{"available":false}})
	if not _check(ui.viewed_home.is_empty(),"Snapshot refresh clears visitor view"):return
	world._receive({"type":"social_meet_invite","invite_id":"qa","handle":"Fern"})
	if not _check(ui.pending_meet=="qa","rendezvous invite"):
		return
	world.queue_free()
	await process_frame
	print("M32_SOCIAL_UI_SMOKE_PASS")
	quit(0)
