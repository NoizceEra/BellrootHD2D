extends Node3D
const Weather := preload("res://scripts/weather.gd")
## Spell resolution and visual effects.

const Data := preload("res://scripts/data.gd")
const PixelFX := preload("res://scripts/pixelfx.gd")
const CallingVFX := preload("res://scripts/calling_vfx.gd")
const CombatReactions := preload("res://scripts/combat_reactions.gd")
const Lite := preload("res://scripts/lite.gd")
const SquallFX := preload("res://scripts/squall_fx.gd")
const BLAST_INTERVAL := 0.5
const Motion=preload("res://scripts/combat_motion.gd")
const Cue=preload("res://scripts/combat_cue.gd")
const Trail=preload("res://scripts/combat_trail.gd")

func weapon_trail(a:Vector3,b:Vector3,c:Color,kind:String)->void:
	Trail.spawn(self,a,b,c,kind,Lite.on(),reduced())

# Non-flickering text on existing, authoritative warning footprints.
func warning_text(parent:Node3D,at:Vector3,label:String,duration:float)->Label3D:
	var warning:=Label3D.new()
	warning.text=label
	warning.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	warning.font_size=36
	warning.outline_size=9
	warning.pixel_size=.009
	warning.modulate=Color.WHITE
	parent.add_child(warning)
	warning.global_position=at+Vector3.UP*1.7
	_expire(warning,duration)
	return warning

func reduced()->bool:
	return is_instance_valid(game) and bool(game.options.get("reduced_motion",false))

func motion_cue(caster:Node3D,a:Dictionary,at:Vector3,phase:String,reach:=.9,dir:=Vector3.ZERO)->void:
	if not is_instance_valid(caster):return
	var p:Dictionary=Motion.profile(str(caster.get("class_id")),a)
	Cue.spawn(self,p,at,dir,phase,reach,Lite.on(),reduced())

## pixelfx sprite-sheet effects per element (art/vfx). The first sheet that exists wins.
const SKILL_FX := {
	"fire": ["fire/fireball", "fire/flame-pillar", "fire/fire-ring"],
	"ice": ["ice/frost-nova", "ice/ice-spikes", "ice/snowflake-burst"],
	"lightning": ["lightning/thunderclap", "lightning/chain-lightning", "lightning/zap-hit"],
	"steel": ["impacts/hit-spark", "melee/sword-slash", "nature/quake"],
	"wind": ["nature/tornado", "nature/leaf-storm"],
	"earth": ["nature/quake", "nature/earth-spike"],
	"holy": ["holy/smite", "holy/sunburst", "holy/feather-burst"],
	"none": ["arcane/mana-burst", "arcane/arcane-orb"],
}

var game: Node

## One billboarded pixelfx sheet per cast. Silent when the sheet set is missing.
func skill_fx(caster: Node3D, a: Dictionary, foe: Node3D, impact_at:=Vector3.INF) -> void:
	if not is_instance_valid(caster) or a.get("vfx", "") in ["squall", "stillwinter"]:
		return
	var kind: String = a.get("kind", "")
	var element: String = a.get("element", caster.element)
	# Mobile stability: avoid uploading large animated combat atlases.
	# This is visual-only; damage, timing, targets and combat resolution are unchanged.
	if Lite.on() or reduced():
		var at: Vector3=caster.global_position+Vector3(0,.2,0)
		if impact_at.is_finite():at=impact_at+Vector3(0,.2,0)
		elif is_instance_valid(foe) and kind in ["bolt","chain","strike","charge"]:
			at=foe.global_position+Vector3(0,.2,0)
		mobile_skill_flash(at,Data.COLORS.get(element,Color.WHITE))
		return
	var cls: String = str(a.get("visual_origin",caster.get("class_id")))
	var tier: int = int(a.get("fx_tier", 0))
	var id: String = CallingVFX.resolved(cls, tier, kind)
	if id.is_empty():
		match kind:
			"heal", "party_heal":
				id = PixelFX.pick(["holy/heal/heal", "holy/heal-aoe"])
			"shield", "party_shield":
				id = PixelFX.pick(["holy/divine-shield", "holy/blessing"])
			"resonance":
				id = PixelFX.pick(["holy/blessing", "holy/halo"])
			_:
				id = PixelFX.pick(SKILL_FX.get(element, []))
	if id.is_empty():
		return
	var at: Vector3 = caster.global_position + Vector3(0, 0.2, 0)
	if impact_at.is_finite():at=impact_at+Vector3(0,.2,0)
	elif is_instance_valid(foe) and kind in ["bolt","chain","strike","charge"]:
		at = foe.global_position + Vector3(0, 0.2, 0)
	var h: float = CallingVFX.height(tier, Lite.on())
	var fx := PixelFX.spawn(self, id, at, {"height": h, "additive": true})
	if fx != null:
		fx.auto_free()
	# Layered, lightweight secondary sprites: distinctive tier and skill type.
	if not Lite.on() and tier >= 1:
		var accent: String = CallingVFX.accent(cls, tier, kind)
		if not accent.is_empty() and accent != id:
			var second := PixelFX.spawn(self, accent, at + Vector3(0, 0.16, 0), {"height": h * 0.68, "additive": true, "alpha": 0.70})
			if second != null:
				second.auto_free()

const MOBILE_FLASH_CAP:=8
var mobile_flash_mesh: TorusMesh
func mobile_skill_flash(at:Vector3,c:Color)->void:
	var active:=0
	for node in get_tree().get_nodes_in_group("mobile_skill_flash"):
		if not node.is_queued_for_deletion():
			active+=1
	if active>=MOBILE_FLASH_CAP:
		return
	if mobile_flash_mesh==null:
		mobile_flash_mesh=TorusMesh.new()
		mobile_flash_mesh.inner_radius=.72
		mobile_flash_mesh.outer_radius=1.0
		mobile_flash_mesh.rings=12
		mobile_flash_mesh.ring_segments=8
	var m:=glow(c,1.0)
	var node:=_mi(mobile_flash_mesh,at+Vector3(0,.05,0),m)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group("mobile_skill_flash")
	if reduced():
		node.scale=Vector3(1.0,.15,1.0)
		_expire(node,.28)
		return
	node.scale=Vector3(.2,.15,.2)
	var tw:=node.create_tween()
	tw.tween_property(node,"scale",Vector3(1.35,.15,1.35),.28)
	tw.tween_callback(node.queue_free)

func glow(c: Color, energy := 2.5, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c, alpha)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _mi(mesh: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)
	mi.global_position = at
	return mi

func _expire(node: Node, t: float) -> void:
	var tw := node.create_tween()
	tw.tween_interval(t)
	tw.tween_callback(node.queue_free)

func light_flash(at: Vector3, c: Color, energy := 4.0, t := 0.25) -> void:
	if Lite.on() or reduced():
		return
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = 6.0
	add_child(l)
	l.global_position = at
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, t)
	tw.tween_callback(l.queue_free)

const BURST_CAP_LITE:=10
const BURST_CAP_FULL:=28
func burst(at: Vector3, c: Color, count := 24, spread := 2.5) -> void:
	if reduced():return
	var active:=0
	for node in get_tree().get_nodes_in_group("bellroot_impact_burst"):
		if not node.is_queued_for_deletion():
			active+=1
	if active>=(BURST_CAP_LITE if Lite.on() else BURST_CAP_FULL):
		return
	# Decorative-only particle budget: keep impact readability on mobile WebGL.
	count = mini(count, 9 if Lite.on() else 30)
	var p := CPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # fx never cast (wave 37)
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 0.09
	box.material = glow(c, 3.0)
	p.mesh = box
	p.amount = count
	p.lifetime = 0.55
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = spread * 0.5
	p.initial_velocity_max = spread
	p.gravity = Vector3(0, -5, 0)
	add_child(p)
	p.add_to_group("bellroot_impact_burst")
	p.global_position = at
	p.emitting = true
	_expire(p, 1.0)

func ring(at: Vector3, radius: float, c: Color, t := 0.45) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.0
	torus.rings = 24
	torus.ring_segments = 6
	var r := _mi(torus, at + Vector3(0, 0.12, 0), glow(c, 3.0))
	if reduced():
		r.scale=Vector3(radius,.3,radius)
		_expire(r,t)
		return
	r.scale = Vector3(0.2, 0.3, 0.2)
	var tw := r.create_tween()
	tw.tween_property(r, "scale", Vector3(radius, 0.3, radius), t)
	tw.tween_callback(r.queue_free)

func marker(at: Vector3, radius: float, c: Color, t: float) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = 0.03
	disc.radial_segments = 24
	_expire(_mi(disc, at + Vector3(0, 0.08, 0), glow(c, 1.0, 0.35)), t)

func zap(a: Vector3, b: Vector3, c: Color) -> void:
	var prev := a
	for i in range(1, 7):
		var nxt := a.lerp(b, i / 6.0)
		if i < 6 and not reduced():
			nxt += Vector3(randf_range(-0.25, 0.25), randf_range(-0.25, 0.25), randf_range(-0.25, 0.25))
		var seg := BoxMesh.new()
		seg.size = Vector3(0.06, 0.06, maxf(0.01, prev.distance_to(nxt)))
		var mi := _mi(seg, (prev + nxt) / 2.0, glow(c, 5.0))
		if prev.distance_to(nxt) > 0.02:
			mi.look_at(nxt, Vector3.RIGHT if absf((nxt - prev).normalized().y) > 0.98 else Vector3.UP)
		_expire(mi, 0.14)
		prev = nxt
	light_flash(b, c, 4.0, 0.2)

func slash(at: Vector3, dir: Vector3, c: Color) -> void:
	# Lite mode uses fewer transient meshes and keeps the slash silhouette readable.
	var segments := 4 if Lite.on() else 7
	for i in segments:
		var ang := (float(i) - float(segments - 1) * 0.5) * (1.68 / float(segments - 1))
		var box := BoxMesh.new()
		box.size = Vector3(0.14, 0.07, 0.14)
		_expire(_mi(box, at + dir.rotated(Vector3.UP, ang) * 1.1, glow(c, 4.0)), 0.08 + i * 0.018)

func _arrow(from: Vector3, to: Vector3, c: Color) -> MeshInstance3D:
	var shaft := BoxMesh.new()
	shaft.size = Vector3(0.06, 0.06, 0.7)
	var mi := _mi(shaft, from, glow(c, 2.0))
	if from.distance_to(to) > 0.1:
		mi.look_at(to, Vector3.RIGHT if absf((to - from).normalized().y) > 0.98 else Vector3.UP)
	return mi

func foes_in(at: Vector3, radius: float) -> Array:
	return game.enemies.filter(func(e): return e.alive and Vector2(e.global_position.x - at.x, e.global_position.z - at.z).length() <= radius + (e.sprite_scale - 1.0) * 0.4)

func _hit(caster: Node, foe: Node, a: Dictionary, k: float) -> void:
	if not is_instance_valid(caster) or not is_instance_valid(foe) or not foe.alive:
		return
	var amount: float = a.dmg * k
	var reaction: Dictionary = CombatReactions.resolve(foe.statuses, a)
	amount *= float(reaction.mult)
	if caster == game.player:
		if caster.talent("execute") > 0 and foe.hp < foe.max_hp * 0.3:
			amount *= 1.4
		if a.get("school", "") == "might":
			caster.chimes = mini(5, caster.chimes + 1)
		if randf() < 0.08 * caster.talent("precision") + 0.01 * caster.attr("agility") + caster.bonus("crit"):
			amount *= 1.75
			game.float_text(foe.global_position + Vector3(0, 2.0, 0), "CRIT", Color("ffd84a"), 1.3)
			# Single short-lived golden outline improves critical readability.
			# Use the same inexpensive mesh on desktop and Lite; no new lights.
			ring(foe.global_position, 0.75, Color("ffd84a"), 0.22)
	var dealt: float = foe.take_damage(amount, a.get("element", caster.element), caster)
	if a.get("mod", "") == "leech" and caster.alive:
		caster.heal(dealt * 0.35)
	var impact_sound: String = CallingVFX.impact_sound(str(a.get("element", caster.element)), str(a.get("kind", "")))
	game.sfx.play(str(reaction.name).to_lower() if reaction.name in ["STEAMVEIL","CINDERWIND"] else impact_sound)
	var push: Vector3 = foe.global_position - caster.global_position
	push.y = 0
	if foe.alive and foe.sprite_scale < 1.3 and foe.can_process():
		foe.move_and_collide(push.normalized() * 0.18)
	if not foe.alive:
		return
	for cleared in reaction.clear:
		foe.statuses.erase(cleared)
	if not str(reaction.status).is_empty():
		foe.apply_status(str(reaction.status), float(reaction.duration))
		game.float_text(foe.global_position + Vector3(0, 2.4, 0), str(reaction.name), Color("d5f2ff"), 1.15)
	elif str(reaction.name) != "":
		game.float_text(foe.global_position + Vector3(0, 2.4, 0), str(reaction.name), Color("f4de8e"), 1.05)
	if a.has("status"):
		foe.apply_status(a.status, a.dur)

## Casts ability `a` from `caster`. `foe` may be null for self-centred spells.
func cast(caster: Node3D, a: Dictionary, foe: Node3D, strength := 1.0) -> void:
	var element: String = a.get("element", caster.element)
	var c: Color = Data.COLORS[element]
	var k: float = strength * caster.power()
	if caster == game.player and caster.chimes > 0 and a.kind in ["heal", "party_heal", "shield", "party_shield"]:
		k *= 1.0 + 0.1 * caster.chimes
		game.float_text(caster.global_position + Vector3(0, 2.1, 0), "CHIMES x%d" % caster.chimes, Color("ffe9a8"), 1.2)
		caster.chimes = 0
	if caster == game.player and caster.charged and a.has("dmg"):
		caster.charged = false
		k *= 2.0
		burst(caster.global_position + Vector3(0, 1, 0), c, 40, 4.0)
	var from := caster.global_position + Vector3(0, 0.9, 0)
	var arrow: bool = a.get("style", "") == "arrow"
	var motion:Dictionary=Motion.profile(str(caster.get("class_id")),a)
	motion_cue(caster,a,caster.global_position,"cast",.9,caster.facing_vector())
	if not Lite.on() and not reduced() and int(a.get("fx_tier", 0)) > 0:
		var cast_id: String = CallingVFX.cast_accent(str(motion.owner), int(a.get("fx_tier", 0)))
		if not cast_id.is_empty():
			var windup := PixelFX.spawn(self, cast_id, from, {"height": 1.3, "additive": true, "alpha": 0.65})
			if windup != null:
				windup.auto_free()
	if caster.has_method("begin_combat_pose"):caster.begin_combat_pose(str(a.kind),float(motion.pose_time))
	else:caster.attack_pose=.36
	game.sfx.play(CallingVFX.cast_sound(str(caster.get("class_id")), element, str(a.kind), arrow))
	match a.kind:
		"bolt":
			var dest := foe.global_position + Vector3(0, 0.6, 0)
			var orb: MeshInstance3D
			if arrow:
				orb = _arrow(from, dest, c)
			else:
				var s := SphereMesh.new()
				s.radius = 0.17
				s.height = 0.34
				s.radial_segments = 12
				s.rings = 6
				orb = _mi(s, from, glow(c, 4.0))
				if not Lite.on() and not reduced():
					var light := OmniLight3D.new()
					light.light_color = c
					light.omni_range = 3.0
					orb.add_child(light)
			var source_ref: WeakRef = weakref(caster)
			var target_ref: WeakRef = weakref(foe)
			var tw := orb.create_tween()
			tw.tween_property(orb, "global_position", dest, from.distance_to(dest) / (24.0 if arrow else 16.0))
			tw.tween_callback(func():
				var source: Node = source_ref.get_ref()
				var target: Node = target_ref.get_ref()
				burst(dest, c, 14)
				_hit(source, target, a, k)
				if is_instance_valid(source):
					motion_cue(source,a,dest-Vector3.UP*.6,"impact",.95)
					skill_fx(source,a,target,dest-Vector3.UP*.6)
				if a.get("mod", "") == "splinter":
					var extra := foes_in(dest, 4.0).filter(func(e): return e != target)
					for e in extra.slice(0, 2):
						zap(dest, e.global_position + Vector3(0, 0.6, 0), c)
						_hit(source, e, a, k * 0.5)
				orb.queue_free())
		"strike":
			var dir := (foe.global_position - caster.global_position).normalized()
			slash(from, dir, c)
			weapon_trail(from-dir*.35,from+dir*1.4,c,"strike")
			burst(foe.global_position + Vector3(0, 0.7, 0), c, 12)
			for e in _melee_targets(foe, a):
				_hit(caster, e, a, k)
		"charge":
			var to := foe.global_position - caster.global_position
			to.y = 0
			burst(from, c, 20)
			caster.move_and_collide(to.normalized() * maxf(0.0, to.length() - 1.0))
			weapon_trail(from,caster.global_position+Vector3.UP*.9,c,"charge")
			ring(foe.global_position, 1.4, c, 0.3)
			for e in _melee_targets(foe, a):
				_hit(caster, e, a, k)
		"nova":
			ring(caster.global_position, a.radius, c)
			burst(from, c, 50, 4.5)
			light_flash(from, c, 5.0, 0.4)
			game.shake(0.12)
			for e in foes_in(caster.global_position, a.radius):
				_hit(caster, e, a, k)
		"blast":
			var at := foe.global_position
			var ticks: int = a.get("ticks", 1)
			var storm: Node3D = null
			var is_winter_field: bool = a.get("vfx", "") in ["squall", "stillwinter"]
			if is_winter_field and not reduced():
				storm = SquallFX.spawn(self, at, a.radius, a.delay, ticks, BLAST_INTERVAL, a.get("vfx", "") == "stillwinter")
			else:
				marker(at, a.radius, c, a.delay + ticks * BLAST_INTERVAL)
			if not arrow and element == "steel":
				var s := SphereMesh.new()
				s.radius = 0.6
				s.height = 1.2
				s.radial_segments = 8
				s.rings = 4
				var rock := _mi(s, at + Vector3(-2, 7, 0), glow(c, 0.8))
				var tw := rock.create_tween()
				tw.tween_property(rock, "global_position", at + Vector3(0, 0.4, 0), a.delay).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
				tw.tween_callback(rock.queue_free)
			var source_ref: WeakRef = weakref(caster)
			var seq := create_tween()
			seq.tween_interval(a.delay)
			for i in ticks:
				seq.tween_callback(func():
					var source: Node = source_ref.get_ref()
					if source == null:
						return
					motion_cue(source,a,at,"impact",minf(a.radius,2.4))
					if is_winter_field:
						# Main owns the sustained Squall/Stillwinter blizzard system.
						if is_instance_valid(storm):
							storm.hit_wave()
						game.sfx.play("arrow" if arrow else CallingVFX.impact_sound(element, "blast"))
					else:
						burst(at + Vector3(0, 0.4, 0), c, 30, 4.0)
						ring(at, a.radius, c, 0.3)
						light_flash(at + Vector3(0, 1, 0), c, 5.0, 0.35)
						game.sfx.play("arrow" if arrow else CallingVFX.impact_sound(element, "blast"))
						# Non-winter elemental fields keep the added lightweight wave VFX.
						if not Lite.on() and not reduced():
							var field_id: String = CallingVFX.resolved(str(a.get("visual_origin",source.get("class_id"))), int(a.get("fx_tier", 0)), "blast")
							if not field_id.is_empty():
								var field := PixelFX.spawn(self, field_id, at, {"height": minf(a.radius * 1.5, 7.0), "alpha": 0.65, "additive": true})
								if field != null:
									field.auto_free()
						game.shake(0.18)

					if arrow:
						for n in (3 if Lite.on() or reduced() else 9):
							var spot := at + Vector3(randf_range(-a.radius, a.radius) * 0.7, 0.2, randf_range(-a.radius, a.radius) * 0.7)
							var shaft := _arrow(spot + Vector3(-1, 4, 0), spot, c)
							var fall := shaft.create_tween()
							fall.tween_property(shaft, "global_position", spot, 0.18)
							fall.tween_callback(shaft.queue_free)
					elif element == "lightning":
						zap(at + Vector3(0, 7, 0), at, c)
					elif element == "ice" and not is_winter_field:
						burst(at + Vector3(0, 2.5, 0), Color.WHITE, 30, 3.0)
					for e in foes_in(at, a.radius):
						_hit(source, e, a, k))
				seq.tween_interval(BLAST_INTERVAL)
		"chain":
			var hit: Array = []
			var cur: Node3D = foe
			var src := from
			while cur != null and hit.size() < a.jumps:
				var pos := cur.global_position + Vector3(0, 0.6, 0)
				if arrow:
					_expire(_arrow((src + pos) / 2.0, pos, c), 0.2)
				zap(src, pos, c)
				hit.append(cur)
				_hit(caster, cur, a, k * pow(0.8, hit.size() - 1))
				motion_cue(caster,a,pos-Vector3.UP*.6,"impact",.8)
				src = pos
				var nxt: Node3D = null
				for e in foes_in(pos, 5.0):
					if not e in hit and (nxt == null or pos.distance_to(e.global_position) < pos.distance_to(nxt.global_position)):
						nxt = e
				cur = nxt
		"heal":
			var who: Node3D = caster
			if (element == "holy" or caster != game.player) and game.most_wounded() != null:
				who = game.most_wounded()
			_heal(who, a.amount * k)
			motion_cue(caster,a,who.global_position,"impact",1.0)
		"party_heal":
			ring(caster.global_position, 4.0, c)
			for f in game.frogs():
				if not f.alive and f != game.player:
					f.revive(0.3)
				_heal(f, a.amount * k)
				motion_cue(caster,a,f.global_position,"impact",1.0)
		"ward":
			# Reed Wall: shield the friend the heal logic would pick.
			var warded: Node3D = game.most_wounded() if game.most_wounded() != null else caster
			warded.shield = maxf(warded.shield, a.amount * k)
			ring(warded.global_position, 1.2, c)
			burst(warded.global_position + Vector3(0, 0.9, 0), c, 20, 1.5)
			motion_cue(caster,a,warded.global_position,"impact",1.0)
		"shield":
			caster.shield = a.amount * k
			ring(caster.global_position, 1.2, c)
			burst(from, c, 20, 1.5)
			if a.has("taunt"):
				ring(caster.global_position, a.taunt, Color("ff5a5a"))
				for e in foes_in(caster.global_position, a.taunt):
					e.target = caster
					e.taunt = 4.0
		"party_shield":
			for f in game.frogs():
				if f.alive:
					f.shield = a.amount * k
					ring(f.global_position, 1.0, c)
					motion_cue(caster,a,f.global_position,"impact",1.0)
		"resonance":
			_resonance(caster, a, k)
		"pull":
			ring(caster.global_position, a.radius, c)
			for e in foes_in(caster.global_position, a.radius):
				var to: Vector3 = caster.global_position - e.global_position
				to.y = 0
				zap(from, e.global_position + Vector3(0, 0.6, 0), c)
				if e.sprite_scale < 1.6 and e.can_process():
					e.move_and_collide(to.normalized() * maxf(0.0, to.length() - 1.2))
				_hit(caster, e, a, k)
		"leap":
			var ahead: Vector3 = caster.facing_vector()
			burst(from, c, 24)
			caster.move_and_collide(ahead * a.distance)
			weapon_trail(from,caster.global_position+Vector3.UP*.9,c,"leap")
			if a.get("mod", "") == "guarded":
				caster.shield = maxf(caster.shield, 35.0 * k)
			if not reduced():
				var hop: Tween = caster.create_tween()
				hop.tween_property(caster.sprite, "position:y", 1.3, 0.12)
				hop.tween_property(caster.sprite, "position:y", 0.0, 0.14)
			ring(caster.global_position, a.radius, c)
			burst(caster.global_position + Vector3(0, 0.3, 0), c, 50, 5.0)
			light_flash(caster.global_position + Vector3(0, 1, 0), c, 5.0, 0.35)
			game.shake(0.2)
			for e in foes_in(caster.global_position, a.radius):
				_hit(caster, e, a, k)
		"dash":
			var dir: Vector3 = caster.facing_vector()
			burst(from, c, 20)
			caster.move_and_collide(dir * a.distance)
			weapon_trail(from,caster.global_position+Vector3.UP*.9,c,"dash")
			if a.get("mod", "") == "guarded":
				caster.shield = maxf(caster.shield, 35.0 * k)
			zap(from, caster.global_position + Vector3(0, 0.9, 0), c)
	if not a.kind in ["bolt","blast","chain","heal","party_heal","party_shield","resonance"]:
		var impact:Vector3=foe.global_position if is_instance_valid(foe) and a.kind in ["strike","charge"] else caster.global_position
		motion_cue(caster,a,impact,"impact",float(a.get("radius",1.1)),caster.facing_vector())
	if not a.kind in ["bolt","blast"]:skill_fx(caster, a, foe)

## A planted bell that pulses: harm to foes, mending to frogs.
func _resonance(caster: Node3D, a: Dictionary, k: float) -> void:
	var at := caster.global_position
	var c: Color = Data.COLORS[a.get("element", caster.element)]
	var bell: Node3D = preload("res://art/models/bell_post.glb").instantiate()
	add_child(bell)
	bell.global_position = at + Vector3(0, 0, -0.5)
	bell.scale = Vector3.ONE * 0.45
	marker(at, a.radius, c, a.ticks)
	var source_ref: WeakRef = weakref(caster)
	var seq := bell.create_tween()
	for i in int(a.ticks):
		seq.tween_callback(func():
			var source: Node = source_ref.get_ref()
			if source == null:
				return
			ring(at, a.radius, c, 0.5)
			motion_cue(source,a,at,"impact",minf(a.radius,2.4))
			for e in foes_in(at, a.radius):
				_hit(source, e, a, k)
			for f in game.frogs():
				if f.alive and f.global_position.distance_to(at) <= a.radius and f.hp < f.max_hp:
					_heal(f, a.amount * k))
		seq.tween_interval(1.0)
	seq.tween_callback(bell.queue_free)

func _melee_targets(foe: Node3D, a: Dictionary) -> Array:
	if a.get("mod", "") != "cleave":
		return [foe]
	var near := foes_in(foe.global_position, 2.4)
	if not foe in near:
		near.append(foe)
	return near

func _heal(who: Node3D, amount: float) -> void:
	if not who.alive:
		return
	amount *= Weather.heal_mult(who.local_weather())
	who.heal(amount)
	ring(who.global_position, 1.1, Color("7dff8a"))
	burst(who.global_position + Vector3(0, 0.5, 0), Color("7dff8a"), 12, 1.5)
	game.float_text(who.global_position + Vector3(0, 1.6, 0), "+%d" % int(amount), Color("7dff8a"))

## Two hanging glimmers are decoys; only the visibly falling bead starts a real attack.
func _dripglass_warning(origin:Vector3,axis:Vector3,spec:Dictionary)->void:
	var stage:=Node3D.new()
	stage.name="DripglassTell"
	add_child(stage)
	stage.global_position=origin
	var side:=Vector3(axis.z,0,-axis.x)
	for offset in [-.43,.43]:
		var bulb:=SphereMesh.new()
		bulb.radius=.075
		bulb.height=.15
		var spark:=_mi(bulb,origin+side*float(offset)+Vector3.UP*1.14,glow(Color("#9a82dc"),1.0,.68))
		spark.reparent(stage)
	var bead:=SphereMesh.new()
	bead.radius=.10
	bead.height=.29
	var drop:=_mi(bead,origin+axis*.32+Vector3.UP*1.48,glow(Color("#e6fff7"),1.25,.95))
	drop.name="FallingDripglassBead"
	drop.reparent(stage)
	var tw:=stage.create_tween()
	tw.tween_property(drop,"position:y",.13,.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if not is_instance_valid(stage):return
		var fan:=ImmediateMesh.new()
		fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 20:
			var a:float=-spec.arc+2.0*spec.arc*float(i)/20.0
			var b:float=-spec.arc+2.0*spec.arc*float(i+1)/20.0
			fan.surface_add_vertex(Vector3.ZERO)
			fan.surface_add_vertex(axis.rotated(Vector3.UP,a)*spec.radius)
			fan.surface_add_vertex(axis.rotated(Vector3.UP,b)*spec.radius)
		fan.surface_end()
		var mat:=glow(Color("#aae9e5"),1.0,.49)
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		var warning:=_mi(fan,origin+Vector3.UP*.105,mat)
		warning.name="DripglassLockedCone"
		warning.reparent(stage)
		var edge_material:=glow(Color("#f3fcf9"),1.0,.84)
		for sign in [-1.0,1.0]:
			var edge_axis:=axis.rotated(Vector3.UP,sign*float(spec.arc))
			var strip:=BoxMesh.new()
			strip.size=Vector3(.045,.02,spec.radius)
			var edge:=_mi(strip,origin+Vector3.UP*.115+edge_axis*(spec.radius*.5),edge_material)
			edge.rotation.y=atan2(edge_axis.x,edge_axis.z)
			edge.reparent(stage)
		drop.queue_free()
	)
	_expire(stage,spec.delay)

func deep_attack(src:Node,at:Vector3,spec:Dictionary)->void:
	var rules=preload("res://scripts/underroot/attack_patterns.gd")
	var origin:Vector3=at
	var axis:Vector3=at-src.global_position
	axis.y=0
	axis=axis.normalized() if axis.length()>.01 else Vector3.FORWARD
	if spec.shape=="cone":
		origin=src.global_position
		_dripglass_warning(origin,axis,spec)
	elif spec.shape=="line":
		var shape:=BoxMesh.new()
		shape.size=Vector3(spec.width,.04,spec.length)
		var m:=_mi(shape,origin+Vector3.UP*.10,glow(Color("#ff744d"),1.0,.38))
		m.rotation.y=atan2(axis.x,axis.z)
		_expire(m,spec.delay)
	elif spec.shape=="ring":
		var shape:=TorusMesh.new()
		shape.inner_radius=spec.inner
		shape.outer_radius=spec.radius
		shape.rings=24
		shape.ring_segments=6
		var m:=_mi(shape,origin+Vector3.UP*.10,glow(Color("#f1a44b"),1.0,.45))
		m.scale.y=.025
		_expire(m,spec.delay)
	else:marker(origin,spec.radius,Color("#a5db6a"),spec.delay)
	# Quiet, original shape-specific tells supplement, never replace, geometry.
	game.sfx.play("underroot_line" if spec.shape=="cone" else "underroot_"+str(spec.shape))
	# Static text and geometry identify the counter without relying on hue or flicker.
	var warning:=Label3D.new()
	warning.text=spec.name+" | "+("SIDESTEP" if spec.shape in ["line","cone"] else ("CENTER / OUT" if spec.shape=="ring" else "STEP OUT"))
	warning.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	var vault:bool=preload("res://scripts/underroot/routes.gd").at(src.global_position)=="underroot_vault"
	warning.font_size=42 if vault else 40
	warning.outline_size=10 if vault else 9
	warning.pixel_size=.009
	warning.modulate=Color.WHITE
	# The Custodian sprite and title must not obscure the brief counter cue.
	# Only the text is raised; the hazard itself remains on the floor.
	warning.no_depth_test=vault
	warning.render_priority=2 if vault else 0
	add_child(warning)
	warning.global_position=origin+Vector3.UP*(2.8 if vault else 1.7)
	_expire(warning,spec.delay)
	var source_ref:WeakRef=weakref(src)
	var source_start:Vector3=src.global_position
	var route_rules=preload("res://scripts/underroot/routes.gd")
	var cast_region:String=route_rules.at(source_start)
	var tw:=create_tween()
	tw.tween_interval(spec.delay)
	tw.tween_callback(func():
		var source:Node=source_ref.get_ref()
		if not is_instance_valid(source) or not source.alive or not source.can_act():return
		var routes=preload("res://scripts/underroot/routes.gd")
		var region:=routes.at(source.global_position)
		if region=="" or region!=cast_region or routes.at(origin)!=region or source.global_position.distance_to(source_start)>4.0 or source.global_position.distance_to(source.home)>13.0 or not game.underroot_region_allowed(region):return
		if spec.shape=="cone":
			source.attack_pose=.34
			for i in range(1,4):
				burst(origin+axis*spec.radius*(float(i)/4.0)+Vector3.UP*.18,Color("#b8ede3"),7,1.25)
		else:
			ring(origin,float(spec.get("radius",spec.get("length",4.0)*.5)),Color("#ffb36b"),.3)
		game.sfx.play("boom")
		for f in game.frogs():
			if f.alive and routes.at(f.global_position)==region and rules.contains(spec,origin,axis,f.global_position):
				if region=="underroot_vault":
					var q:=PhysicsRayQueryParameters3D.create(source.global_position+Vector3.UP*.75,f.global_position+Vector3.UP*.75,1)
					q.exclude=[source.get_rid(),f.get_rid()]
					var blocked:=get_world_3d().direct_space_state.intersect_ray(q)
					if not blocked.is_empty() and blocked.collider is StaticBody3D:continue
				f.take_damage(source.damage*spec.mult,"none",source))

func enemy_slam(src: Node, at: Vector3, radius: float, dmg: float, delay: float) -> void:
	marker(at, radius, Color("ff2a2a"), delay)
	warning_text(self,at,"HEAVY STRIKE | STEP OUT",delay)
	var source_ref: WeakRef = weakref(src)
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func():
		var source: Node = source_ref.get_ref()
		if source == null or not source.alive:
			return
		ring(at, radius, Color("ff5a2a"), 0.3)
		burst(at, Color("7a5a35"), 60, 5.0)
		game.sfx.play("boom")
		game.shake(0.35)
		for f in game.frogs():
			if f.alive and Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length() <= radius:
				f.take_damage(dmg, "none", source))
