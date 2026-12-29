extends RefCounted
## Separate expedition ledger; released solo journeys preserve it at checkpoints.
## No global inventory or multiplayer entitlement.
const C=preload("res://scripts/underroot/deep_catalog.gd")
const Field=preload("res://scripts/underroot/field_notes.gd")
var observations:Dictionary={}
var stewardship:Dictionary={}
const CARE:={
	"trail_check":{"resident":"warden","name":"Mark the safe trail","need":"root_span","text":"Confirm the Root Span before reporting to Pip.","give":"rootglass"},
	"fungal_notes":{"resident":"gardener","name":"Leave the young caps","need":"fungal_bank","text":"Record Glowcap Bank without harvesting young caps.","give":"reed_fibre"},
	"weave_record":{"resident":"weaver","name":"Compare the reed marks","need":"reed_notch","text":"Bring the notch observation, not a verdict.","give":"memory_thread"},
	"lamp_care":{"resident":"lamplighter","name":"Stock the spare lamps","need":"lantern_craft","text":"After crafting the survey lantern, donate one resin.","cost":"lantern_resin"},
	"stone_care":{"resident":"stonemender","name":"Record the paving seam","need":"weathered_mark","text":"Compare the weathered mark and leave one spare rootglass.","cost":"rootglass"},
	"water_record":{"resident":"archive","name":"Copy the waterline","need":"waterline","text":"Preserve the waterline observation for the archive.","give":"silt_pearl"}
}
func profession_count()->int:
	var count:=0
	for e in journal:
		if e[0]=="craft":count+=1
	return count
func profession_title()->String:
	var count:=profession_count()
	return "Survey artisan" if count>=5 else ("Apprentice maker" if count>=3 else ("Field maker" if count>=1 else "Untrained"))
func can_steward(id:String)->bool:
	if not CARE.has(id) or stewardship.has(id) or journal.size()>=64:return false
	var task:Dictionary=CARE[id]
	if not observations.has(task.need) and not done.has(task.need):return false
	if task.has("cost"):
		# No donations before the mandatory lantern is made.
		return done.has("lantern_craft") and int(bag.get(task.cost,0))>=1
	return true
func steward(id:String)->bool:
	if not can_steward(id):return false
	var task:Dictionary=CARE[id]
	if task.has("cost"):bag[task.cost]=int(bag[task.cost])-1
	if task.has("give"):bag[task.give]=int(bag.get(task.give,0))+1
	stewardship[id]=true
	journal.append(["steward",id])
	return true
func main_beats(awake:bool,vault_complete:bool)->int:
	return done.size()+(1 if awake else 0)+(1 if vault_complete else 0)
var done:Dictionary={}
var bag:Dictionary={}
var collected:Dictionary={}
var defeated:Dictionary={}
var exchanged:Dictionary={}
var equipped:Dictionary={}
var journal:Array=[]
var key_used:=false
const A=preload("res://scripts/underroot/arsenal.gd")
const BARTER:={"resin":{"cost":"silt_pearl","count":1,"item":"lantern_resin"},"fibre":{"cost":"rootglass","count":1,"item":"reed_fibre"}}
func reset()->void:
	observations.clear()
	stewardship.clear()
	done.clear()
	bag.clear()
	collected.clear()
	defeated.clear()
	exchanged.clear()
	equipped.clear()
	journal.clear()
	key_used=false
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
	journal.append(["exchange",id])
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
	journal.append(["craft",id])
	return true
func visit(region:String,site:String)->String:
	if not C.SITES.get(region,{}).has(site):return ""
	# Gather only at registered site, once per expedition.
	var material_text:=""
	var changed:=false
	if C.GATHER.has(site) and not collected.has(site):
		collected[site]=true
		changed=true
		for item in C.GATHER[site]:
			bag[item]=int(bag.get(item,0))+int(C.GATHER[site][item])
		material_text=" Survey materials collected in the expedition satchel."
	for q in C.QUESTS:
		if q.region!=region or q.site!=site or done.has(q.id):continue
		if not q.requires.all(func(id):return done.has(id)):continue
		if q.has("craft") and int(bag.get(q.craft,0))<1 and not craft(q.craft):return "Gather the lantern ingredients at Lumenwater first."
		done[q.id]=true
		journal.append(["visit",region,site])
		return q.name+" — "+q.speech+material_text
	if changed:journal.append(["visit",region,site])
	if site=="forge":
		# Additional recipe operations are intentionally explicit rather than auto-crafting.
		return "The workbench is ready. The regional recipe catalog is a preview."+material_text
	return "Survey notes recorded. No further task here yet."+material_text
func observe(id:String)->bool:
	if not Field.RECORDS.has(id) or observations.has(id) or journal.size()>=64:return false
	observations[id]=true
	journal.append(["observe",id])
	return true
func record_defeat(id:String)->bool:
	if not C.FOES.has(id) or defeated.has(id):return false
	defeated[id]=true
	var item:String=C.FOES[id].drop
	if item!="":bag[item]=int(bag.get(item,0))+1
	journal.append(["defeat",id])
	return true
func grant_repair_key()->bool:
	if key_used or not done.has("report") or int(bag.get("repair_key",0))!=0:return false
	bag.repair_key=1
	journal.append(["spare"])
	return true
func consume_repair_key()->bool:
	if key_used or not done.has("report") or int(bag.get("repair_key",0))!=1:return false
	bag.erase("repair_key")
	key_used=true
	journal.append(["consume"])
	return true
func snapshot()->Dictionary:
	return {"schema":1,"events":journal.duplicate(true),"equipped":equipped.duplicate(true)}
## Rebuild derived resource counts from bounded operations, not serialized balances.
## This is local integrity validation, not proof of authenticated gameplay.
static func replay(state:Variant)->RefCounted:
	if not state is Dictionary or state.size()!=3:return null
	if not (state.get("schema") is int or state.get("schema") is float) or state.schema!=1:return null
	var events:Variant=state.get("events")
	var gear:Variant=state.get("equipped")
	if not events is Array or events.size()>64 or not gear is Dictionary or gear.size()>3:return null
	var out:RefCounted=load("res://scripts/underroot/deep_progress.gd").new()
	for event in events:
		if not event is Array or event.is_empty() or event.size()>3:return null
		for value in event:
			if not value is String or value.length()>64:return null
		var before:int=out.journal.size()
		match event[0]:
			"visit":
				if event.size()!=3:return null
				out.visit(event[1],event[2])
			"craft":
				if event.size()!=2 or not out.craft(event[1]):return null
			"exchange":
				if event.size()!=2 or not out.exchange(event[1]):return null
			"steward":
				if event.size()!=2 or not out.steward(event[1]):return null
			"observe":
				if event.size()!=2 or not out.observe(event[1]):return null
			"defeat":
				if event.size()!=2 or not out.record_defeat(event[1]):return null
			"spare":
				if event.size()!=1 or not out.grant_repair_key():return null
			"consume":
				if event.size()!=1 or not out.consume_repair_key():return null
			_:return null
		if out.journal.size()!=before+1 or out.journal[-1]!=event:return null
	for slot in gear:
		if not slot is String or not gear[slot] is String:return null
		var id:String=gear[slot]
		if not A.GEAR.has(id) or A.GEAR[id].slot!=slot or int(out.bag.get(id,0))!=1:return null
		out.equipped[slot]=id
	return out
func consistent()->bool:
	var rebuilt:=replay(snapshot())
	return rebuilt!=null and rebuilt.bag==bag and rebuilt.done==done and rebuilt.collected==collected and rebuilt.defeated==defeated and rebuilt.exchanged==exchanged and rebuilt.key_used==key_used and rebuilt.observations==observations and rebuilt.stewardship==stewardship
func objective()->String:
	for q in C.QUESTS:
		if not done.has(q.id):return q.name
	return "Accord survey complete"
