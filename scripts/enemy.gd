extends "res://scripts/unit.gd"

var kind := "imp"
var visual_kind:=""
const FEN_ART:Dictionary={"rainwick":"fen_rainwick","echoburl":"fen_echoburl","lanternsnail":"fen_lanternsnail"}
static func variant_for(kind_id:String,requested:String)->String:
	if {"echoburl":"forgotten_guardian_survey","starspool":"forgotten_guardian_warden"}.get(kind_id,"")==requested and requested!="" and ResourceLoader.exists("res://art/enemies/"+requested+".png","Texture2D"):return requested
	if {"cloudray":"eternal_guardian_echo","echoburl":"eternal_guardian_root"}.get(kind_id,"")==requested and requested!="" and ResourceLoader.exists("res://art/enemies/"+requested+".png","Texture2D"):return requested
	if {"cloudray":"grand_guardian_wind","echoburl":"grand_guardian_crown","starspool":"grand_guardian_star"}.get(kind_id,"")==requested and requested!="" and ResourceLoader.exists("res://art/enemies/"+requested+".png","Texture2D"):return requested
	if FEN_ART.get(kind_id,"") == requested and requested!="" and ResourceLoader.exists("res://art/enemies/"+requested+".png","Texture2D"):
		return requested
	return kind_id
var home := Vector3.ZERO
var damage := 8.0
var speed := 2.0
var xp := 20
var fly := 0.0
var target: Node3D
var taunt := 0.0
var attack_cd := 1.0
var slam_cd := 5.0
var winding := 0.0
var respawn := 0.0
var anim := 0.0
var dying := 0.0
var level := 1
var facing := 0
var cell := 96
var rule_cd := 3.0
## Optional (zero-size by default) home/fight boundary for contained encounters.
var local_pocket := Rect2()
var local_zone := ""
var wild_settle := 0.0

func make_elite() -> void:
	title = "Elder " + title
	max_hp *= 2.0
	hp = max_hp
	damage *= 1.3
	xp *= 3
	sprite_scale *= 1.3
	sprite.scale = Vector3.ONE * sprite_scale
	plate.position.y *= 1.3

## Sheets from tools/render_enemies.py, laid out like the hero sheets.
static var _frames := {}
static var _sheets := {}
const Lite := preload("res://scripts/lite.gd")

## Phones keep each monster sheet at half size: a quarter of the memory.
static func sheet_of(id: String) -> Texture2D:
	var key := id + ("/lite" if Lite.on() else "/standard")
	if not _sheets.has(key):
		var sheet: Texture2D = load("res://art/enemies/%s.png" % id)
		if Lite.on():
			var img := sheet.get_image()
			if img.is_compressed():
				img.decompress()
			img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_NEAREST)
			sheet = ImageTexture.create_from_image(img)
		_sheets[key] = sheet
	return _sheets[key]

## A foe's sheet (up to 18 MB decoded) loads when the party first comes near, not at boot.
## Until then it wears a clear frame of the right size, so the cell size is listed here.
const WAKE_RADIUS := 44.0
const BIG_CELLS := {"boss":192,"fogwarden":192,"rimewarden":192,"stormwarden":192,
	"candlecap_mole":128,"cobblepeck":128,"dripglass_choir":128,"flourpuffmarmot":128,"fossilfern_titan":128,"hedge_herald":128,"hushdraft_fennec":128,"lilyglass_lurker":128,"marchbox":128,"prairie_dustcloak":128,"reedglass_strider":128,"rushclaw_grazer":128,"sailwhorl":128,"spoutling_gargoyle":128,"thistlebeard_bison":128,"thundercomb_roc":128,"veinlight_borewyrm":128,"willowsnap_gharial":128}
static var _blanks := {}
static var _woke_on := -1
var art_asleep := false

static func cell_of(id: String) -> int:
	var full: int = BIG_CELLS.get(id, 96)
	return full / 2 if Lite.on() else full

static func _blank_frame(size: int) -> AtlasTexture:
	if not _blanks.has(size):
		var frame := AtlasTexture.new()
		frame.atlas = ImageTexture.create_from_image(Image.create_empty(size, size, false, Image.FORMAT_RGBA8))
		frame.region = Rect2(0, 0, size, size)
		_blanks[size] = frame
	return _blanks[size]

func wake_art() -> void:
	art_asleep = false
	sprite.texture = frame_of(visual_kind, facing, 0)

static var _deep_sheets:Dictionary={}
static func frame_of(id: String, dir: int, col: int) -> AtlasTexture:
	if id.begins_with("deep_") and id.trim_prefix("deep_") in REGIONAL_ART:
		var candidate:=regional_frame(id.trim_prefix("deep_"),dir,col,Lite.on())
		if candidate!=null:return candidate
		return frame_of("imp",dir,col)
	if id in ["deep_skeleton","deep_husk","deep_automaton","deep_custodian"] and preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled():
		var key:=id+("/lite" if Lite.on() else "/standard")
		if not _deep_sheets.has(key):
			# ResourceLoader, not a raw filesystem load: raw loads break
			# in exported builds (C02); imported texture ships bundled.
			var sheet_tex:=ResourceLoader.load("res://art/underroot/deep/"+id.trim_prefix("deep_")+".png") as Texture2D
			if sheet_tex==null:return frame_of("imp",dir,col)
			if Lite.on():
				var im:=sheet_tex.get_image()
				if im.is_compressed():im.decompress()
				im.resize(720,384,Image.INTERPOLATE_NEAREST)
				_deep_sheets[key]=ImageTexture.create_from_image(im)
			else:_deep_sheets[key]=sheet_tex
		var tex:Texture2D=_deep_sheets[key]
		var sz:=int(tex.get_height()/8)
		var f:=AtlasTexture.new()
		f.atlas=tex
		f.region=Rect2(col*sz,dir*sz,sz,sz)
		return f
	if Data.CHORLINGS.has(id):
		id=Data.CHORLINGS[id].get("art",id)
	var key := "%s/%d/%d/%s" % [id, dir, col, "lite" if Lite.on() else "standard"]
	if not _frames.has(key):
		var sheet := sheet_of(id)
		var size := sheet.get_height() / 8
		var t := AtlasTexture.new()
		t.atlas = sheet
		t.region = Rect2(col * size, dir * size, size, size)
		_frames[key] = t
	return _frames[key]

const REGIONAL_ART:=["sporeling","root_crawler","lantern_moth","stream_skitter","hollow_sentinel","mossback_guardian","rootglass_warden","brasswing_scarab","galeveil_ray","fen_lantern_crab"]
static var _regional_sheets:Dictionary={}
static func regional_frame(id:String,dir:int,col:int,low_detail:bool=false)->AtlasTexture:
	if not preload("res://scripts/underroot/campaign_policy.gd").art_enabled() or id not in REGIONAL_ART or dir<0 or dir>=8 or col<0 or col>=15:return null
	var key:=id+("/lite" if low_detail else "/standard")
	if not _regional_sheets.has(key):
		var sheet_tex:=ResourceLoader.load("res://art/underroot/creatures/"+id+".png") as Texture2D
		var cell:=192 if id=="rootglass_warden" else 96
		if sheet_tex==null or sheet_tex.get_size()!=Vector2(cell*15,cell*8):return null
		if _regional_sheets.size()>=10:_regional_sheets.erase(_regional_sheets.keys().front())
		if low_detail:
			var image:=sheet_tex.get_image()
			if image.is_compressed():image.decompress()
			image.resize(cell*15/2,cell*8/2,Image.INTERPOLATE_NEAREST)
			_regional_sheets[key]=ImageTexture.create_from_image(image)
		else:_regional_sheets[key]=sheet_tex
	var sheet:Texture2D=_regional_sheets[key]
	var size:=int(sheet.get_height()/8)
	var frame:=AtlasTexture.new()
	frame.atlas=sheet
	frame.region=Rect2(col*size,dir*size,size,size)
	return frame

## Monsters above level 1 are tougher, hit harder and are worth more.
func init(id: String, at: Vector3, lvl := 1, art: String="") -> void:
	kind = id
	visual_kind=variant_for(id,art)
	team = "foe"
	level = lvl
	var e: Dictionary = Data.ENEMIES[id]
	title = e.name
	element = e.element
	weak = e.weak
	max_hp = roundf(e.hp * Data.foe_hp_mult(lvl, e.has("guardian")))
	hp = max_hp
	damage = e.dmg * Data.foe_dmg_mult(lvl)
	speed = e.speed
	xp = int(e.xp * (1.0 + 0.18 * (lvl - 1)))
	fly = e.fly
	home = at
	position = at
	anim = randf() * 10.0
	art_asleep = not _sheets.has(visual_kind)
	var first := _blank_frame(cell_of(visual_kind)) if art_asleep else frame_of(visual_kind, 0, 0)
	cell = int(first.region.size.x)
	var pixel := 0.025 * 96.0 / cell
	build_body(first, e.size, pixel)
	# Rootwild sheets have extra lower padding for the strike / flap silhouettes.
	var feet_padding: float = e.get("feet_padding", (22.0 if kind == "cloudray" else 16.5) if e.get("wild", false) else 9.0)
	sprite.offset = Vector2(0, cell * (0.5 - feet_padding / 96.0))
	plate.position.y = 1.9 * e.size
	# Draw-call ratchet (opt 2026-12-19): desktop had no range cull at
	# all, so all ~140 spawned foes' sprites+plates stayed in the CPU
	# cull/shadow tests map-wide (census far-unculled 139+139 at roots)
	# while chorlings already cull at 40/25. 58 m is past anything the
	# fixed camera shows; Lite keeps its tighter phone ranges. Sprite
	# shadow stays (unit.gd double-sided grounding shadow).
	sprite.visibility_range_end = 40.0 if Lite.on() else 58.0
	plate.visibility_range_end = 30.0 if Lite.on() else 40.0

## Reuse actual enemy body, movement and class damage. Candidate IDs never enter global Data.
func init_deep(id:String,at:Vector3)->void:
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	var spec:Dictionary=catalog.FOES[id]
	init("imp",at,1)
	set_meta("deep_foe",id)
	visual_kind="deep_"+str(spec.art)
	title=spec.name
	max_hp=180.0 if id=="vault_custodian" else 80.0 if id=="brass_revenant" else 48.0
	hp=max_hp
	damage=14.0 if id=="vault_custodian" else 10.0 if id=="brass_revenant" else 6.0
	xp=0
	speed=1.8
	if id=="dripglass_choir":
		visual_kind="dripglass_choir" if ResourceLoader.exists("res://art/enemies/dripglass_choir.png","Texture2D") else "imp"
		max_hp=46.0
		hp=max_hp
		damage=9.0
		speed=0.0
		fly=.23
	elif id=="sporeling":max_hp=30.0;hp=max_hp;damage=5.0;speed=2.2
	elif id=="root_crawler":max_hp=60.0;hp=max_hp;damage=8.0;speed=1.35
	elif id=="lantern_moth":max_hp=38.0;hp=max_hp;damage=6.0;speed=2.0;fly=.45
	elif id=="vault_listener":max_hp=55.0;hp=max_hp;damage=7.0;speed=1.3
	elif id=="vault_relay":max_hp=85.0;hp=max_hp;damage=9.0;speed=1.6
	sprite.texture=frame_of(visual_kind,0,0)
	if id=="dripglass_choir":
		var first:=sprite.texture as AtlasTexture
		cell=int(first.region.size.x)
		sprite.pixel_size=.025*96.0/cell
		sprite.offset=Vector2(0,cell*(.5-18.75/96.0) if visual_kind=="dripglass_choir" else cell*(.5-9.0/96.0))
	if id=="vault_custodian":
		sprite_scale*=1.5
		sprite.scale=Vector3.ONE*sprite_scale

func is_guardian() -> bool:
	return Data.ENEMIES[kind].has("guardian")

func is_discord() -> bool:
	return Data.ENEMIES[kind].has("discord")

## The unstable rule each Discord brings to a fight.
func discord_rule() -> void:
	match kind:
		"snarl":     # burrows, then bursts up beside its prey
			rule_cd = 6.0
			game.combat.burst(global_position + Vector3(0, 0.2, 0), Color("8a5a7a"), 40, 3.0)
			global_position = target.global_position + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 1.6
			game.combat.enemy_slam(self, global_position, 1.8, damage * 1.3, 0.7)
		"shrill":    # a screech that slows every frog nearby
			rule_cd = 7.0
			game.combat.ring(global_position, 5.0, Color("78fff0"), 0.6)
			game.sfx.play("deny")
			for f in game.frogs():
				if f.alive and f.global_position.distance_to(global_position) < 5.0:
					f.apply_status("slow", 2.5)
		"knell":     # a toll that wears down anyone standing close
			rule_cd = 1.2
			game.combat.ring(global_position, 3.0, Color("ffbe3c"), 0.5)
			for f in game.frogs():
				if f.alive and f.global_position.distance_to(global_position) < 3.0:
					f.take_damage(damage * 0.3, "none", self)

## Each guardian fights in the manner of its region.
func _special() -> void:
	var at: Vector3 = target.global_position
	match kind:
		"fogwarden":      # slips through the fog to your side
			game.combat.burst(global_position + Vector3(0, 1, 0), Color("c8b8ff"), 40, 3.0)
			global_position = at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 2.4
			game.combat.enemy_slam(self, at, 2.8, damage * 2.0, 1.2)
		"rimewarden":     # a wide ring of frost around itself
			game.combat.enemy_slam(self, global_position, 4.6, damage * 1.8, 1.3)
		"stormwarden":    # three strikes at once
			for off in [Vector3.ZERO, Vector3(3.2, 0, 1.4), Vector3(-3.2, 0, -1.4)]:
				game.combat.enemy_slam(self, at + off, 2.0, damage * 2.0, 1.1)
		_:
			game.combat.enemy_slam(self, at, 2.8, damage * 2.2, 1.2)

func reset() -> void:
	_wild_clear()
	wild_settle = 0.0
	rule_cd = 0.0 if kind == "flourpuffmarmot" else 3.0
	alive = true
	hp = max_hp
	statuses.clear()
	target = null
	global_position = home
	visible = true
	winding = 0.0
	dying = 0.0
	flash = 0.0
	sprite.rotation.z = 0.0
	sprite.scale = Vector3.ONE * sprite_scale

func take_damage(amount: float, source_element: String, source: Node = null) -> float:
	if local_pocket.has_area() and is_instance_valid(source) and source is Node3D and not _inside_local_pocket(source.global_position):
		return 0.0
	return super.take_damage(amount, source_element, source)


func _inside_local_pocket(at: Vector3) -> bool:
	if not local_pocket.has_area():
		return true
	return local_pocket.has_point(Vector2(at.x, at.z)) and Weather.zone_at(at) == local_zone

func on_hurt(source: Node) -> void:
	if source is Node3D and target == null and _inside_local_pocket(source.global_position):
		target = source

func _die_anim(delta: float) -> void:
	if dying <= 0.0:
		return
	dying -= delta
	var t := clampf(dying / 0.5, 0.0, 1.0)
	sprite.scale = Vector3(2.0 - t, t, 1.0) * sprite_scale
	sprite.modulate = base_tint.lerp(Color(3, 3, 3), t)
	if dying <= 0.0:
		visible = false

func _physics_process(delta: float) -> void:
	if game.get("persistent_realm") == true: return
	if not alive:
		if wild_timer > 0.0:
			_wild_clear()
		_die_anim(delta)
		# Authored field hold waves own their temporary foes until clear().
		# A slow fight must not revive a previously defeated wave member.
		if not is_guardian() and not has_meta("field_wave"):
			respawn -= delta
			if respawn <= 0.0:
				reset()
		return
	var player_dist_sq := global_position.distance_squared_to(game.player.global_position)
	# Shadow profile before the sleep return: sleeping far foes must not
	# keep casting into the sun splits (see unit.gd SHADOW_RANGE).
	apply_shadow_profile(sprite, player_dist_sq, sprite_scale >= 2.0)
	# One new sheet per physics frame, so walking into a camp does not stall on all of them.
	if art_asleep and _woke_on != Engine.get_physics_frames() and player_dist_sq < WAKE_RADIUS * WAKE_RADIUS:
		if not _sheets.has(visual_kind):
			_woke_on = Engine.get_physics_frames()
		wake_art()
	# far-off monsters sleep
	if target == null and player_dist_sq > 28.0 * 28.0:
		# Wave 42: no stale/empty plate draw while asleep (a damaged
		# foe kept its bars text drawn out to the 40 m plate range).
		if game.target != self:
			plate.visible = false
		return
	tick_statuses(delta)
	if not alive:
		return
	anim += delta
	wild_settle = maxf(0.0, wild_settle - delta)
	var frozen := has_status("freeze") or has_status("stun")
	var moving := velocity.length() > 0.1
	var col := 4 + int(anim * 9.0) % 6 if moving else int(anim * (7.0 if fly > 0.0 else 3.0)) % 4
	if winding > 0.0 or wild_timer > 0.0:
		col = 11
	elif attack_pose > 0.0:
		col = 12 if attack_pose > 0.15 else 13
	elif flash > 0.0:
		col = 14
	elif wild_settle > 0.0:
		col = 13
	if local_pocket.has_area() and wild_timer > 0.0:
		facing = Pixel.dir_from(wild_dir)
	elif target != null and not frozen and (get_meta("deep_foe","")!="dripglass_choir" or winding<=0.0):
		var to_target: Vector3 = target.global_position - global_position
		facing = Pixel.dir_from(Vector2(to_target.x, to_target.z))
	elif moving:
		facing = Pixel.dir_from(Vector2(velocity.x, velocity.z))
	if not frozen and not pose_held():
		sprite.texture = frame_of(visual_kind, facing, col)
	sprite.position.y = fly + (sin(anim * 3.0) * 0.12 if fly > 0.0 and not frozen else 0.0)
	var selected: bool = game.target == self
	var near: bool = global_position.distance_to(game.player.global_position) < 9.0
	# Wave 59: nearby foes name themselves like NPCs/peers do, so quest
	# targets, too-strong foes, and purple Discords read before targeting.
	if selected or near:
		plate.text = "%s  Lv%d" % [title, level]
		if hp < max_hp:
			plate.text += "\n" + "|".repeat(ceili(hp / max_hp * 12.0))
	else:
		plate.text = ""
	# Wave 42: empty plates (9/4 in-frustum at orchard/roots) submit
	# a draw for no glyphs; hide until there is text to show.
	plate.visible = LabelCull.plates_shown and not plate.text.is_empty()
	plate.modulate = Color("ffd84a") if selected else (Color("e07aff") if is_discord() else Color("ff6a5a"))
	taunt = maxf(0.0, taunt - delta)
	if get_meta("deep_foe","")=="dripglass_choir":
		_process_dripglass(delta)
		return
	if local_pocket.has_area():
		if not _inside_local_pocket(global_position):
			_wild_clear()
			target = null
			velocity = Vector3.ZERO
			hp = max_hp
			global_position = home
			return
		if is_instance_valid(target) and not _inside_local_pocket(target.global_position):
			_wild_clear()
			target = null
	if target == null or not target.alive:
		target = null
		for f in game.frogs():
			if f.alive and _inside_local_pocket(f.global_position) and global_position.distance_to(f.global_position) < (8.0 if is_guardian() else 5.0) * Weather.aggro_mult(local_weather()) * game.chorling_aggro():
				target = f
				break
	if target != null and global_position.distance_to(home) > 13.0:
		# leash: walk home and recover
		if is_guardian() and hp < max_hp:  # say why the health bar filled up again (PROPOSED wording)
			game.hud.banner("%s returns to its post" % title, "Whole again. Fight it close to where it stands.")
		target = null
		hp = max_hp
	if not local_pocket.has_area() or (wild_timer <= 0.0 and wild_settle <= 0.0):
		separate(game.enemies_near(global_position) + game.frogs(), delta)
	if not can_act():
		velocity = Vector3.ZERO
		if wild_timer > 0.0:
			_wild_clear()
		return
	if wild_timer > 0.0:
		if not is_instance_valid(target) or not target.alive:
			_wild_clear()
			return
		wild_timer -= delta
		if wild_timer <= 0.0:
			_wild_resolve()
		return
	if wild_settle > 0.0:
		velocity = Vector3.ZERO
		return
	if target != null and WILD_ATTACKS.has(kind):
		var spec: Dictionary = WILD_ATTACKS[kind]
		rule_cd = maxf(0.0, rule_cd - delta)
		var separation := global_position.distance_to(target.global_position)
		if rule_cd == 0.0 and separation <= spec.reach and separation >= spec.get("min_reach", 0.0):
			rule_cd = spec.recovery
			_wild_begin(target.global_position)
			return
	attack_cd -= delta
	slam_cd -= delta
	if is_discord() and target != null:
		rule_cd -= delta
		if rule_cd <= 0.0:
			discord_rule()
	if winding > 0.0:
		winding -= delta
		return
	var goal: Vector3 = target.global_position if target != null else home
	var to := goal - global_position
	to.y = 0
	var reach := 0.7 + sprite_scale * 0.5
	velocity = Vector3.ZERO
	if has_meta("deep_foe") and target!=null and slam_cd<=0.0 and to.length()<4.0:
		var id:String=get_meta("deep_foe")
		var spec:=preload("res://scripts/underroot/attack_patterns.gd").spec(id,hp<=max_hp*.5)
		slam_cd=spec.cd
		winding=spec.delay
		# Ring telegraphs expand from the creature; targeting the player would
		# place them in the safe center without requiring a counter.
		var aim:Vector3=global_position if spec.shape=="ring" else target.global_position
		game.combat.deep_attack(self,aim,spec)
		return
	if is_guardian() and target != null and slam_cd <= 0.0:
		slam_cd = 7.0
		winding = 1.3
		_special()
		return
	if to.length() > (reach if target != null else 0.2):
		if attack_pose <= 0.0:
			velocity = to.normalized() * speed * speed_mult() * (Weather.fly_mult(local_weather()) if fly > 0.0 else 1.0)
			if _inside_local_pocket(global_position + velocity * delta):
				move_and_slide()
				position.y = 0.0
			else:
				velocity = Vector3.ZERO
	elif target != null and attack_cd <= 0.0 and not has_meta("deep_foe") and kind != "flourpuffmarmot":
		attack_cd = 1.8
		attack_pose = 0.35
		if not game.options.get("reduced_motion",false):
			var lunge := create_tween()
			lunge.tween_property(sprite, "position:x", to.normalized().x * 0.35, 0.1)
			lunge.tween_property(sprite, "position:x", 0.0, 0.18)
		target.take_damage(damage, element, self)
		game.combat.burst(target.global_position + Vector3(0, 0.7, 0), Data.COLORS[element], 10)

## Stationary pocket fight: no chase onto the trail, routes or quest sites.
func _process_dripglass(delta:float)->void:
	velocity=Vector3.ZERO
	if winding>0.0:
		winding=maxf(0.0,winding-delta)
		return
	if not can_act():
		return
	slam_cd=maxf(0.0,slam_cd-delta)
	var f:Node3D=game.player
	if not is_instance_valid(f) or not f.alive or f.global_position.distance_to(home)>3.2:
		target=null
		return
	target=f
	if slam_cd>0.0:return
	var aim:=Vector2(f.global_position.x-home.x,f.global_position.z-home.z)
	if aim.length_squared()>0.0001:
		facing=Pixel.dir_from(aim)
	var spec:=preload("res://scripts/underroot/attack_patterns.gd").spec("dripglass_choir")
	slam_cd=spec.cd
	winding=spec.delay
	game.combat.deep_attack(self,f.global_position,spec)

## Rootwild attacks use readable ground shapes. The same frozen footprint is used for
## the warning and the hit test; re-aiming during a tell would make dodging unfair.
const WILD_ATTACKS := {
	"flourpuffmarmot": {"shape": "fan", "reach": 2.65, "width": 2.65, "arc": 0.52, "wind": 1.12, "recovery": 4.75, "settle": 1.22, "damage": 0.9, "color": Color("fff0c9"), "status": "", "duration": 0.0},
	"pealbud": {"shape": "cross", "reach": 3.4, "width": 3.6, "band": 0.53, "wind": 1.16, "recovery": 5.4, "damage": 0.82, "color": Color("ffd88d"), "status": "", "duration": 0.0},
	"rainwick": {"shape": "rails", "reach": 4.7, "min_reach": 1.2, "width": 5.2, "gap": 1.08, "band": 0.51, "wind": 1.23, "recovery": 5.8, "damage": 0.77, "color": Color("93e2dc"), "status": "slow", "duration": 1.25},
	"echoburl": {"shape": "crown", "reach": 3.8, "width": 4.15, "arc": 2.15, "wind": 1.10, "recovery": 5.4, "damage": 0.85, "color": Color("c9bcff"), "status": "break", "duration": 1.35},
	"kilnback": {"shape": "fan", "reach": 4.7, "width": 4.95, "arc": 0.63, "wind": 1.05, "recovery": 5.4, "damage": 0.87, "color": Color("ff9a68"), "status": "burn", "duration": 2.1},
	"starspool": {"shape": "annulus", "reach": 3.85, "min_reach": 1.55, "width": 4.05, "inner": 1.45, "wind": 1.06, "recovery": 5.45, "damage": 0.84, "color": Color("d0c3fb"), "status": "slow", "duration": 1.8},
	"hushbloom": {"shape": "lobes", "reach": 5.0, "width": 1.28, "gap": 3.0, "wind": 1.0, "recovery": 5.3, "damage": 0.83, "color": Color("f3b1d7"), "status": "break", "duration": 1.8},
	"lanternsnail": {"reach": 3.1, "width": 2.35, "wind": 1.05, "recovery": 5.2, "damage": 1.07, "color": Color("ffc556"), "status": "", "duration": 0.0},
	"rimehare": {"reach": 5.8, "width": 1.65, "wind": 0.88, "recovery": 4.7, "damage": 0.90, "color": Color("a2efff"), "status": "freeze", "duration": 0.85},
	"cloudray": {"reach": 6.0, "width": 0.82, "wind": 0.93, "recovery": 4.9, "damage": 1.0, "color": Color("e5a2ff"), "status": "slow", "duration": 1.3},
}

var wild_timer := 0.0
var wild_at := Vector3.ZERO
var wild_dir := Vector2.RIGHT
var wild_warning: Node3D
var wild_guard := 0.0

func _wild_clear() -> void:
	if is_instance_valid(wild_warning):
		wild_warning.queue_free()
	wild_warning = null
	if wild_guard > 0.0:
		shield = maxf(0.0, shield - wild_guard)
	wild_guard = 0.0
	wild_timer = 0.0

func _wild_begin(at: Vector3) -> void:
	var w: Dictionary = WILD_ATTACKS[kind]
	wild_timer = w.wind
	velocity = Vector3.ZERO
	wild_at = global_position
	var dir2 := Vector2(at.x - wild_at.x, at.z - wild_at.z)
	wild_dir = Vector2.RIGHT if dir2.length_squared() < 0.01 else dir2.normalized()
	if kind == "rainwick":
		# Put the quarry in one of the two streams, not in the safe seam.
		wild_dir = wild_dir.rotated(asin(clampf(w.gap / maxf(dir2.length(), 1.2), 0.0, 0.85)))
	if kind == "rimehare" or kind == "hushbloom":
		wild_at = at
	elif kind == "lanternsnail":
		wild_guard = max_hp * 0.16
		shield += wild_guard
	var hint := MeshInstance3D.new()
	hint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hint.material_override = game.combat.glow(w.color, 0.52, 0.31)
	if w.has("shape"):
		hint.mesh = _wild_region_mesh(w)
		hint.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif kind == "cloudray":
		var strip := BoxMesh.new()
		strip.size = Vector3(w.width * 2.0, 0.027, w.reach)
		hint.mesh = strip
	else:
		var disk := CylinderMesh.new()
		disk.top_radius = w.width
		disk.bottom_radius = w.width
		disk.height = 0.027
		hint.mesh = disk
	add_child(hint)
	hint.top_level = true
	wild_warning = hint
	hint.global_position = wild_at + Vector3(0, 0.09, 0)
	if kind == "cloudray":
		var v := Vector3(wild_dir.x, 0, wild_dir.y)
		hint.global_position += v * (w.reach * 0.5)
		hint.look_at(hint.global_position + v)
	var advice:Dictionary={"cross":"BETWEEN ARMS","rails":"BETWEEN RAILS","fan":"BEHIND","crown":"BEHIND","annulus":"CENTER / OUT","lobes":"STEP OUT"}
	game.combat.warning_text(hint,hint.global_position,str(kind).capitalize()+" | "+str(advice.get(w.get("shape",""),"SIDESTEP" if kind=="cloudray" else "STEP OUT")),float(w.wind))
	game.sfx.play("deny")

func _wild_contains(at: Vector3) -> bool:
	var p := Vector2(at.x - wild_at.x, at.z - wild_at.z)
	var w: Dictionary = WILD_ATTACKS[kind]
	if kind == "cloudray":
		var along := p.dot(wild_dir)
		return along >= 0.0 and along <= w.reach and absf(p.cross(wild_dir)) <= w.width
	var d2 := p.length_squared()
	var width2: float = w.width * w.width
	var along := p.dot(wild_dir)
	var across := p.dot(Vector2(-wild_dir.y, wild_dir.x))
	match w.get("shape", ""):
		"cross":
			return (absf(along) <= w.width and absf(across) <= w.band) or (absf(across) <= w.width and absf(along) <= w.band)
		"rails":
			return along >= 0.0 and along <= w.width and absf(absf(across) - w.gap) <= w.band
		"fan", "crown":
			return d2 <= width2 and (d2 < 0.001 or p.normalized().dot(wild_dir) >= cos(w.arc))
		"annulus":
			return d2 >= w.inner * w.inner and d2 <= width2
		"lobes":
			return d2 <= width2 or p.distance_squared_to(wild_dir * w.gap) <= width2
	return d2 <= width2

func _wild_resolve() -> void:
	var w: Dictionary = WILD_ATTACKS[kind]
	_wild_clear()
	attack_pose = 0.34
	wild_settle = float(w.get("settle", 0.0))
	attack_cd = maxf(attack_cd, 0.65)
	if kind == "cloudray":
		var v := Vector3(wild_dir.x, 0, wild_dir.y)
		for i in range(1, 4):
			game.combat.burst(wild_at + v * w.reach * i / 4.0 + Vector3(0, 0.55, 0), w.color, 8, 1.4)
	elif kind in ["kilnback", "flourpuffmarmot"]:
		for i in range(1, 4):
			game.combat.burst(_wild_point_for_wind(w.width * i / 4.0) + Vector3.UP * 0.35, w.color, 8, 2.2)
	elif kind in ["pealbud", "rainwick", "echoburl"]:
		var side := Vector3(-wild_dir.y, 0, wild_dir.x)
		var roll: Array[Vector3] = []
		match w.shape:
			"cross":
				roll = [_wild_point_for_wind(w.width * 0.66), _wild_point_for_wind(-w.width * 0.66),
					wild_at + side * w.width * 0.66, wild_at - side * w.width * 0.66]
			"rails":
				roll = [_wild_point_for_wind(w.width * 0.40) - side * w.gap, _wild_point_for_wind(w.width * 0.78) - side * w.gap,
					_wild_point_for_wind(w.width * 0.40) + side * w.gap, _wild_point_for_wind(w.width * 0.78) + side * w.gap]
			_:
				roll = [_wild_point_for_wind(w.width * 0.68), wild_at + side * w.width * 0.73, wild_at - side * w.width * 0.73]
		for spot in roll:
			game.combat.burst(spot + Vector3.UP * 0.27, w.color, 7, 1.35)
	elif kind == "starspool":
		for i in range(6):
			var angle := i * TAU / 6.0
			var knot := wild_at + Vector3(cos(angle), 0.25, sin(angle)) * 2.65
			game.combat.burst(knot, w.color, 5, 1.0)
	else:
		game.combat.ring(wild_at, w.width, w.color, 0.26)
		game.combat.burst(wild_at + Vector3(0, 0.25, 0), w.color, 18, 2.3)
		if kind == "hushbloom":
			var here := _wild_point_for_wind(w.gap)
			game.combat.ring(here, w.width, w.color, 0.26)
			game.combat.burst(here + Vector3.UP * 0.25, w.color, 14, 1.5)
	game.sfx.play("arrow" if kind == "cloudray" else "boom")
	for f in game.frogs():
		if f.alive and _inside_local_pocket(f.global_position) and _wild_contains(f.global_position):
			f.take_damage(damage * w.damage, element, self)
			if f.alive and w.status != "":
				f.apply_status(w.status, w.duration)

func _wild_region_mesh(spec: Dictionary) -> ImmediateMesh:
	var mesh := ImmediateMesh.new()
	var shape: String = spec.shape
	var outer: float = spec.width
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	if shape == "lobes":
		var second := Vector3(wild_dir.x, 0, wild_dir.y) * float(spec.gap)
		_wild_arc(mesh, Vector3.ZERO, 0.0, outer, 0.0, TAU)
		_wild_arc(mesh, second, 0.0, outer, 0.0, TAU)
	elif shape == "annulus":
		_wild_arc(mesh, Vector3.ZERO, float(spec.inner), outer, 0.0, TAU)
	elif shape == "cross":
		var band: float = spec.band
		_wild_strip(mesh, Vector2(-outer, -band), Vector2(-band, band))
		_wild_strip(mesh, Vector2(-band, -outer), Vector2(band, outer))
		_wild_strip(mesh, Vector2(band, -band), Vector2(outer, band))
	elif shape == "rails":
		var gap: float = spec.gap
		var band: float = spec.band
		for side in [-gap, gap]:
			_wild_strip(mesh, Vector2(0, side - band), Vector2(outer, side + band))
	elif shape in ["fan", "crown"]:
		var angle := wild_dir.angle()
		var half := float(spec.arc)
		_wild_arc(mesh, Vector3.ZERO, 0.0, outer, angle - half, angle + half)
	mesh.surface_end()
	return mesh

func _wild_strip(mesh: ImmediateMesh, lo: Vector2, hi: Vector2) -> void:
	var f := Vector3(wild_dir.x, 0, wild_dir.y)
	var s := Vector3(-wild_dir.y, 0, wild_dir.x)
	var a := f * lo.x + s * lo.y
	var b := f * hi.x + s * lo.y
	var c := f * hi.x + s * hi.y
	var d := f * lo.x + s * hi.y
	for pos in [a, b, c, a, c, d]:
		mesh.surface_add_vertex(pos)

func _wild_arc(mesh: ImmediateMesh, centre: Vector3, inner: float, outer: float, start: float, finish: float) -> void:
	for k in range(32):
		var a := lerpf(start, finish, k / 32.0)
		var b := lerpf(start, finish, (k + 1) / 32.0)
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(cos(b), 0, sin(b))
		mesh.surface_add_vertex(centre + u * inner)
		mesh.surface_add_vertex(centre + u * outer)
		mesh.surface_add_vertex(centre + v * outer)
		if inner > 0.0:
			mesh.surface_add_vertex(centre + u * inner)
			mesh.surface_add_vertex(centre + v * outer)
			mesh.surface_add_vertex(centre + v * inner)

func _wild_point_for_wind(distance: float) -> Vector3:
	return wild_at + Vector3(wild_dir.x, 0, wild_dir.y) * distance
