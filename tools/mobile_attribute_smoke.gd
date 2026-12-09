extends SceneTree
const Main=preload("res://main.tscn")
const Skills=preload("res://scripts/skills.gd")
const Lite=preload("res://scripts/lite.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=1
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=qa.path_join("mobile_attributes.json")
	game.new_game("bellstaff")
	game.started=true
	var panel=game.hud.skill_panel
	panel.show_tab(2)
	panel.visible=true
	var hotbar:Node=game.hud.slots[0].panel
	var label:Label=panel.attribute_labels.vigor
	var button:Button=panel.attribute_buttons.vigor[1]
	var original:=Skills.attr(game.player.build(),"vigor")
	var free:=Skills.attr_points(game.player.build(),game.player.level)
	for i in range(free):
		button.pressed.emit()
	if Skills.attr(game.player.build(),"vigor")!=original+free or panel.attribute_labels.vigor!=label or game.hud.slots[0].panel!=hotbar or not button.disabled:
		push_error("Attribute allocation or UI identity failed")
		quit(1)
		return
	panel.attribute_buttons.vigor[0].pressed.emit()
	if Skills.attr(game.player.build(),"vigor")!=original+free-1 or button.disabled or label.text!=str(original+free-1):
		push_error("Refund UI failed")
		quit(1)
		return
	if not game.load_game() or Skills.attr(game.player.build(),"vigor")!=original+free-1:
		push_error("Saved attribute restoration failed")
		quit(1)
		return
	print("MOBILE_ATTRIBUTE_PASS allocation, refund, unchanged panel/hotbar, save reload")
	world.queue_free()
	await process_frame
	quit(0)
