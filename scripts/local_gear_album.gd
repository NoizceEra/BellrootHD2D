extends RefCounted
## A local checkpoint-backed album; never reads the shared account inventory.
const Items:=preload("res://scripts/items.gd")
static func is_gear(id:Variant)->bool:
	return id is String and Items.ITEMS.has(id) and Items.ITEMS[id].kind=="gear"
static func valid(data:Variant)->bool:
	if not data is Array or data.size()>Items.ITEMS.size():return false
	var seen:Dictionary={}
	for id in data:
		if not is_gear(id) or seen.has(id):return false
		seen[id]=true
	return true
static func owned(flags:Dictionary)->Array[String]:
	var found:Dictionary={}
	for key in ["bag","bank"]:
		var inventory:Variant=flags.get(key,{})
		if not inventory is Dictionary:continue
		for id in inventory:
			if is_gear(id) and (inventory[id] is int or inventory[id] is float) and inventory[id]>0:found[id]=true
	var equipment:Variant=flags.get("gear",{})
	if equipment is Dictionary:
		for id in equipment.values():
			if is_gear(id):found[id]=true
	var result:Array[String]=[]
	for id in found:result.append(id)
	result.sort()
	return result
static func history(flags:Dictionary)->Array[String]:
	var result:Array[String]=[]
	var previous:Variant=flags.get("gear_seen",[])
	if valid(previous):
		for id in previous:result.append(id)
	for id in owned(flags):
		if not id in result:result.append(id)
	result.sort()
	return result
static func total()->int:
	var n:=0
	for id in Items.ITEMS:
		if is_gear(id):n+=1
	return n
