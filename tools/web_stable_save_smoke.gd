extends SceneTree
const Store=preload("res://scripts/save_store.gd")
func _initialize()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if dir.is_empty() or not DirAccess.dir_exists_absolute(dir):
		quit(1)
		return
	var p:=dir.path_join("web-stable-checkpoint.json")
	var first:Dictionary={"class":"bellstaff","level":1,"xp":0,"flags":{"coins":40},"pos":[1.0,2.0],"saved_at":1}
	var second:=first.duplicate(true)
	second.pos=[4.0,5.0]
	second.saved_at=2
	if not Store._write_web_checkpoint(p,JSON.stringify(first)) or not Store._write_web_checkpoint(p,JSON.stringify(second)):
		push_error("stable write failure")
		quit(1)
		return
	if Store.read(p).pos!=second.pos or Store.read(p+".bak").pos!=first.pos:
		push_error("primary or backup mismatch")
		quit(1)
		return
	var f:=FileAccess.open(p,FileAccess.WRITE)
	f.store_string("{corrupt")
	f.close()
	if Store.read(p).pos!=first.pos or not Store._write_web_checkpoint(p,JSON.stringify(second)) or Store.read(p+".bak").pos!=first.pos:
		push_error("corrupted primary poisoned recovery")
		quit(1)
		return
	print("WEB_STABLE_SAVE_PASS: repeated direct writes, backup, corrupt primary recovery")
	quit(0)
