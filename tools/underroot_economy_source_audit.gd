extends SceneTree
const C=preload("res://scripts/underroot/deep_catalog.gd")
const P=preload("res://scripts/underroot/deep_progress.gd")
const A=preload("res://scripts/underroot/arsenal.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func survey()->RefCounted:
	var p:=P.new()
	p.visit("underroot_accord","marl")
	p.visit("underroot_accord","rook")
	p.visit("underroot_lumenwater","spring")
	p.visit("underroot_archive","salvage")
	p.visit("underroot_accord","forge")
	p.visit("underroot_archive","machine")
	p.visit("underroot_accord","marl")
	return p
func _initialize()->void:
	# No synthetic balances: use actual local finite sources. Defeats here are
	# ledger fixtures, not combat performance certification.
	var p:=survey()
	check("full survey chain",p.done.size()==6 and p.consistent())
	var base:Dictionary=p.snapshot()
	for kit in ["bellstaff","bow","blades","hammer","windhook"]:
		var gear_ids:Array=[]
		for id in A.GEAR:
			if A.GEAR[id].slot=="weapon" and A.compatible(id,kit):gear_ids.append(id)
		check("calling has authored weapon "+kit,not gear_ids.is_empty())
		for id in gear_ids:
			var copy:=P.replay(base)
			check("calling can craft from ordinary gathering "+id,copy.craft(id))
			check("calling can equip "+id,copy.equip(id,kit))
			for other in ["bellstaff","bow","blades","hammer","windhook"]:
				if other!=kit:check("cross-calling equip denied "+id+other,not copy.equip(id,other))
			check("mandatory repair key still obtainable "+id,copy.grant_repair_key() and copy.consume_repair_key() and copy.consistent())
	for foe in C.FOES:
		check("finite drop "+foe,p.record_defeat(foe))
		var before:Dictionary=p.bag.duplicate()
		check("no repeated drop "+foe,not p.record_defeat(foe) and p.bag==before)
	for note in ["root_span","fungal_bank","reed_notch","weathered_mark","waterline"]:p.observe(note)
	for care in P.CARE:
		check("finite stewardship "+care,p.steward(care))
		check("no repeat stewardship "+care,not p.steward(care))
	for offer in P.BARTER:
		check("finite barter "+offer,p.exchange(offer))
		check("no repeat barter "+offer,not p.exchange(offer))
	check("all source events replay exactly",p.consistent())
	var rich:Dictionary=p.snapshot()
	for item in C.RECIPES:
		if item=="accord_lantern":
			check("mandatory lantern has exact ownership",p.bag.get(item,0)==1 and not p.craft(item))
			continue
		var copy:=P.replay(base if item=="rootglass_sabre" else rich)
		var before:Dictionary=copy.bag.duplicate()
		check("recipe reachable "+item,copy.craft(item))
		for mat in C.RECIPES[item]:
			check("exact deduction "+item+mat,int(copy.bag.get(mat,0))==int(before.get(mat,0))-int(C.RECIPES[item][mat]))
		check("single output "+item,copy.bag.get(item,0)==1)
		check("no duplicate craft "+item,not copy.craft(item))
		check("recipe replay "+item,copy.consistent())
	print("ECONOMY_SOURCE_AUDIT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
