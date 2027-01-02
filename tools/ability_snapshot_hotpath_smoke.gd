extends SceneTree
## Loaded against the exact previously certified native PCK. Baseline is
## the packed Player implementation; candidate is the external scoped script.
const Baseline=preload("res://scripts/player.gd")
const Skills=preload("res://scripts/skills.gd")
const Paths=preload("res://scripts/paths.gd")
const ALL=63
class FixtureGear extends RefCounted:
	var haste:=0.0
	func gear_bonus(_cls:String,key:String)->float:
		return haste if key=="haste" else 0.0
class FixtureGame extends Node:
	var flags:Dictionary={"gear":{},"mastery":{},"murmurs":[]}
	var companion_cost:=0.0
	var deep:=false
	var deep_progress:=FixtureGear.new()
	func chorling_bonus(key:String)->float:
		return companion_cost if key=="cost" else 0.0
	func underroot_gear_active()->bool:
		return deep
var candidate:GDScript
var baseline:Node
var live:Node
var g1:FixtureGame
var g2:FixtureGame
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<20:printerr("ABILITY_BATCH_FAIL ",label)
func reset_calling(cls:String,raw:Dictionary,rank:int)->void:
	baseline.class_id=cls
	live.class_id=cls
	baseline.level=rank
	live.level=rank
	baseline.builds={cls:raw.duplicate(true)}
	live.builds={cls:raw.duplicate(true)}
func old_abilities(mask:int)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for i in Skills.SLOT_COUNT:
		rows.append(baseline.ability(i) if (mask & (1 << i)) != 0 else {})
	return rows
func compare(mask:int,context:String,label:String)->void:
	# Actual presentation lanes both obtain build() before evaluating skills.
	# Also test a raw caller to cover no-preceding-read legacy repair.
	if context!="raw":
		check(var_to_bytes(baseline.build())==var_to_bytes(live.build()),label+" preceding "+context+" build")
	var old:=old_abilities(mask)
	var snapshot:Array[Dictionary]=live.ability_snapshot(mask)
	check(var_to_bytes(old)==var_to_bytes(snapshot),label+" exact row/field/null/type/order")
	check(var_to_bytes(baseline.builds)==var_to_bytes(live.builds),label+" exact resulting mutable builds")
func build_for(cls:String)->Dictionary:
	var out:=Skills.blank()
	out.attrs=Skills.KITS[cls].attrs.duplicate()
	return out
func compile_exact(env:String)->GDScript:
	var source:=FileAccess.get_file_as_string(OS.get_environment(env))
	if source.is_empty():
		printerr("ABILITY_BATCH_FAIL missing source ",env)
		return null
	var compiled:=GDScript.new()
	compiled.source_code=source
	if compiled.reload()!=OK:
		printerr("ABILITY_BATCH_FAIL compiler ",env)
		return null
	return compiled
func _run()->void:
	candidate=compile_exact("BELLROOT_CANDIDATE_PLAYER")
	if candidate==null:
		printerr("ABILITY_BATCH_FAIL candidate load")
		quit(1)
		return
	var hud_candidate:=compile_exact("BELLROOT_CANDIDATE_HUD")
	var touch_candidate:=compile_exact("BELLROOT_CANDIDATE_TOUCH")
	if hud_candidate==null or touch_candidate==null:
		quit(1)
		return
	check(true,"both presentation call sites compile against exact packed dependencies")
	baseline=Baseline.new()
	live=candidate.new()
	g1=FixtureGame.new()
	g2=FixtureGame.new()
	baseline.game=g1
	live.game=g2
	for cls in Skills.KITS:
		var raw:=build_for(cls)
		for mask in [0,1,2,3,15,48,ALL,42]:
			for context in ["raw","HUD","touch"]:
				reset_calling(cls,raw,1)
				compare(mask,context,cls+" starting "+str(mask)+" "+context)
		# Both pages populated, same synchronous mutation stream with no
		# hidden persistent memoization of cached skill/weapon/gear values.
		raw.loadout=["0","1","2","3","4","5"]
		raw.ranks={"0":3,"4":2}
		raw.mods={"0":"swift"}
		raw.talents={"haste":2}
		raw.attrs={"agility":11,"might":8,"spirit":9,"vigor":2}
		raw.path=Paths.LIST[cls][0].id
		raw.path2=Paths.LIST[cls][0].then[0].id
		reset_calling(cls,raw,30)
		compare(ALL,"HUD",cls+" advanced all")
		var original:Array[Dictionary]=live.ability_snapshot()
		for p in [baseline,live]:
			p.builds[cls].ranks["0"]=5
			p.builds[cls].mods.erase("0")
			p.builds[cls].attrs.agility=16
			p.builds[cls].talents.haste=4
			p.builds[cls].loadout[1]="bow:0" if cls!="bow" else "hammer:0"
			p.builds[cls].learned.append(p.builds[cls].loadout[1])
		for g in [g1,g2]:
			g.flags.gear={"weapon":"w_staff1","armour":"a_light1","charm":"charm_1"}
			g.flags.mastery={"staff":3500}
			g.companion_cost=.08
			g.deep=true
			g.deep_progress.haste=.06
		compare(ALL,"HUD",cls+" mutation cost/haste/rank/binding")
		check(var_to_bytes(original)!=var_to_bytes(live.ability_snapshot()),cls+" change visible immediately")
		compare(15,"touch",cls+" first touch page")
		compare(48,"touch",cls+" second touch page")
		# Caller can mutate the detached row without poisoning the next cast.
		var rows:Array[Dictionary]=live.ability_snapshot()
		rows[0]["cost"]=-99
		check(var_to_bytes(baseline.ability(0))==var_to_bytes(live.ability(0)),cls+" detached result and direct cast")
		for slot in [-1,0,1,2,3,4,5,6]:
			check(var_to_bytes(baseline.ability(slot))==var_to_bytes(live.ability(slot)),cls+" direct index "+str(slot))
		for g in [g1,g2]:
			g.flags={"gear":{},"mastery":{},"murmurs":[]}
			g.companion_cost=0.0
			g.deep=false
			g.deep_progress.haste=0.0
		# Malformed legacy attrs erased by first sanitation; if first
		# selected slot is empty, the second read (not the first) reseeds.
		var malformed:=build_for(cls)
		malformed.attrs={"agility":"bad", "might":-1,"spirit":NAN}
		malformed.loadout=["","0","1","2","","3"]
		malformed.ranks={"0":2.0,"2":-1}
		malformed.mods={"0":12}
		malformed.learned=[7,"bow:0"]
		malformed.granted=[9]
		malformed.path=99
		for mask in [0,1,2,3,15,48,ALL]:
			for context in ["raw","HUD","touch"]:
				reset_calling(cls,malformed,12)
				compare(mask,context,cls+" wholly corrupt attrs "+str(mask)+" "+context)
		var other:=build_for(cls)
		other.loadout=["999999","0","1","2","",false]
		other.attrs={"spirit":3.0,"agility":-1}
		other.ranks=[]
		other.talents="unknown"
		other.mods=[]
		other.learned={}
		for mask in [0,15,48,ALL]:
			reset_calling(cls,other,12)
			compare(mask,"raw",cls+" sanitized slot/field types "+str(mask))
		# Advanced/academy level and entitlement checks are still executed
		# for each individual selected slot, not inferred from a snapshot.
		var advanced:=build_for(cls)
		advanced.loadout=["0","1","2","3",str(Skills.OuterArts.FIRST),str(Skills.AcademyArts.FIRST)]
		for level in [1, 50, Skills.LEVEL_CAP]:
			for learned in [false,true]:
				advanced.learned=[str(Skills.AcademyArts.FIRST)] if learned else []
				reset_calling(cls,advanced,level)
				compare(ALL,"raw",cls+" entitlement "+str(level)+" "+str(learned))
	# Warm caches outside timed region; same fixture, same loop count;
	# interleaved pairs, alternating order for drift, no fullscreen rendering.
	var work:=build_for("bow")
	work.loadout=["0","1","2","3","4","5"]
	work.ranks={"0":4,"1":3,"2":2,"3":1,"4":3,"5":2,"bellstaff:0":2,"hammer:1":1}
	work.talents={"haste":4,"power":3,"vigor":3}
	work.attrs={"spirit":18,"might":16,"agility":20,"vigor":9}
	work.learned=["bellstaff:0","hammer:1","windhook:3"]
	reset_calling("bow",work,40)
	for mask in [ALL,15,48]:
		var old_times:Array[int]=[]
		var new_times:Array[int]=[]
		var old_sum:=0
		var new_sum:=0
		# Consume only row count/ability cost to keep measurement overhead
		# symmetrical; correctness already checked with exact bytes above.
		for i in 20:
			old_abilities(mask)
			live.ability_snapshot(mask)
		for sample in 7:
			for variant in ([0,1] if sample%2==0 else [1,0]):
				var begin:=Time.get_ticks_usec()
				for iteration in 150:
					# Baseline consumes each ability immediately as the real
					# HUD/touch did; do not charge it an artificial result array.
					var sum:=0
					if variant==0:
						baseline.build()
						for slot in Skills.SLOT_COUNT:
							if (mask & (1 << slot)) != 0:
								sum+=int(baseline.ability(slot).get("cost",0))
						old_sum+=sum
					else:
						live.build()
						var rows:Array[Dictionary]=live.ability_snapshot(mask)
						for slot in Skills.SLOT_COUNT:
							if (mask & (1 << slot)) != 0:
								sum+=int(rows[slot].get("cost",0))
						new_sum+=sum
				var elapsed:=Time.get_ticks_usec()-begin
				if variant==0:old_times.append(elapsed)
				else:new_times.append(elapsed)
		check(old_sum==new_sum,"benchmark sums mask "+str(mask))
		old_times.sort()
		new_times.sort()
		print("ABILITY_BATCH_BENCH mask=",mask," old_us=",old_times," new_us=",new_times," reduction_pct=",100.0*(1.0-float(new_times[3])/float(old_times[3])))
	# Unit constructs Sprite3D and Label3D before _ready() parents them.
	# These fixtures deliberately never enter Main/tree, so free those
	# four unattached child objects explicitly before the players.
	for actor in [baseline,live]:
		actor.sprite.free()
		actor.plate.free()
		actor.free()
	g1.free()
	g2.free()
	print("ABILITY_BATCH ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
