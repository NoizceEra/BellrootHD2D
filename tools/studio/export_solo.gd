extends SceneTree
const Skills:=preload("res://scripts/skills.gd")
const Paths:=preload("res://scripts/paths.gd")
const Traits:=preload("res://scripts/calling_traits.gd")
const Mastery:=preload("res://scripts/branch_mastery.gd")
func _initialize()->void:
	var classes:={}
	for cls in ["bellstaff","bow","blades","hammer","windhook"]:
		var abilities:Array=[]
		for i in range(Paths.END_INDEX):
			var id:=str(i)
			var entry:=Skills.base(cls,id).duplicate(true)
			if entry.is_empty():
				push_error("Missing ability "+cls+"/"+id)
				quit(1)
				return
			abilities.append({"id":id,"unlock_level":Skills.unlock_level(id),"definition":entry})
		classes[cls]={"abilities":abilities,"paths":Paths.LIST[cls],"traits":Traits.all_for(cls)}
	var out:={"schema":1,"classes":classes,"talents":Skills.TALENTS,"branch_mastery":Mastery.DATA,"modifiers":Skills.MODS}
	var file:=FileAccess.open("res://build/studio-solo-inspector.json",FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify(out,"\t"))
	file.close()
	print("STUDIO_SOLO_EXPORT_PASS ",classes.size()*Paths.END_INDEX," abilities")
	quit(0)
