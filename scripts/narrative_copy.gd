extends RefCounted
## Fixed story-copy overrides from the local Creator Workshop. Mechanics and IDs
## remain in Items; missing or invalid optional content falls back to original text.
const SOURCE:="res://content/narrative/renaissance.json"
const NPCS:=["lantern-keeper","osier","market-runner"]
const QUESTS:=["m24_watch","m24_lantern"]
static var cached:Dictionary={}
static var loaded:=false
static func _line(value:Variant,maximum:int)->bool:
	if not value is String or value.strip_edges().is_empty() or value.length()>maximum:return false
	for i in value.length():
		var c:int=value.unicode_at(i)
		if c<32 or (c>=127 and c<=159) or c in [8232,8233] or (c>=8234 and c<=8238) or (c>=8294 and c<=8297):return false
	return true
static func valid(data:Variant)->bool:
	if not data is Dictionary or data.size()!=3 or data.get("schema")!=1:return false
	var npcs:Variant=data.get("npcs")
	var quests:Variant=data.get("quests")
	if not npcs is Dictionary or not quests is Dictionary or npcs.size()!=NPCS.size() or quests.size()!=QUESTS.size():return false
	for id in NPCS:
		if not _line(npcs.get(id),300):return false
	for id in QUESTS:
		var q:Variant=quests.get(id)
		if not q is Dictionary or q.size()!=2 or not _line(q.get("name"),80) or not _line(q.get("ask"),400):return false
	return true
static func _content()->Dictionary:
	if not loaded:
		loaded=true
		if FileAccess.file_exists(SOURCE):
			var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
			if valid(data):cached=data
	return cached
static func greeting(id:String,original:String)->String:
	return _content().get("npcs",{}).get(id,original)
static func quest(id:String,original:Dictionary)->Dictionary:
	var copy:Dictionary=_content().get("quests",{}).get(id,{})
	if copy.is_empty():return original
	var result:=original.duplicate(true)
	result.name=copy.name
	result.ask=copy.ask
	return result
