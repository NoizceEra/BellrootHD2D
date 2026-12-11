extends SceneTree
const Narrative:=preload("res://scripts/narrative_copy.gd")
const Items:=preload("res://scripts/items.gd")
func _initialize()->void:
	var content:Variant=JSON.parse_string(FileAccess.get_file_as_string(Narrative.SOURCE))
	var ok:=Narrative.valid(content)
	if not ok:
		push_error("W24_NARRATIVE_FAIL source")
		quit(1)
		return
	var original:Dictionary=Items.QUESTS.m24_watch
	var data:Dictionary=Narrative.quest("m24_watch",original)
	ok=ok and data.name==content.quests.m24_watch.name and data.ask==content.quests.m24_watch.ask
	ok=ok and data.reward==original.reward and data.count==original.count and data.giver==original.giver
	ok=ok and Narrative.greeting("lantern-keeper","fallback")==content.npcs["lantern-keeper"]
	ok=ok and Narrative.greeting("not-authored","fallback")=="fallback"
	var invalid:Dictionary=content.duplicate(true)
	invalid.quests.m24_watch.reward=900
	ok=ok and not Narrative.valid(invalid)
	invalid=content.duplicate(true)
	invalid.npcs.osier="bad\nline"
	ok=ok and not Narrative.valid(invalid)
	print("W24_NARRATIVE_NATIVE_PASS" if ok else "W24_NARRATIVE_NATIVE_FAIL")
	quit(0 if ok else 1)
