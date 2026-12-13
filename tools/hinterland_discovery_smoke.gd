extends SceneTree
const H=preload("res://scripts/heritage.gd")
const S=preload("res://scripts/sky_secrets.gd")
const D=preload("res://scripts/hinterland_data.gd")
const F=preload("res://scripts/willowmere_fen.gd")
const G=F
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	var flags:Dictionary={"chests":[]}
	for id in ["bramblebrook_ring","cloverbell_stone","oldroot_ledger"]:
		var site:Dictionary=H.SITES[id]
		check(D.home_holds(site.at),"heritage inside home")
		check(H.site_at(site.at)==id,"heritage lookup")
		check(site.count==2 and site.record.length()>30,"reward and record")
	for id in ["aetherfern_echo","starweft_echo","nimbus_echo"]:
		var site:Dictionary=S.SITES[id]
		check(S.nearby(site.at,flags)==id,"discoverable echo")
		check(not S.discover(flags,id).is_empty(),"first claim")
		check(S.discover(flags,id).is_empty(),"duplicate rejected")
		check(S.claimed(flags,id),"persistent key")
	check(S.valid_positions(),"all sky echoes walkable")
	for id in ["moonreed_cache","shellsong_resin","tideglass_cache"]:
		check(F.holds(F.CENTRE+G.GATHERS[id].at),"gather location")
	print("HINTERLAND_DISCOVERY ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
