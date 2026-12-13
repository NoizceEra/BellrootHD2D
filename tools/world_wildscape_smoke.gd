extends SceneTree
const S=preload("res://scripts/sfx.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var unique:Dictionary={}
	for zone in S.WORLD_BEDS:
		var key:String=S.settlement_bed_for(zone)
		check(key==S.WORLD_BEDS[zone],"explicit profile "+zone)
		check(S.SETTLEMENT_BEDS.has(key),"profile path")
		if unique.has(key):continue
		unique[key]=true
		var stream:=load(S.SETTLEMENT_BEDS[key]) as AudioStreamOggVorbis
		check(stream!=null,"import "+key)
		if stream!=null:
			check(absf(stream.get_length()-(32.0 if S.SETTLEMENT_BEDS[key].ends_with("_wildscape.ogg") else 40.0 if S.SETTLEMENT_BEDS[key].ends_with("_rootscape.ogg") else 48.0))<.2,"duration")
	for zone in ["Chimecross","Cloudgrove","Willowmere","Lebellia","Rootside Refuge"]:
		check(S.settlement_bed_for(zone)!="","settlement retained")
	check(S.settlement_bed_for("invalid region")=="","unknown safe fallback")
	print("WORLD_WILDSCAPES ",passed," passed; ",failed," failures; ",unique.size()," profiles in mapped zones")
	quit(0 if failed==0 else 1)
