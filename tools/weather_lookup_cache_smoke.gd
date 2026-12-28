extends SceneTree
## Weather memoization exact-equivalence guard. No rounded cell or gameplay-state cache.
const W = preload("res://scripts/weather.gd")
const Rooms = preload("res://scripts/interiors.gd")
const Zones = preload("res://scripts/zones.gd")
const Registry = preload("res://scripts/region_registry.gd")
const Ext = preload("res://scripts/underroot/exterior_story.gd")
var checks:=0
var failures:=0

func _initialize()->void:call_deferred("_run")

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("WEATHER_CACHE_FAIL "+label)

func sample(p:Vector3,names:Dictionary)->void:
	var ref:=W._zone_at_uncached(p)
	check(W._zone_at_cached(p)==ref and W._zone_at_cached(p)==ref,"exact miss/hit classification "+str(p))
	check(W.zone_at(p)==ref,"actual public classification "+str(p))
	names[ref]=true

func _run()->void:
	var names:Dictionary={}
	var seeds:Array[Vector3]=[
		Vector3.ZERO,Vector3(0.00001,0,0),Vector3(-0.00001,0,0),
		Vector3(100,0,0),Vector3(100.00001,0,0),Vector3(80,0,-36),
		Vector3(-10000,0,-10000),Vector3(10000,0,10000),
	]
	var registry:=Registry.new()
	registry.enable_underroot_preview()
	for row in registry.report().destinations:
		var a:Array=row.arrival
		seeds.append(Vector3(a[0],a[1],a[2]))
		names[row.name]=true
	for row in Ext.regions():
		var c:=Ext.center(row.id)
		var h:Array=row.half
		for sign_ in [-1.0,1.0]:
			seeds.append(c+Vector3(sign_*(float(h[0])+.7-.0001),0,0))
			seeds.append(c+Vector3(sign_*(float(h[0])+.7+.0001),0,0))
			seeds.append(c+Vector3(0,0,sign_*(float(h[1])+.7-.0001)))
			seeds.append(c+Vector3(0,0,sign_*(float(h[1])+.7+.0001)))
	for id in Rooms.LIST:
		var c:=Rooms.centre(id)
		seeds.append(c)
		seeds.append(c+Vector3(6.00001,0,0))
		seeds.append(c+Vector3(5.99999,0,0))
		names[Rooms.LIST[id].name]=true
	for row in Zones.LIST:names[row.name]=true
	for id in Zones.DUNGEONS:names[Zones.DUNGEONS[id].name]=true
	for p in seeds:sample(p,names)
	var rng:=RandomNumberGenerator.new();rng.seed=2317
	for i in 800:
		sample(Vector3(rng.randf_range(-350,350),rng.randf_range(-5,5),rng.randf_range(-350,350)),names)
	# Exact finite key capacity and FIFO eviction. Clear only the test's
	# private static cache between cases, not runtime production state.
	W._zone_cache.clear();W._zone_cache_keys.clear();W._zone_cache_next=0
	var oldest:=Vector3(-200,0,0)
	W._zone_at_cached(oldest)
	for i in W.ZONE_CACHE_LIMIT:
		W._zone_at_cached(Vector3(200.0+float(i)/1000.0,0,21.0))
	check(W._zone_cache.size()==W.ZONE_CACHE_LIMIT and W._zone_cache_keys.size()==W.ZONE_CACHE_LIMIT,"bounded FIFO capacity")
	check(not W._zone_cache.has(oldest),"oldest exact coordinate evicted")
	check(W._zone_at_cached(oldest)==W._zone_at_uncached(oldest),"evicted coordinate recomputes")
	var count:=W._zone_cache.size()
	var bad:=Vector3(0,NAN,0)
	check(W._zone_at_cached(bad)==W._zone_at_uncached(bad),"nonfinite coordinate bypass")
	check(W._zone_cache.size()==count,"nonfinite coordinate never retained")
	names["Bell Tower"]=true;names["Chimecross"]=true;names["unknown weather label"]=true;names[""]=true
	for zone in names:
		for restored in [false,true,false]:
			check(W.of_zone(zone,restored)==W._of_zone_uncached(zone,restored),"zone/state parity "+zone)
	check(W.of_zone("Bell Tower",false)=="drought" and W.of_zone("Bell Tower",true)=="rain","Warden transition immediate")
	check(W.of_zone("Chimecross",false)=="clear" and W.of_zone("Chimecross",true)=="rain","restored mainland fallback immediate")
	for i in W.OF_ZONE_CACHE_LIMIT+20:
		var label:="unrecognised_%d"%i
		check(W.of_zone(label,false)==W._of_zone_uncached(label,false),"unknown zone bounded fallback")
		check(W.of_zone(label,true)==W._of_zone_uncached(label,true),"restored unknown zone bounded fallback")
	check(W._weather_before.size()<=W.OF_ZONE_CACHE_LIMIT and W._weather_after.size()<=W.OF_ZONE_CACHE_LIMIT,"bounded state caches")
	var long_label:="x".repeat(200)
	var prior:=W._weather_before.size()
	check(W.of_zone(long_label,false)==W._of_zone_uncached(long_label,false) and W._weather_before.size()==prior,"oversized unknown label not retained")
	# Source/editor and browser use original coordinate path. Standalone
	# actual release feature is verified separately in the native package.
	var should_cache:=OS.has_feature("standalone_saga") and not OS.has_feature("web")
	for arg in OS.get_cmdline_args()+OS.get_cmdline_user_args():
		if arg.begins_with("--later-pack=") or arg.begins_with("--optional-packs="):should_cache=false
	check(W._can_use_zone_cache()==should_cache,"only full standalone coordinate cache allowed")
	W._zone_cache.clear();W._zone_cache_keys.clear();W._zone_cache_next=0
	var public_pt:=Vector3(0.12345,0,0.54321)
	var public_result:=W.zone_at(public_pt)
	check(public_result==W._zone_at_uncached(public_pt),"public lookup matches legacy")
	check(W._zone_cache.has(public_pt)==should_cache,"actual public path obeys deferred/standalone policy")
	print("WEATHER_CACHE_POLICY standalone=",OS.has_feature("standalone_saga")," enabled=",should_cache," cached_public=",W._zone_cache.has(public_pt))
	print("WEATHER_CACHE_COVERAGE %d/%d failures=%d positions=%d zones=%d"%[checks-failures,checks,failures,seeds.size()+800,names.size()])
	quit(0 if failures==0 else 1)
