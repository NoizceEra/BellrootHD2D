extends SceneTree
## Two native Godot chat clients and shared noticeboard, no persistent save touched.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var script: GDScript = load("res://scripts/online.gd")
	if script == null:
		push_error("CHAT_SMOKE_FAIL: online.gd did not compile")
		quit(1)
		return
	var a: Variant = script.new()
	var b: Variant = script.new()
	a.room = "social-smoke"
	b.room = "social-smoke"
	root.add_child(a)
	root.add_child(b)
	a.toggle()
	b.toggle()
	var until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < until:
		if a.connected and b.connected and a.players.size() == 2 and b.players.size() == 2:
			break
		await process_frame
	if not a.connected or not b.connected:
		push_error("CHAT_SMOKE_FAIL: peers could not join")
		quit(1)
		return
	if not is_instance_valid(a.chat_feed) or not is_instance_valid(a.chat_input):
		push_error("CHAT_SMOKE_FAIL: online chat UI was not created")
		quit(1)
		return
	a._chat_submit("Good morning, Bellkeepers!")
	until = Time.get_ticks_msec() + 3500
	while Time.get_ticks_msec() < until:
		if b.chat_messages.any(func(m): return m.text == "Good morning, Bellkeepers!"):
			break
		await process_frame
	if not b.chat_messages.any(func(m): return m.text == "Good morning, Bellkeepers!"):
		push_error("CHAT_SMOKE_FAIL: room message not received by peer")
		quit(1)
		return
	print("CHAT_SMOKE_PASS: shared room chat delivered to both clients")
	b._chat_switch_channel()
	b._chat_submit("The sky is calling.")
	until = Time.get_ticks_msec() + 3500
	while Time.get_ticks_msec() < until:
		if a.chat_messages.any(func(m): return m.channel == "world" and m.text == "The sky is calling."):
			break
		await process_frame
	if not a.chat_messages.any(func(m): return m.channel == "world" and m.text == "The sky is calling."):
		push_error("CHAT_SMOKE_FAIL: world message did not arrive")
		quit(1)
		return
	print("CHAT_SMOKE_PASS: world chat and channel switch work")
	a.toggle_chat()
	if not a.chat_typing():
		push_error("CHAT_SMOKE_FAIL: F9 chat input focus failed")
		quit(1)
		return
	a.close_chat()
	if a.chat_typing():
		push_error("CHAT_SMOKE_FAIL: chat did not release keyboard")
		quit(1)
		return
	print("CHAT_SMOKE_PASS: writing focus safely opens and closes")
	a.interact_noticeboard()
	until = Time.get_ticks_msec() + 3500
	while Time.get_ticks_msec() < until and int(b.noticeboard.get("progress", 0)) < 1:
		await process_frame
	if int(b.noticeboard.get("progress", 0)) != 1:
		push_error("CHAT_SMOKE_FAIL: noticeboard not synchronized")
		quit(1)
		return
	print("CHAT_SMOKE_PASS: shared training-cell noticeboard progress synchronized")
	a.disconnect_online(false)
	b.disconnect_online(false)
	quit(0)
