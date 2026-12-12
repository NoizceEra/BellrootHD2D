extends SceneTree
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const A=preload("res://scripts/underroot/arsenal.gd")
func _initialize()->void:
	var sites:Dictionary={}
	for region in C.SITES:
		sites[region]={}
		for id in C.SITES[region]:
			var at:Vector3=R.CENTERS[region]+C.SITES[region][id].at
			sites[region][id]=[at.x,at.z]
	var gear:Dictionary={}
	for id in A.GEAR:
		gear[id]={"slot":A.GEAR[id].slot,"kit":A.GEAR[id].get("kit","")}
	var result:Dictionary={"schema":1,"radius":1.8,"sites":sites,"gather":C.GATHER,"recipes":C.RECIPES,"quests":C.QUESTS,"gear":gear,"items":C.ITEMS}
	var target:="res://multiplayer/server/content/underroot_economy_candidate.json"
	var serialized:=JSON.stringify(result,"  ",true)+"\n"
	if "--write" in OS.get_cmdline_user_args():
		var out:=FileAccess.open(target,FileAccess.WRITE)
		if out==null:quit(2);return
		out.store_string(serialized)
		out.close()
	else:
		if FileAccess.get_file_as_string(target)!=serialized:push_error("Economy contract drift");quit(1);return
	print("ECONOMY_CONTRACT_OK recipes=%d materials=%d gear=%d sites=%d" % [C.RECIPES.size(),C.ITEMS.values().filter(func(v):return v.kind=="material").size(),A.GEAR.size(),C.SITES.size()])
	quit(0)
