extends SceneTree
## Frozen exact #878 sanitation/ID grammar versus live public implementation.
const Player=preload("res://scripts/player.gd")
const Skills=preload("res://scripts/skills.gd")
const Weather=preload("res://scripts/weather.gd")
var checks:=0
var failures:=0
var digest:=HashingContext.new()
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:print("FAIL ",label)
static func reference_sanitize(b: Dictionary, class_id: String) -> void:
	for field in ["ranks", "talents", "attrs"]:
		var raw: Variant = b.get(field)
		if not raw is Dictionary or (field == "attrs" and raw.is_empty()):
			# Absent/empty attrs means a partial build (build() always seeds
			# the kit base before a build can be saved): seed it exactly as
			# build() does for a class with no saved build at all.
			b[field] = Skills.KITS[class_id].attrs.duplicate() \
				if field == "attrs" and Skills.KITS.has(class_id) else {}
			continue
		for id in raw.keys():
			var value: Variant = raw[id]
			if not id is String or not (value is int or value is float) \
					or not is_finite(float(value)) or float(value) < 0.0 \
					or floor(float(value)) != float(value):
				raw.erase(id)
			elif float(value) > 10000.0:
				# Whole but huge (1e20) wraps int() to INT64_MIN; clamp far
				# above any legit attr/talent/rank instead of going negative.
				raw[id] = 10000
			elif value is float:
				raw[id] = int(value)
	# path/path2 are read into typed Strings (paths.current) and granted
	# into `in` checks (Skills.knows); wrong types error on every read.
	for field in ["path", "path2"]:
		if b.has(field) and not b[field] is String:
			b.erase(field)
	var granted: Variant = b.get("granted")
	if b.has("granted") and not granted is Array:
		b.erase("granted")
	elif granted is Array and granted.any(func(id): return not id is String):
		b["granted"] = granted.filter(func(id): return id is String)
	var mods: Variant = b.get("mods")
	if not mods is Dictionary:
		b["mods"] = {}
	else:
		for id in mods.keys():
			if not id is String or not mods[id] is String:
				mods.erase(id)
	var learned: Variant = b.get("learned")
	if not learned is Array:
		b["learned"] = []
	elif learned.any(func(id): return not id is String):
		b["learned"] = learned.filter(func(id): return id is String)
	var loadout: Variant = b.get("loadout")
	if loadout is Array:
		for slot in loadout.size():
			var id: Variant = loadout[slot]
			if not id is String or not reference_slot(id):
				# Fall back to the kit's starting slot, never a dead hotbar.
				loadout[slot] = str(slot) if slot < 4 else ""

## Check the saved identifier's shape before any catalogue lookup. A
## numeric suffix alone does not prove a known calling or a real ability.
## Keep canonical legacy own IDs and cross-trained IDs; mastery/academy
## abilities are local IDs only. Avoid constructing skill dictionaries on
## this hot path; these catalogue ranges are contiguous by contract.
static func reference_slot(id: String) -> bool:
	if id == "":
		return true
	var index := Skills.index(id)
	if index < 0 or index >= Skills.AcademyArts.END_INDEX:
		return false
	var key := str(index)
	if id == key:
		return true
	if Skills.AcademyArts.includes(index) or (index >= Skills.OuterArts.FIRST and index < Skills.OuterArts.END_INDEX):
		return false
	var from := Skills.origin("", id)
	return Skills.KITS.has(from) and id == from + ":" + key

func compare(raw:Dictionary,cls:String,label:String)->void:
	var old:=raw.duplicate(true)
	var live:=raw.duplicate(true)
	for round in 2:
		reference_sanitize(old,cls)
		Player._sanitize_build(live,cls)
		# Binary serialization compares numeric types and insertion order too.
		var want:=var_to_bytes(old)
		var got:=var_to_bytes(live)
		check(want==got,label+" round "+str(round))
		digest.update(want)
func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var rng:=RandomNumberGenerator.new()
	rng.seed=29122026
	var legal:Array[String]=[""]
	var forms:Array[String]=[""," ","n/a","bellstaff:","0:0","bow:0:0",":0","+0","-0","001","00","1.0","1e1","＋1"," 2 ","9223372036854775807","-9223372036854775807","-9223372036854775808"]
	for i in range(-4,Skills.AcademyArts.END_INDEX+4):
		for p in ["","bob:",":","bow:","hammer:","bellstaff:","blades:","windhook:","bow:extra:"]:
			for key in [str(i),"0"+str(i),"+"+str(i),str(i)+":0",str(i)+" "," "+str(i)]:
				forms.append(p+key)
	for i in Skills.AcademyArts.END_INDEX:
		legal.append(str(i))
		for cls in Skills.KITS:
			var key:=str(cls)+":"+str(i)
			if reference_slot(key):legal.append(key)
	for i in 1800:
		var text:=""
		for j in rng.randi_range(0,35):text+="0123:bow-+ x"[rng.randi_range(0,11)]
		forms.append(text)
	for id in forms:
		var want:=reference_slot(id)
		check(Player._valid_saved_slot(id)==want,"slot "+id)
		digest.update(PackedByteArray([1 if want else 0]))
	var values:Array=[null,-1,0,1,10000,10001,9223372036854775807,-9223372036854775807,3.0,-0.0,10001.0,1e20,0.3,-0.3,NAN,INF,-INF,true,false,"2",[],{}]
	for cls in Skills.KITS:
		for i in 90:
			var raw:=Skills.blank()
			raw.attrs={}
			raw.ranks={}
			raw.talents={}
			for field in ["attrs","ranks","talents"]:
				for j in rng.randi_range(0,12):
					var key:Variant="key"+str(j) if j%4!=0 else j
					raw[field][key]=values[rng.randi_range(0,values.size()-1)]
			raw.learned=[forms[rng.randi_range(0,forms.size()-1)],3,true]
			raw.granted=[null,legal[rng.randi_range(0,legal.size()-1)]]
			raw.mods={"0":"good",1:"bad","2":null}
			raw.path=3 if i%2==0 else "valid"
			raw.path2=[] if i%3==0 else "valid"
			raw.loadout=[]
			for j in rng.randi_range(0,10):
				var v:Variant=forms[rng.randi_range(0,forms.size()-1)] if j%3!=0 else 9
				raw.loadout.append(v)
			raw.future={"retained":true}
			compare(raw,cls,"mixed "+cls+str(i))
		for raw in [{},{"attrs":null,"ranks":[],"talents":false,"mods":[],"loadout":null},{"attrs":{"a":-1},"loadout":[0,"0","bow:001",false,"bow:6",""]},{"granted":3,"learned":false,"mods":[3],"attrs":{"spirit":-INF}}]:compare(raw,cls,"hostile")
	# The historical parser emitted an engine overflow diagnostic for a
	# malformed save ID. Test this only against the repaired grammar so
	# the clean frozen-reference digest remains directly comparable.
	if "--overflow-check" in OS.get_cmdline_user_args():
		for invalid in ["18446744073709551616", "bow:18446744073709551616", "99999999999999999999999999999", "-9223372036854775809"]:
			check(not Player._valid_saved_slot(invalid), "overflow grammar "+invalid)
		var overflow_build := Skills.blank()
		overflow_build.loadout = ["18446744073709551616", "bow:18446744073709551616", "0", "1", "-9223372036854775809"]
		Player._sanitize_build(overflow_build, "bow")
		check(overflow_build.loadout == ["0", "1", "0", "1", ""], "overflow fallback")
		print("BUILD_SANITIZE_OVERFLOW checked=5")
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var samples:Array=[]
	# Representative populated mid/late build; all values already legitimate.
	# Revalidate on every public query; benchmark sanitation only, not FPS.
	for cls in Skills.KITS:
		var b:=Skills.blank()
		b.attrs={"might":25,"spirit":15,"agility":22,"vigor":37}
		b.ranks={};b.talents={};b.mods={}
		for i in 24:b.ranks[str(i)]=i%5;b.mods[str(i)]="wide"
		for i in 18:b.talents["talent"+str(i)]=i%4
		b.learned=legal.slice(0,42);b.granted=legal.slice(0,18)
		b.loadout=["0","1","2","3","bow:4","hammer:5"]
		samples.append([cls,b])
	var calls:=2000
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var start:=Time.get_ticks_usec()
			for i in calls:
				var row:Array=samples[i%samples.size()]
				if old:reference_sanitize(row[1],row[0])
				else:Player._sanitize_build(row[1],row[0])
			var elapsed:=Time.get_ticks_usec()-start
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
	old_times.sort();new_times.sort()
	print("BUILD_SANITIZE_TIMING calls=",calls," reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[2]," median_actual_us=",new_times[2])
	print("BUILD_SANITIZE_PARITY grammar_forms=",forms.size()," legal_forms=",legal.size())
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","BuildSanitizeQA")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(g.save_game(),"starter save")
	var save_hash:=FileAccess.get_sha256(g.save_path)
	check(g.load_game() and FileAccess.get_sha256(g.save_path)==save_hash,"starter Continue")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	for i in 5:await process_frame
	check(not g.input_locked() and not g.chat_typing(),"starter unlocked")
	var before:Vector3=g.player.global_position
	var initial_flags:Dictionary=g.flags.duplicate(true)
	var initial_build:Dictionary=g.player.build().duplicate(true)
	var initial_ability:Dictionary=g.player.ability(0).duplicate(true)
	var initial_hp:float=g.player.hp
	var initial_zone:=Weather.zone_at(before)
	var sanitized:=initial_build.duplicate(true)
	reference_sanitize(sanitized,g.player.class_id)
	check(var_to_bytes(initial_build)==var_to_bytes(sanitized),"actual starter build valid")
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"actual touch movement")
	check(g.player.ability(0)==initial_ability and g.player.build()==initial_build,"actual ability/build unchanged")
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("BUILD_SANITIZE_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_children=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("BUILD_SANITIZE_RESULT checks=",checks," failures=",failures," digest=",digest.finish().hex_encode())
	quit(0 if failures==0 else 1)
