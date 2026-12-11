extends SceneTree
const Encounter=preload("res://scripts/underroot/encounter.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	var e:=Encounter.new()
	check("initial field",e.stage=="field" and e.foes.size()==3 and e.hp==100)
	check("vault locked",not e.enter_vault(e.revision))
	check("remote attack denied",not e.attack("sporeling",e.revision))
	e.player=Vector2(-2,0)
	check("stale denied",not e.attack("sporeling",e.revision-1))
	check("unknown denied",not e.attack("bogus",e.revision))
	e.step(.1)
	for i in 5:e.step(.1)
	check("telegraph generated",e.foes.sporeling.mode=="windup")
	var aim:Vector2=e.foes.sporeling.aim
	e.player=aim+Vector2(0,3)
	for i in 12:e.step(.1)
	check("dodge damage avoided",e.hp==100)
	e.reset()
	e.player=Vector2(-2,0)
	for i in 17:e.step(.1)
	check("standing in warning takes damage",e.hp<100 and e.hp>0)
	e.reset()
	e.player=Vector2(-2,0)
	check("real cooldown hit",e.attack("sporeling",e.revision))
	for i in 4:e.step(.1)
	check("real cooldown still locked",not e.attack("sporeling",e.revision))
	e.step(.1)
	check("real cooldown expires",e.attack("sporeling",e.revision))
	e.reset()
	var previous:=e.player
	e.walk(Vector2(INF,0),.1)
	e.walk(Vector2.ONE,NAN)
	check("bad movement rejected",e.player==previous)
	var prev_time:=e.time
	e.step(NAN)
	e.step(-3)
	check("bad time rejected",e.time==prev_time)
	for cycle in 12:
		e.reset()
		for id in Encounter.FIELD_IDS:
			e.player=e.foes[id].pos
			var max_hits:=int(ceil(float(e.foes[id].hp)/12.0))
			for i in max_hits:
				e.cooldown=0
				check("hit "+id,e.attack(id,e.revision))
				check("cooldown enforced",not e.attack(id,e.revision))
			e.cooldown=0
			check("dead target denied",not e.attack(id,e.revision))
			check("one reward "+id,e.rewards[Encounter.SPECS[id].loot]==1)
		check("all field done",e.field_complete())
		e.player=Vector2(-7,0)
		check("remote vault denied",not e.enter_vault(e.revision))
		e.player=Vector2(7,0)
		var old:=e.revision
		check("stale vault denied",not e.enter_vault(old-1))
		check("vault entry",e.enter_vault(old) and e.stage=="vault")
		check("repeat vault denied",not e.enter_vault(e.revision))
		e.player=e.foes.rootglass_warden.pos
		for i in 8:
			e.cooldown=0
			check("boss hit",e.attack("rootglass_warden",e.revision))
			var expected:=1 if i<2 else 2 if i<5 else 3
			check("boss phase",e.phase_for("rootglass_warden")==expected)
		check("victory",e.victory and e.rewards.rootglass==1)
		check("no duplicate boss reward",not e.attack("rootglass_warden",e.revision) and e.rewards.rootglass==1)
		e.reset()
		check("reset clears temporary loot",e.rewards.is_empty() and e.claimed.is_empty() and e.hp==100 and not e.victory)
	e.reset()
	e.player=Vector2(-2,0)
	for i in 1600:
		e.player=e.foes.sporeling.pos
		e.step(.1)
	check("wipe",e.defeated and e.hp==0 and not e.attack("sporeling",e.revision))
	e.reset()
	check("wipe recovery",not e.defeated and e.hp==100)
	print("UNDERROOT_ENCOUNTER: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
