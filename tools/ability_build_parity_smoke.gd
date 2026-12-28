extends SceneTree
## Compare each actual public skill read with the prior evaluation order.
const Player=preload("res://scripts/player.gd")
const Skills=preload("res://scripts/skills.gd")
const Data=preload("res://scripts/data.gd")
const Items=preload("res://scripts/items.gd")
const Paths=preload("res://scripts/paths.gd")
const Mastery=preload("res://scripts/mastery.gd")
class Deep extends RefCounted:
	var power:=0.0
	func gear_bonus(_cls:String,key:String)->float:
		return power if key in ["cost","haste"] else 0.0
class Context extends Node:
	var flags:Dictionary={"gear":{}}
	var deep_progress:=Deep.new()
	var deep_active:=false
	var chorling:=0.0
	func chorling_bonus(_key:String)->float:return chorling
	func underroot_gear_active()->bool:return deep_active
var checks:=0
var failed:=0
var actual:Node
var prior:Node
var context:Context
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=12:print("FAIL ",label)
func legacy_bonus(p:Node,key:String)->float:
	var total:float=Skills.ARMOUR[p.armour()].get(key,0.0)+Skills.WEAPONS[p.weapon()].get(key,0.0)
	if key=="power" and p.buff_time>0.0:total+=0.2
	if p.game!=null:
		total+=p.game.chorling_bonus(key)
		total+=Items.gear_bonus(p.game.flags,key)+Mastery.bonus(p.game.flags,p.weapon(),key)
		total+=Paths.bonus(p.class_id,p.build(),key)
		for need in Data.MURMUR_REWARDS:
			if p.game.flags.get("murmurs",[]).size()>=need:total+=Data.MURMUR_REWARDS[need].get(key,0.0)
	if p.game!=null and p.game.underroot_gear_active():total+=p.game.deep_progress.gear_bonus(p.class_id,key)
	return minf(total,Items.CAPS.get(key,1.0))
func legacy_scaled(p:Node,id:String)->Dictionary:
	var a:Dictionary=Skills.effective(p.class_id,p.build(),id)
	var school:=Skills.school(a)
	var mult:float=1.0+0.04*p.attr(school)
	if Skills.WEAPONS[p.weapon()].suits==school:mult+=Skills.MATCH_BONUS
	for key in ["dmg","amount"]:
		if a.has(key):a[key]*=mult if key=="dmg" or school=="spirit" else 1.0+0.04*p.attr("spirit")
	a.school=school
	a.fx_tier=2 if str(p.build().get("path2",""))!="" else (1 if str(p.build().get("path",""))!="" else 0)
	a.cost=roundi(a.cost*(1.0-legacy_bonus(p,"cost")))
	a.cd*=(1.0-legacy_bonus(p,"haste"))*(1.0-minf(0.3,0.01*p.attr("agility")))
	return a
func legacy_ability(p:Node,slot:int)->Dictionary:
	if slot<0 or slot>=Skills.SLOT_COUNT:return {}
	var id:String=p.build().loadout[slot]
	if id=="" or (Skills.index(id)>=Skills.OuterArts.FIRST and (not Skills.knows(p.build(),id) or p.level<Skills.unlock_level(id))):return {}
	return legacy_scaled(p,id)
func compare_ability(slot:int,label:String)->void:
	var want:=legacy_ability(prior,slot)
	var got:Dictionary=actual.ability(slot)
	check(got==want,label+" result")
	check(actual.builds==prior.builds,label+" repaired state")
func compare_scaled(id:String,label:String)->void:
	var want:=legacy_scaled(prior,id)
	var got:Dictionary=actual.scaled(id)
	check(got==want,label+" scaled")
	check(actual.builds==prior.builds,label+" scaled state")
func compare_bonus(key:String,label:String)->void:
	check(actual.bonus(key)==legacy_bonus(prior,key),label+" bonus")
	check(actual.builds==prior.builds,label+" bonus state")
func setup(cls:String,raw:Variant,lv:int,use_game:bool)->void:
	for p in [actual,prior]:
		p.class_id=cls;p.level=lv;p.game=context if use_game else null
		p.builds={cls:raw.duplicate(true) if raw is Dictionary or raw is Array else raw}
		p.buff_time=2.0 if lv>42 else 0.0
func _run()->void:
	actual=Player.new();prior=Player.new();context=Context.new()
	var rng:=RandomNumberGenerator.new();rng.seed=1201
	for cls in Skills.KITS:
		var ids:Array=[]
		for i in Skills.AcademyArts.END_INDEX:
			var own:=str(i)
			if not Skills.base(cls,own).is_empty():ids.append(own)
			for other in Skills.KITS:
				if other!=cls and Player._valid_saved_slot(other+":"+own) and not Skills.base(cls,other+":"+own).is_empty():ids.append(other+":"+own)
		for id in ids:
			for live in [false,true]:
				var b:=Skills.blank()
				b.attrs={"might":rng.randi_range(0,24),"spirit":rng.randi_range(0,24),"agility":rng.randi_range(0,24),"vigor":rng.randi_range(0,24)}
				b.ranks[id]=rng.randi_range(0,4)
				var choices:Array=Skills.KIND_MODS.get(Skills.base(cls,id).kind,[])
				if not choices.is_empty():b.mods[id]=choices[rng.randi_range(0,choices.size()-1)]
				b.talents={"haste":2,"measured_breath":1,"field_aid":2,"wide_pressure":1}
				b.path=Paths.LIST[cls][0].id;b.path2=Paths.LIST[cls][0].then[0].id
				b.learned=[id];b.granted=[id];b.loadout[0]=id
				context.flags={"gear": {"weapon":"w_%s0"%Skills.KITS[cls].weapon,"armour":"a_%s0"%Skills.KITS[cls].armour},"mastery":{},"murmurs":[1,2,3,4,5]}
				context.chorling=.02;context.deep_active=live;context.deep_progress.power=.03
				setup(cls,b,100,live)
				compare_ability(0,cls+":"+id+" live="+str(live))
				compare_scaled(id,cls+":"+id)
				for p in [actual,prior]:
					p.builds[cls].ranks[id]=4
					p.builds[cls].attrs.spirit=37
					p.builds[cls].path2=""
				context.chorling=.06;context.deep_progress.power=.015
				context.flags.gear.charm="charm_1"
				context.flags.gear.weapon="w_%s2"%Skills.KITS[cls].weapon
				context.flags.gear.armour="a_%s2"%Skills.KITS[cls].armour
				compare_ability(0,"same frame rank/attr/path/context mutation "+id)
				# Fresh dictionary every call (a mutated returned ability never poisons later).
				var res:Dictionary=actual.ability(0)
				res.cost=-99999
				compare_ability(0,"returned output mutation "+id)
		# Hostile shape and non-idempotent all-invalid attr repairs. Test each
		# public read independently, before a level/slot mutation can heal it.
		for raw in [null,{},[],{"attrs":{"spirit":"wrong","vigor":-2},"loadout":["0","1","2","3","",""]},{"attrs":{"spirit":-1},"loadout":["", "1","2","3","",""]},{"attrs":{"might":-1},"loadout":[str(Skills.AcademyArts.FIRST),"1","2","3","",""]},{"attrs":{"might":1e20,"spirit":3.0},"loadout":["0","bogus",3],"learned":["0",2],"granted":[null,"0"],"mods":8,"ranks":{"x":-1},"talents":{"haste":2.0},"path":[],"path2":9},{"attrs":{},"loadout":[]}]:
			for slot in [-1,0,1,5,6]:
				setup(cls,raw,1,true)
				compare_ability(slot,"hostile "+str(raw)+" slot "+str(slot))
			setup(cls,raw,1,true);compare_scaled("0","hostile direct")
			for live in [false,true]:
				setup(cls,raw,50,live);compare_bonus("cost","hostile direct bonus")
				setup(cls,raw,50,live);compare_bonus("power","direct buff")
				setup(cls,raw,50,live);compare_bonus("haste","direct haste")
		# Academy and frontier slot availability changes on the next call.
		for i in range(Skills.OuterArts.FIRST,Skills.AcademyArts.END_INDEX):
			var id:=str(i)
			var b:=Skills.blank();b.loadout[0]=id
			setup(cls,b,1,true);compare_ability(0,"locked low "+id)
			for p in [actual,prior]:p.level=100
			compare_ability(0,"high unknown "+id)
			for p in [actual,prior]:p.builds[cls].learned.append(id)
			compare_ability(0,"learned now "+id)
		actual.game=null;prior.game=null
	# Same-frame gear/class changes and distinct empty-vs-needed build repair.
	for p in [actual,prior]:p.game=context
	for cls in Skills.KITS:
		for p in [actual,prior]:p.class_id=cls
		context.flags.gear={"weapon":"w_%s0"%Skills.KITS[cls].weapon,"armour":"a_%s0"%Skills.KITS[cls].armour}
		compare_ability(0,"class then gear "+cls)
	actual.free();prior.free();context.free()
	print("ABILITY_BUILD_PARITY_SUMMARY checks=%d failures=%d"%[checks,failed])
	quit(0 if failed==0 else 1)
