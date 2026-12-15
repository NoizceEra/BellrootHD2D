extends RefCounted
## Stable, class-local art identity; saves keep the original skill IDs unchanged.
## Supports borrowed-kit IDs such as "bow:0" without changing progression.
static func key(cls: String, id: String) -> String:
	var owner: String = id.get_slice(":", 0) if ":" in id else cls
	var raw: String = id.get_slice(":", 1) if ":" in id else id
	if owner.is_empty() or not raw.is_valid_int():
		return "k_bolt"
	var index:=int(raw)
	var academy=preload("res://scripts/academy_arts.gd")
	if academy.includes(index):
		var a:Dictionary=academy.skill(index,owner)
		return "k_"+("arrow" if a.get("style","")=="arrow" else str(a.get("kind","bolt")))
	var outer=preload("res://scripts/outer_mastery_arts.gd")
	if index>=outer.FIRST and index<outer.END_INDEX:
		var a:Dictionary=outer.skill(owner,index)
		if not a.is_empty():return "k_"+("arrow" if a.get("style","")=="arrow" and a.kind in ["bolt","chain"] else str(a.kind))
	var frontier=preload("res://scripts/frontier_techniques.gd")
	if frontier.includes(index):
		var a:Dictionary=frontier.skill(owner,index)
		if not a.is_empty():return "k_"+("arrow" if a.get("style","")=="arrow" and a.kind in ["bolt","chain"] else str(a.kind))
	return "skill_%s_%d" % [owner, index]

static func path(cls: String, id: String) -> String:
	return "res://art/storybook/icon_%s.png" % key(cls, id)
