extends RefCounted
## Deterministic, session-only combat slice. No real inventory, save or network.
const SPECS:={"sporeling":{"hp":24,"range":1.9,"damage":9,"windup":.9,"cool":1.5,"loot":"glowcap"},"root_crawler":{"hp":36,"range":2.5,"damage":13,"windup":.7,"cool":1.7,"loot":"damp_bark"},"lantern_moth":{"hp":30,"range":3.2,"damage":10,"windup":1.1,"cool":1.4,"loot":"lantern_resin"},"rootglass_warden":{"hp":96,"range":3.5,"damage":18,"windup":1.2,"cool":1.8,"loot":"rootglass"}}
const FIELD_IDS:=["sporeling","root_crawler","lantern_moth"]
var stage:="field"
var hp:=100
var player:=Vector2(-7,0)
var foes:Dictionary={}
var rewards:Dictionary={}
var claimed:Dictionary={}
var cooldown:=0.0
var defeated:=false
var victory:=false
var time:=0.0
var revision:=0
func _init()->void:reset()

func _spawn(id:String,at:Vector2)->void:
	var spec:Dictionary=SPECS[id]
	foes[id]={"hp":spec.hp,"pos":at,"mode":"rest","timer":.5,"aim":at,"phase":1}
func reset()->void:
	stage="field"
	hp=100
	player=Vector2(-7,0)
	foes.clear()
	rewards.clear()
	claimed.clear()
	cooldown=0
	defeated=false
	victory=false
	time=0
	revision+=1
	for i in FIELD_IDS.size():_spawn(FIELD_IDS[i],Vector2(-2+i*4,0))

func phase_for(id:String)->int:
	if id!="rootglass_warden":return 1
	var health:int=foes[id].hp
	return 3 if health<=32 else 2 if health<=64 else 1

func walk(direction:Vector2,dt:float)->void:
	if defeated or victory or not direction.is_finite() or not is_finite(dt):return
	player+=direction.limit_length(1.0)*4.5*clampf(dt,0,.1)
	player=player.clamp(Vector2(-8,-5),Vector2(8,5))

func step(dt:float)->void:
	if defeated or victory or not is_finite(dt) or dt<=0:return
	dt=minf(dt,.1)
	time+=dt
	cooldown=maxf(0,cooldown-dt)
	for id in foes:
		var row:Dictionary=foes[id]
		if row.hp<=0:continue
		var spec:Dictionary=SPECS[id]
		row.phase=phase_for(id)
		row.timer=maxf(0,row.timer-dt)
		if row.mode=="windup":
			if row.timer<=0:
				var radius:float=1.15+float(row.phase-1)*.35
				if player.distance_to(row.aim)<=radius:hp=maxi(0,hp-int(spec.damage)-2*(row.phase-1))
				row.mode="recovery"
				row.timer=spec.cool
		elif row.mode=="recovery":
			if row.timer<=0:row.mode="rest"
		else:
			var delta:Vector2=player-row.pos
			if delta.length()<=float(spec.range) and row.timer<=0:
				row.mode="windup"
				row.aim=player
				row.timer=maxf(.6,float(spec.windup)-.1*(row.phase-1))
			elif delta.length()>float(spec.range):
				row.pos+=delta.normalized()*minf(delta.length()-float(spec.range),dt*(1.0+.18*(row.phase-1)))
		if hp==0:
			defeated=true
			return

func attack(id:String,expected_revision:int)->bool:
	if defeated or victory or expected_revision!=revision or cooldown>0 or not foes.has(id):return false
	var row:Dictionary=foes[id]
	if row.hp<=0 or player.distance_to(row.pos)>2.35:return false
	row.hp=maxi(0,row.hp-12)
	cooldown=.45
	if row.hp==0:
		row.mode="dead"
		if not claimed.has(id):
			claimed[id]=true
			var item:String=SPECS[id].loot
			rewards[item]=int(rewards.get(item,0))+1
		if stage=="vault":victory=true
	return true

func nearest()->String:
	var best:=""
	var distance:=2.35
	for id in foes:
		var row:Dictionary=foes[id]
		var dist:float=player.distance_to(row.pos)
		if row.hp>0 and dist<=distance:
			distance=dist
			best=id
	return best
func field_complete()->bool:
	return stage=="field" and FIELD_IDS.all(func(id):return foes.has(id) and foes[id].hp==0)
func enter_vault(expected_revision:int)->bool:
	if defeated or expected_revision!=revision or not field_complete() or player.distance_to(Vector2(7,0))>1.5:return false
	stage="vault"
	foes.clear()
	player=Vector2(-7,0)
	cooldown=0
	revision+=1
	_spawn("rootglass_warden",Vector2(1,0))
	return true
