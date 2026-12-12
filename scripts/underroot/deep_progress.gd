extends RefCounted
## Temporary native expedition ledger. No live inventory or save writes.
const C=preload("res://scripts/underroot/deep_catalog.gd")
var done:Dictionary={}
var bag:Dictionary={}
var collected:Dictionary={}
var defeated:Dictionary={}
var exchanged:Dictionary={}
var equipped:Dictionary={}
const A=preload("res://scripts/underroot/arsenal.gd")
const BARTER:={"resin":{"cost":"silt_pearl","count":1,"item":"lantern_resin"},"fibre":{"cost":"rootglass","count":1,"item":"reed_fibre"}}
func reset()->void:
	done.clear()
	bag.clear()
	collected.clear()
	defeated.clear()
	exchanged.clear()
	equipped.clear()
func equip(id:String,kit:String)->bool:
	if not A.compatible(id,kit) or int(bag.get(id,0))!=1:return false
	equipped[A.GEAR[id].slot]=id
	return true
func unequip(slot:String)->bool:
	return equipped.erase(slot)
func active_gear(kit:String)->Dictionary:
	var result:Dictionary={}
	for slot in equipped:
		var id:String=equipped[slot]
		if A.compatible(id,kit) and A.GEAR[id].slot==slot and int(bag.get(id,0))==1:result[slot]=id
	return result
func gear_bonus(kit:String,key:String)->float:
	var total:=0.0
	for id in active_gear(kit).values():total+=float(A.GEAR[id].get(key,0.0))
	return total
func can_exchange(id:String)->bool:
	if not BARTER.has(id) or exchanged.has(id):return false
	var offer:Dictionary=BARTER[id]
	return int(bag.get(offer.cost,0))>=offer.count
func exchange(id:String)->bool:
	if not can_exchange(id):return false
	var offer:Dictionary=BARTER[id]
	bag[offer.cost]=int(bag[offer.cost])-offer.count
	bag[offer.item]=int(bag.get(offer.item,0))+1
	exchanged[id]=true
	return true
func can_craft(id:String)->bool:
	if not C.RECIPES.has(id):return false
	var recipe:Dictionary=C.RECIPES[id]
	if int(bag.get(id,0))>=1:return false
	for mat in recipe:
		if int(bag.get(mat,0))<int(recipe[mat]):return false
	return true
func craft(id:String)->bool:
	if not can_craft(id):return false
	var recipe:Dictionary=C.RECIPES[id]
	for mat in recipe:bag[mat]=int(bag[mat])-int(recipe[mat])
	bag[id]=1
	return true
func visit(region:String,site:String)->String:
	if not C.SITES.get(region,{}).has(site):return ""
	# Gather only at registered site, once per expedition.
	var material_text:=""
	if C.GATHER.has(site) and not collected.has(site):
		collected[site]=true
		for item in C.GATHER[site]:
			bag[item]=int(bag.get(item,0))+int(C.GATHER[site][item])
		material_text=" Survey materials collected (temporary)."
	for q in C.QUESTS:
		if q.region!=region or q.site!=site or done.has(q.id):continue
		if not q.requires.all(func(id):return done.has(id)):continue
		if q.has("craft") and int(bag.get(q.craft,0))<1 and not craft(q.craft):return "Gather the lantern ingredients at Lumenwater first."
		done[q.id]=true
		return q.name+" — "+q.speech+material_text
	if site=="forge":
		# Additional recipe operations are intentionally explicit rather than auto-crafting.
		return "The workbench is ready. The regional recipe catalog is a preview."+material_text
	return "Survey notes recorded. No further task here yet."+material_text
func record_defeat(id:String)->bool:
	if not C.FOES.has(id) or defeated.has(id):return false
	defeated[id]=true
	var item:String=C.FOES[id].drop
	bag[item]=int(bag.get(item,0))+1
	return true
func objective()->String:
	for q in C.QUESTS:
		if not done.has(q.id):return q.name
	return "Accord survey complete (temporary)"
