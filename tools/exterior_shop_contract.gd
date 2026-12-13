extends SceneTree
const S=preload("res://scripts/underroot/exterior_services.gd")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const Items=preload("res://scripts/items.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	check(S.circuit_xp(50,0)==459,"first circuit bonus")
	check(S.circuit_xp(50,1)==153,"repeat circuit modest reward")
	check(S.circuit_xp(99,0)==1341,"late level reward")
	check(S.circuit_xp(100,0)==0,"capped XP")
	check(S.circuit_xp(50,999)==0,"completed ledger cannot reward")
	for ending in ["preserve","share"]:
		var flags:Dictionary={"coins":1000,"bag":{},"quests":{"m24_lantern":{"n":1,"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],"underroot_charter":{"schema":"underroot-charter-v1","accepted":true},"underroot_unaa":{"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]},"underroot_act":{"schema":1,"stage":4,"choice":ending}}
		check(S.camp_valid(F.ID,flags),"eligible Vault can resume at Outer Watch before first contact")
		flags[F.KEY]={"schema":1,"records":["fox_scout"]}
		check(S.camp_valid(F.ID,flags) and not S.camp_valid(W.ID,flags),"first contact resume only")
		check(S.offers(flags,F.ID).is_empty(),"local story prerequisite for shop")
		flags[F.KEY].records=F.ORDER.duplicate()
		check(S.camp_valid(W.ID,flags),"Windgrass permitted")
		flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
		check(S.camp_valid("briarwood_commons",flags) and not S.camp_valid("highwind_ridge",flags),"ordered region resume")
		flags[E.KEY]={"schema":1,"records":{"briarwood_commons":E.order("briarwood_commons"),"highwind_ridge":E.order("highwind_ridge")}}
		for id in S.ids():
			var spec:=S.spec(id)
			var pos:=S.center(id)+S.local(spec.shop)
			check(S.shop_at(flags,pos)==id,"shop proximity "+id)
			check(S.shop_at(flags,pos+Vector3(2,0,0))=="","remote denied")
			check(S.camp_valid(id,flags) and S.region(S.camp_point(id))==id,"known arrival pad")
			check(S.offers(flags,id)==[spec.shop.stock[0]],"base offer only")
			check(not S.buy(flags,id,spec.shop.stock[1]),"rank locked")
			for index in [0,1,2,0]:flags[S.KEY]=S.propose(flags,id,spec.sites[index].id)
			check(S.offers(flags,id)==spec.shop.stock,"rank unlocked")
			var item:String=spec.shop.stock[1]
			var price:int=Items.ITEMS[item].value
			check(price>Items.sell_price(item),"no purchase/resale arbitrage")
			var before:=flags.duplicate(true)
			check(not S.buy(flags,id,"unknown"),"unknown denied")
			check(flags==before,"rejection pure")
			check(S.buy(flags,id,item),"purchase allowed")
			check(flags.coins==before.coins-price and Items.count(flags,item)==Items.count(before,item)+1,"exact debit and grant")
			var low:=flags.duplicate(true)
			low.coins=price-1
			var snapshot:=low.duplicate(true)
			check(not S.buy(low,id,item) and low==snapshot,"insufficient Chimes rollback")
			var capped:=flags.duplicate(true)
			capped.bag[item]=99
			snapshot=capped.duplicate(true)
			check(not S.buy(capped,id,item) and capped==snapshot,"inventory cap")
		check(not S.camp_valid("unknown",flags) and not S.camp_valid(Vector3.ZERO,flags),"unknown or coordinate denied")
		flags.erase(F.KEY)
		check(not S.camp_valid("highwind_ridge",flags) and S.offers(flags,"highwind_ridge").is_empty(),"orphaned access denied")
	print("EXTERIOR_SHOP_CONTRACT %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
