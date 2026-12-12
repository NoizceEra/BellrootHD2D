extends RefCounted
## Original lightweight motion language layered over the existing pixel sheets.
## No gameplay clocks, movement, collision, damage or targeting are modified.
const PALETTES={
	"bellstaff":Color("#ffe3a0"),"bow":Color("#a3dfa0"),"blades":Color("#c8b8ff"),
	"hammer":Color("#e9b584"),"windhook":Color("#a4e6ef")}
const KINDS=["bolt","strike","charge","nova","blast","chain","heal","party_heal","shield","party_shield","resonance","pull","leap","dash"]
const ULTIMATES={"bellstaff":"dawn_crown","bow":"horizon_wings","blades":"storm_petals","hammer":"great_toll","windhook":"gale_star"}
const MOTIFS={
	"bolt":"chevrons","strike":"crescent","charge":"chevrons","nova":"sun","blast":"runes",
	"chain":"links","heal":"petals","party_heal":"petals","shield":"ward","party_shield":"ward",
	"resonance":"runes","pull":"inward","leap":"sun","dash":"chevrons"}
static func profile(cls:String,a:Dictionary)->Dictionary:
	var kind:String=a.get("kind","strike")
	var owner:String=a.get("visual_origin",cls)
	if not PALETTES.has(owner):owner=cls
	var tier:int=clampi(int(a.get("fx_tier",0)),0,2)
	var index:int=str(a.get("visual_id","-1")).get_slice(":",1).to_int() if ":" in str(a.get("visual_id","")) else int(str(a.get("visual_id","-1")))
	var mastery:=index>=44
	var t:=.36
	match kind:
		"strike":t=.28
		"charge","dash":t=.24
		"leap":t=.32
		"heal","party_heal","shield","party_shield","resonance":t=.46
		"blast","nova","pull":t=.42
		"bolt","chain":t=.32
	return {"kind":kind,"motif":ULTIMATES.get(owner,"sun") if index==48 else MOTIFS.get(kind,"sun"),"owner":owner,"color":PALETTES.get(owner,Color("#ecd6a2")),"tier":tier,"mastery":mastery,"variant":posmod(index,5),"pose_time":t}
## Four existing attack frames are retimed per action, not new character atlases.
static func pose_column(kind:String,remaining:float,duration:float,reduced:bool)->int:
	if reduced:return 11
	var t:=clampf(1.0-remaining/maxf(.01,duration),0.0,.999)
	var edges:Vector3=Vector3(.22,.48,.78)
	match kind:
		"strike","charge","dash":edges=Vector3(.12,.36,.73)
		"heal","party_heal","shield","party_shield","resonance":edges=Vector3(.25,.62,.82)
		"blast","nova","pull":edges=Vector3(.30,.50,.76)
	return 10 if t<edges.x else 11 if t<edges.y else 12 if t<edges.z else 13
