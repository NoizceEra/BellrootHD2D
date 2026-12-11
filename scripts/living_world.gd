extends RefCounted
## Local Living World progression. No shared currency, real-money purchases,
## or timer-generated items. Weekly commissions require actual supplies.
const Community:=preload("res://scripts/community.gd")
const Heritage:=preload("res://scripts/heritage.gd")
const Items:=preload("res://scripts/items.gd")
const SEASONS:=["Seedwake","Highbough","Harvestsong","Stillwater"]
const MAX_RENOWN:=15
const WEEK_SECONDS:=604800
const EVOLUTION_COINS:=100
const EVOLUTION_MIST:=3
# LW07: first local-only optional riddle at an existing heritage landmark.
# No new geometry, lore resolution, XP, materials, or shared rewards.
const SECRETS:={"garden_bell":{"site":"orchard_marker","name":"The Hidden Garden Bell","question":"Fruit and bare branches alternate on the stone. What does a garden need between harvests?","hint":"The older keeper speaks of a time when the orchards did not bear fruit.","answers":{"rest":"A season of rest","fire":"A season of fire","stone":"A season of stone"},"correct":"rest"}}
static func secret_visible(flags:Dictionary,id:String)->bool:
	return SECRETS.has(id) and SECRETS[id].site in flags.get("inspected_sites",[])
static func secret_solved(flags:Dictionary,id:String)->bool:
	var lw:Variant=flags.get("living_world",{})
	return lw is Dictionary and lw.get("secrets",[]) is Array and secret_visible(flags,id) and id in lw.get("secrets",[])
static func solve_secret(flags:Dictionary,id:String,answer:String)->bool:
	if not secret_visible(flags,id) or secret_solved(flags,id) or answer!=SECRETS[id].correct:return false
	var s:=state(flags)
	if not s.get("secrets") is Array:s.secrets=[]
	s.secrets.append(id)
	return true
static func week(now:float)->int:
	return maxi(0,int(floor((now+259200.0)/WEEK_SECONDS)))
static func season(now:float)->String:
	return SEASONS[week(now)%SEASONS.size()]
static func state(flags:Dictionary)->Dictionary:
	if not flags.get("living_world") is Dictionary:flags.living_world={}
	return flags.living_world
static func record(flags:Dictionary,site:String)->Dictionary:
	return flags.get("living_world",{}).get("commissions",{}).get(site,{})
static func renown(flags:Dictionary,site:String)->int:
	return clampi(int(record(flags,site).get("renown",0)),0,MAX_RENOWN)
static func total_renown(flags:Dictionary)->int:
	var result:=0
	for site in Community.WORKS:result+=renown(flags,site)
	return result
static func rank(flags:Dictionary,site:String)->String:
	var n:=renown(flags,site)
	return "Steward" if n>=15 else ("Ally" if n>=9 else ("Friend" if n>=3 else "Visitor"))
static func commission(flags:Dictionary,site:String,now:float)->Dictionary:
	if not Community.WORKS.has(site) or not Community.ready(flags,site) or Community.tier(flags,site)<Community.MAX_TIER:return {}
	var material:=Community.material(site)
	var count:=3+week(now)%3
	return {"name":season(now)+" supply commission","item":material,"count":count,"coins":count*Items.sell_price(material)+12,"week":week(now)}
static func can_deliver(flags:Dictionary,site:String,now:float)->bool:
	var job:=commission(flags,site,now)
	return not job.is_empty() and renown(flags,site)<MAX_RENOWN and int(record(flags,site).get("week",-1))<job.week and Items.count(flags,job.item)>=job.count
static func deliver(flags:Dictionary,site:String,now:float)->bool:
	if not can_deliver(flags,site,now):return false
	var job:=commission(flags,site,now)
	var s:=state(flags)
	if not s.get("commissions") is Dictionary:s.commissions={}
	s.commissions[site]={"week":job.week,"renown":mini(MAX_RENOWN,renown(flags,site)+3)}
	Items.add(flags,job.item,-job.count)
	flags.coins+=job.coins
	return true
static func merchant_discount(flags:Dictionary,npc:String)->int:
	if npc!="bramble":return 0
	var n:=total_renown(flags)
	return 15 if n>=45 else (10 if n>=21 else (5 if n>=6 else 0))
static func price(flags:Dictionary,npc:String,id:String)->int:
	if not Items.ITEMS.has(id):return 0
	var base:int=Items.ITEMS[id].value
	# Discounted purchase is always above resale value.
	return maxi(Items.sell_price(id)+1,ceili(base*(100-merchant_discount(flags,npc))/100.0)) if merchant_discount(flags,npc)>0 else base
static func evolved(flags:Dictionary,id:String)->bool:
	return id in flags.get("living_world",{}).get("evolved",[]) and id in flags.get("chorlings",[]) and int(flags.get("chorling_bond",{}).get(id,0))>=30
static func can_evolve(flags:Dictionary,id:String)->bool:
	return id in flags.get("chorlings",[]) and int(flags.get("chorling_bond",{}).get(id,0))>=30 and not evolved(flags,id) and int(flags.get("coins",0))>=EVOLUTION_COINS and Items.count(flags,"mist")>=EVOLUTION_MIST
static func evolve(flags:Dictionary,id:String)->bool:
	if not can_evolve(flags,id):return false
	var s:=state(flags)
	if not s.get("evolved") is Array:s.evolved=[]
	s.evolved.append(id)
	flags.coins-=EVOLUTION_COINS
	Items.add(flags,"mist",-EVOLUTION_MIST)
	return true
