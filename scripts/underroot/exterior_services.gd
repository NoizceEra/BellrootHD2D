extends RefCounted
## Optional local civic commissions. Progress is bounded, independent of inventory.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const KEY:="exterior_services"
const LIMIT:=999
const Items=preload("res://scripts/items.gd")
const CAMP_KEY:="exterior_camp"
static var _data:Dictionary={}
static func catalog()->Dictionary:
	if _data.is_empty():
		var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://content/regions/exterior_services.json"))
		if raw is Dictionary and raw.get("schema")==1:_data=raw.get("regions",{})
	return _data
static func ids()->Array:return catalog().keys()
static func spec(id:String)->Dictionary:return catalog().get(id,{})
static func region(pos:Vector3)->String:
	if F.holds(pos):return F.ID
	if W.holds(pos):return W.ID
	return E.at(pos)
static func center(id:String)->Vector3:
	if id==F.ID:return F.CENTER
	if id==W.ID:return W.CENTER
	return E.center(id)
static func eligible(flags:Dictionary,id:String)->bool:
	if not id in ids():return false
	if id==F.ID:return W.eligible(flags)
	if id==W.ID:return E.base_ready(flags)
	return E.complete(flags,id)
static func integer(v:Variant)->bool:
	return (v is int or v is float) and is_finite(float(v)) and floorf(float(v))==float(v)
static func valid(state:Variant,flags:Dictionary)->bool:
	if not state is Dictionary or state.size()!=2 or not integer(state.get("schema")) or state.schema!=1:return false
	var rows:Variant=state.get("regions")
	if not rows is Dictionary or rows.is_empty() or rows.size()>ids().size():return false
	for id in rows:
		if not id is String or not eligible(flags,id):return false
		var row:Variant=rows[id]
		if not row is Dictionary or row.size()!=2 or not integer(row.get("stage")) or not integer(row.get("completed")):return false
		if row.stage<0 or row.stage>3 or row.completed<0 or row.completed>LIMIT:return false
		if (row.stage==0 and row.completed==0) or (row.completed==LIMIT and row.stage!=0):return false
	return true
static func row(flags:Dictionary,id:String)->Dictionary:
	var state:Variant=flags.get(KEY,{})
	if not valid(state,flags):return {"stage":0,"completed":0}
	return state.regions.get(id,{"stage":0,"completed":0}).duplicate()
static func local(site:Dictionary)->Vector3:return Vector3(float(site.at[0]),0,float(site.at[1]))
static func site_at(id:String,pos:Vector3)->Dictionary:
	if id not in ids() or region(pos)!=id:return {}
	for site in spec(id).sites:
		if pos.distance_to(center(id)+local(site))<=1.8:return site
	return {}
static func next_site(flags:Dictionary,id:String)->Dictionary:
	var r:=row(flags,id)
	return spec(id).sites[0 if r.stage==3 else int(r.stage)]
static func propose(flags:Dictionary,id:String,site_id:String)->Dictionary:
	if not eligible(flags,id):return {}
	var old:Variant=flags.get(KEY,{})
	if not old is Dictionary or (not old.is_empty() and not valid(old,flags)):return {}
	var r:=row(flags,id)
	if r.completed>=LIMIT or next_site(flags,id).id!=site_id:return {}
	if r.stage==3:
		r.stage=0
		r.completed=int(r.completed)+1
	else:r.stage=int(r.stage)+1
	var rows:Dictionary=old.get("regions",{}).duplicate(true)
	rows[id]=r
	return {"schema":1,"regions":rows}
static func objective(flags:Dictionary,id:String)->Array:
	if not eligible(flags,id) or row(flags,id).stage==0:return []
	var site:=next_site(flags,id)
	return [spec(id).title,("Return to " if row(flags,id).stage==3 else "Visit ")+str(site.name),center(id)+local(site)]
static func rank(count:int)->String:
	return "Road Friend" if count>=10 else "Trusted Helper" if count>=3 else "New Helper" if count>0 else "Unregistered"

# Shops use established consumables and full existing list prices. The
# commission rank unlocks the second offer, never grants free Chimes.
static func shop_at(flags:Dictionary,pos:Vector3)->String:
	var id:=region(pos)
	if not eligible(flags,id):return ""
	var shop:Dictionary=spec(id).shop
	return id if pos.distance_to(center(id)+local(shop))<=1.8 else ""
static func offers(flags:Dictionary,id:String)->Array:
	if not eligible(flags,id):return []
	var stock:Array=spec(id).shop.stock
	return stock.duplicate() if row(flags,id).completed>=1 else stock.slice(0,1)
static func can_buy(flags:Dictionary,id:String,item:String)->bool:
	return item in offers(flags,id) and Items.ITEMS.has(item) and Items.ITEMS[item].kind=="use" and int(flags.get("coins",0))>=int(Items.ITEMS[item].value) and Items.count(flags,item)<99
static func buy(flags:Dictionary,id:String,item:String)->bool:
	if not can_buy(flags,id,item):return false
	flags.coins-=int(Items.ITEMS[item].value)
	Items.add(flags,item,1)
	return true

# Resume only from fixed known arrival pads, not arbitrary saved coordinates.
# The main save position stays Lebellia for compatibility with older clients.
static func camp_valid(value:Variant,flags:Dictionary)->bool:
	if not value is String:return false
	if value==F.ID:return F.eligible(flags)
	if not F.first_contact(flags):return false
	if value==W.ID:return W.eligible(flags)
	return value in E.ids() and E.eligible(value,flags)
static func camp_point(id:String)->Vector3:
	if id==F.ID:return F.ARRIVAL+Vector3(3,0,-3)
	if id==W.ID:return W.ARRIVAL+Vector3(3,0,-3)
	return E.arrival(id)+Vector3(3,0,-3)

## Only successful circuit closure earns XP. First completion is a bonus;
## repeatable service is supplementary progression, not a core requirement.
static func circuit_xp(level:int,completed_before:int)->int:
	var skills=preload("res://scripts/skills.gd")
	if level<1 or level>=skills.LEVEL_CAP or completed_before<0 or completed_before>=LIMIT:return 0
	return maxi(1,roundi(float(skills.xp_needed(level))*(.15 if completed_before==0 else .05)))
