extends "res://tools/cloudgrove_earned_regent_route.gd"
## Test-only Bellstaff-specific arena control. Keep caster close enough to use
## the real resonance aura and avoid pulling enemies outside their 13m leash.
func arena_fight(foe:Node)->bool:
	if calling!="bellstaff":return await super.arena_fight(foe)
	var until:=mini(deadline,Time.get_ticks_msec()+100000)
	var centre:Vector3=g.dungeon.centre()
	var observed:float=foe.hp
	var last_progress:=Time.get_ticks_msec()
	var last_log:=0
	var warning_started:=false
	while g.player.alive and is_instance_valid(foe) and foe.alive and Time.get_ticks_msec()<until:
		var p:Vector3=g.player.global_position;var d:Vector3=foe.global_position-p
		var step:=Vector3.ZERO
		# Short-range caster positioning brings the normal resonance bell into
		# play, rather than fighting at the far edge of the arena.
		var preferred:=2.4
		var frost_warning:bool=foe.kind=="rimewarden" and foe.winding>0.0
		if d.length()>preferred+.4:step=d.normalized()
		elif d.length()<preferred-.5:step=-d.normalized()
		if frost_warning and d.length()<5.15:step=-d.normalized() if d.length()>.1 else Vector3.RIGHT
		var hazard:String=g.dungeon.encounter.get("hazard","")
		if g.dungeon.hazard_phase==Dungeon.HAZARD_WARNING and hazard!="" and Encounters.contains(hazard,g.dungeon.hazard_origin,p):
			var best:=INF
			for i in range(16):
				var direction:=Vector3.RIGHT.rotated(Vector3.UP,TAU*float(i)/16.0)
				var target:=p+direction*3.5
				if absf(target.x-centre.x)>9.0 or absf(target.z-centre.z)>7.0 or Encounters.contains(hazard,g.dungeon.hazard_origin,target):continue
				var score:=target.distance_to(foe.global_position)
				if score<best:best=score;step=direction
		# Avoid pulling the foe from its home; give it a nearer approach.
		if (p+step*1.2).distance_to(foe.home)>10.7:step=(foe.home-p).normalized()
		if absf(p.x-centre.x+step.x)>9.0:step.x=0
		if absf(p.z-centre.z+step.z)>7.0:step.z=0
		if foe.hp<observed-.01:last_progress=Time.get_ticks_msec()
		elif foe.hp>observed+.01 and Time.get_ticks_msec()-last_log>500:
			print("BELLSTAFF_FOE_HEAL kind=",foe.kind," hp=",foe.hp," previous=",observed," home_dist=",foe.global_position.distance_to(foe.home));last_log=Time.get_ticks_msec()
		observed=foe.hp
		if not frost_warning and Time.get_ticks_msec()-last_progress>5000:
			print("BELLSTAFF_REPLAN kind=",foe.kind," hp=",foe.hp," foe=",foe.global_position," home=",foe.home," player=",p," range=",d.length())
			# Ordinary collision-checked re-approach only.
			await navigate(foe.global_position,2.3)
			last_progress=Time.get_ticks_msec()
			continue
		combat_tick(foe,not frost_warning)
		if g.player.mana<g.player.max_mana*.20 and Items.count(g.flags,"potion_blue")>0:g.town.use("potion_blue")
		g.player.touch_input=Vector2(step.x,step.z)
		await physics_frame
	stop()
	if is_instance_valid(foe) and foe.alive:print("BELLSTAFF_BLOCKED kind=",foe.kind," hp=",foe.hp," home=",foe.home," foe=",foe.global_position," hero=",g.player.global_position)
	return g.player.alive and (not is_instance_valid(foe) or not foe.alive)
