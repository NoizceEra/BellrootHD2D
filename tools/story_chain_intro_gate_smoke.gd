extends SceneTree
## Narrow story gate regression: an explicitly unfinished intro is not evidence
## of arrival. Read-only genuine earned checkpoint is independently hash pinned.
const Chain = preload("res://scripts/story_chain.gd")
const Store = preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:failures+=1
func _initialize()->void:
	var empty:Dictionary={}
	check(not Chain.past_cloudgrove(empty),"absent intro not a Cloudgrove visit")
	check(not Chain.past_cloudgrove({"cloudgrove_intro_seen":false}),"explicit false intro not a Cloudgrove visit")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":true}),"completed intro preserves legacy Cloudgrove progress")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":false,"discovered_regions":["Cloudgrove"]}),"actual Cloudgrove visit with unfinished intro preserved")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":false,"quests":{"cg_watch":{"done":false}}}),"actual legacy Cloudgrove quest preserved")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":false,"sky_rep":1}),"actual Cloudgrove reputation preserved")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":false,"chests":["cloudgrove_old_post"]}),"actual Cloudgrove chest preserved")
	check(Chain.past_cloudgrove({"cloudgrove_intro_seen":false,"discovered_regions":["Lebellia"]}),"later city visit never locked out")
	var path:=OS.get_environment("BELLROOT_QA_EARNED_SAVE")
	var sha:=OS.get_environment("BELLROOT_QA_INPUT_SHA256")
	if path.is_empty() or sha.is_empty() or FileAccess.get_sha256(path)!=sha:
		print("STORY_GATE_SETUP: require hash-pinned genuine earned Other Bells input");quit(2);return
	var data=Store.read(path)
	check(data is Dictionary and data.flags.done and not data.flags.chorus and data.flags.get("cloudgrove_intro_seen")==false and not Chain.past_cloudgrove(data.flags),"genuine prior Other Bells checkpoint not skipped past Willowmere")
	check(Chain.willow_step(data.flags)=="pebble" and not Chain.cloudgrove_open(data.flags),"actual intended next turtle gate preserved")
	check(FileAccess.get_sha256(path)==sha,"genuine input untouched")
	print("STORY_GATE_RESULT ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)