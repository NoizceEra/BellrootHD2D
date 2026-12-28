extends Node
## Original regional music, synthesised cues and safe procedural fallback.

const RATE := 22050
const BUSES := ["Music", "Ambience", "SFX"]
## Ducking is done on bus volume, not with a compressor: web sample playback has no bus effects.
const DUCK_COMBAT := 0.6
const DUCK_DIALOG := 0.55
const DUCK_STINGER := 0.45
## Cues that music and ambience make room for, with how long.
const STINGERS := {"level":1.2,"quest":0.9,"bell":1.4,"treasure":0.8,"die":0.6,"unaa_awake":1.2,"rain_bell":1.8}
var bus_volume := {"Music": 1.0, "Ambience": 1.0, "SFX": 1.0}
var duck := 1.0
var stinger_time := 0.0
var _duck_target := 1.0
var _duck_poll := 0.0
var volume := 0.7
var music_on := true
var ui_enabled := true
var streams := {}
var players: Array[AudioStreamPlayer] = []
var music := AudioStreamPlayer.new()
var settlement_ambience := AudioStreamPlayer.new()
var requested_bed := ""
var active_bed := ""
const SETTLEMENT_BEDS := {
	"seedways":"res://art/ambience/seedways_rootscape.ogg",
	"celestial_works":"res://art/ambience/celestial_works_rootscape.ogg",
	"submerged_histories":"res://art/ambience/submerged_histories_rootscape.ogg",
	"orchard":"res://art/ambience/orchard_wildscape.ogg",
	"rimeshelf":"res://art/ambience/rimeshelf_wildscape.ogg",
	"weeping":"res://art/ambience/weeping_wildscape.ogg",
	"fogwood":"res://art/ambience/fogwood_wildscape.ogg",
	"tower":"res://art/ambience/tower_wildscape.ogg",
	"storm":"res://art/ambience/storm_wildscape.ogg",
	"reedmarsh":"res://art/ambience/reedmarsh_wildscape.ogg",
	"amber":"res://art/ambience/amber_wildscape.ogg",
	"glasswater":"res://art/ambience/glasswater_wildscape.ogg",
	"emberdeep":"res://art/ambience/emberdeep_wildscape.ogg",
	"starfall":"res://art/ambience/starfall_wildscape.ogg",
	"silent":"res://art/ambience/silent_wildscape.ogg",
	"landing":"res://art/ambience/landing_wildscape.ogg",
	"hushbell":"res://art/ambience/hushbell_wildscape.ogg",
	"accord":"res://art/ambience/accord_wildscape.ogg",
	"lumenwater":"res://art/ambience/lumenwater_wildscape.ogg",
	"archive":"res://art/ambience/archive_wildscape.ogg",
	"annex":"res://art/ambience/annex_wildscape.ogg",
	"vault":"res://art/ambience/vault_wildscape.ogg",
	"outerwatch":"res://art/ambience/outerwatch_wildscape.ogg",
	"windgrass":"res://art/ambience/windgrass_wildscape.ogg",
	"briarwood":"res://art/ambience/briarwood_wildscape.ogg",
	"highwind":"res://art/ambience/highwind_wildscape.ogg",

	"village":"res://art/ambience/village_restscape.ogg",
	"lebellia":"res://art/ambience/crownlands_air.ogg",
	"lebellia_royal":"res://art/ambience/lebellia_royal_bed.ogg",
	"willowmere":"res://art/ambience/willowmere_restscape.ogg",
	"cloudgrove":"res://art/ambience/cloudgrove_celestial_bed.ogg",
	"root_hearth":"res://art/ambience/root_hearth_restscape.ogg"
}
var steps := AudioStreamPlayer.new()
var region_tracks := {}
const SETTLEMENT_TRACKS:={"cloudgrove_festival":"res://art/ambience/cloudgrove_wind_festival.ogg","lebellia_royal":"res://art/ambience/lebellia_royal.ogg","lebellia_chamber":"res://art/ambience/lebellia_chamber.ogg","festival_seeddance":"res://art/festival/seeddance.ogg","festival_silkchorus":"res://art/festival/silkchorus.ogg","festival_windribbon":"res://art/festival/windribbon.ogg","festival_reedlily":"res://art/festival/reedlily.ogg","festival_glowlantern":"res://art/festival/glowlantern.ogg","campaign_finale":"res://art/ambience/campaign_finale.ogg","plains_outer_watch":"res://art/ambience/plains_outer_watch.ogg","plains_windgrass":"res://art/ambience/plains_windgrass.ogg","root_memorial":"res://art/ambience/root_memorial.ogg","root_machine":"res://art/ambience/root_machine.ogg","root_water":"res://art/ambience/root_water.ogg","root_hearth":"res://art/ambience/root_hearth.ogg","village":"res://art/ambience/chimecross_home.ogg","lebellia":"res://art/ambience/crownlands_pastoral.ogg","cloudgrove":"res://art/ambience/cloudgrove_skyline.ogg","willowmere":"res://art/ambience/willowmere_reeds.ogg","wetland":"res://art/ambience/wetland.ogg"}
var region_key := "village"
var pending_region := "village"
var requested_region := "village"
var festival_region := ""
var finale_music := false
var fade := 1.0
var fading_out := false
const REGION_THEMES := {
	"village":[220.0,261.6,329.6,392.0,329.6,261.6,196.0,246.9],
	"wetland":[196.0,233.1,293.7,349.2,293.7,233.1,174.6,196.0],
	"willowmere":[220.0,293.7,349.2,440.0,392.0,349.2,293.7,261.6],
	"heights":[261.6,329.6,392.0,523.3,440.0,392.0,329.6,293.7],
	"depths":[130.8,155.6,196.0,233.1,196.0,155.6,116.5,130.8],
	"plains_windgrass":[196.0,293.66,392.0,329.63,440.0,392.0,293.66,246.94],
	"root_hearth":[196.0,246.94,293.66,329.63,293.66,246.94,220.0,196.0],
	"root_water":[174.61,261.63,293.66,349.23,329.63,261.63,220.0,174.61],
	"root_memorial":[164.81,196.0,246.94,293.66,246.94,220.0,196.0,164.81],
	"root_machine":[130.81,196.0,261.63,293.66,261.63,207.65,196.0,130.81],
}
const ADVENTURE_CUES=["cast","arrow","bell_cast","frost_cast","wind_cast","spark_cast","earth_cast","root_cast","frost_hit","spark_hit","earth_hit","strike","hit","hurt","boom","heal","shield","dash","die","loot","treasure","ui_equip","ui_craft","ui_salvage"]
const WOOD_ROOMS=["The Drowsy Lily","Bramble's Storeroom","Puddle's Brewhouse","The Mill House","The Hearthroot Inn","Rootsong Reading Hall","The Perch Inn","Reeve's Cottage","Netmender's Cottage","Sunleaf Tailor","Moonweave Reading Room","Bellkeeper Cottage","Reedmarket Rest","Willow Archive"]
const STONE_ROOMS=["Charter Hall","Hall of the Crown","Saffron Exchange","Glassbell Foundry","Petalglass Conservatory","House of Many Banners","Golden Freight Hall","Northwatch Observatory","Wayfarer Posthouse","The Skyhall","Windwrights' Guild","Cloudbell Bellhouse","Zephyr Observatory","Driftglass Archive","Tansy's Smithy"]
var next := 0
var last_loot_ms:=-1000
static func step_surface(zone:String)->String:
	if zone in WOOD_ROOMS or zone.ends_with("Lodge") or zone.ends_with("Cabin") or zone.ends_with("Hut"):return "wood"
	if zone in STONE_ROOMS or zone in ["Lebellia","Cloudgrove","Rimeshelf","Storm Crown","Starfall Heights","Lower Survey Landing","Rootside Refuge","Hushbell Hollow","Silt Accord","Brass Archive","Mnemonic Annex","Lantern Vault","Highwind Ridge"]:return "stone"
	if zone in ["Willowmere","Reedmarsh","Glasswater Shore","Lumenwater Trail","Sunken Hollow","Siltbound Vault","Silvervine Cascades"]:return "water"
	if theme_for(zone)=="depths":return "stone"
	return "grass"


## default_bus_layout.tres provides these; this covers a run that loaded without it.
static func ensure_buses() -> void:
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	music.bus = "Music"
	settlement_ambience.bus = "Ambience"
	steps.bus = "SFX"
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		players.append(p)
	# Select shipped samples first; constructing their procedural fallbacks
	# and immediately overwriting them used to cost CPU before the title.
	# Keep the exact authored fallback parameters and key order. An absent
	# sample still takes the old fallback; a present resource follows the
	# identical loader path, never a replacement sound.
	streams = {
		"cast": _adventure_startup_cue("cast", func(): return _tone(520, 880, 0.14, 0.25, 0.0)),
		"arrow": _adventure_startup_cue("arrow", func(): return _tone(900, 300, 0.1, 0.1, 0.5)),
		"bell_cast": _adventure_startup_cue("bell_cast", func(): return _bell(523.0, 0.42, 0.19)),
		"frost_cast": _adventure_startup_cue("frost_cast", func(): return _tone(860, 340, 0.25, 0.16, 0.42)),
		"wind_cast": _adventure_startup_cue("wind_cast", func(): return _tone(420, 1080, 0.21, 0.15, 0.58)),
		"spark_cast": _adventure_startup_cue("spark_cast", func(): return _tone(1120, 210, 0.12, 0.19, 0.60)),
		"earth_cast": _adventure_startup_cue("earth_cast", func(): return _tone(190, 75, 0.24, 0.30, 0.44)),
		"root_cast": _adventure_startup_cue("root_cast", func(): return _tone(340, 560, 0.22, 0.18, 0.32)),
		"frost_hit": _adventure_startup_cue("frost_hit", func(): return _tone(930, 175, 0.18, 0.20, 0.51)),
		"spark_hit": _adventure_startup_cue("spark_hit", func(): return _tone(1150, 95, 0.11, 0.23, 0.70)),
		"earth_hit": _adventure_startup_cue("earth_hit", func(): return _tone(150, 48, 0.22, 0.28, 0.58)),
		"strike": _adventure_startup_cue("strike", func(): return _tone(300, 90, 0.12, 0.2, 0.7)),
		"hit": _adventure_startup_cue("hit", func(): return _tone(220, 70, 0.1, 0.3, 0.45)),
		"hurt": _adventure_startup_cue("hurt", func(): return _tone(160, 60, 0.18, 0.35, 0.3)),
		"boom": _adventure_startup_cue("boom", func(): return _tone(120, 35, 0.45, 0.5, 0.6)),
		"heal": _adventure_startup_cue("heal", func(): return _tone(440, 1050, 0.35, 0.22, 0.0)),
		"shield": _adventure_startup_cue("shield", func(): return _tone(300, 600, 0.3, 0.22, 0.05)),
		"dash": _adventure_startup_cue("dash", func(): return _tone(200, 700, 0.14, 0.15, 0.4)),
		"die": _adventure_startup_cue("die", func(): return _tone(400, 60, 0.35, 0.3, 0.2)),
		"level": _notes([523, 659, 784, 1047], 0.11, 0.25),
		"quest": _notes([659, 784, 988], 0.14, 0.22),
		"ui": _startup_cue("res://art/ui_audio/press.wav", func(): return _bell(659.25, 0.095, 0.075)),
		"ui_page": _startup_cue("res://art/ui_audio/page.wav", func(): return _tone(340, 480, 0.13, 0.055, 0.42)),
		"bell": _bell(392.0, 1.4, 0.3),
		"deny": _startup_cue("res://art/ui_audio/deny.wav", func(): return _tone(180, 150, 0.1, 0.2, 0.0)),
	}
	streams.ui_confirm = _startup_cue("res://art/ui_audio/confirm.wav", func(): return _bell(392.0,.12,.065))
	streams.ui_interact = _startup_cue("res://art/ui_audio/interact.wav", func(): return _bell(392.0,.12,.065))
	# Additional adventure cues retain their identical generic fallback.
	for cue in ADVENTURE_CUES:
		if not streams.has(cue):
			streams[cue]=_adventure_startup_cue(str(cue),func(): return _bell(392.0,.14,.07))
	add_child(music)
	add_child(steps)
	add_child(settlement_ambience)
	if get_parent().has_method("in_combat"):
		add_child(preload("res://scripts/civic_soundscape.gd").new())
	music.stream = _regional_stream("village")
	region_tracks.village = music.stream
	_apply()
	_apply_buses()
	music.play()

func _startup_cue(path:String,fallback:Callable)->AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return fallback.call()

func _adventure_startup_cue(cue:String,fallback:Callable)->AudioStream:
	return _startup_cue("res://art/adventure_audio/"+cue+".wav",fallback)

func _wav(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = samples.size()
	return w

func _tone(f0: float, f1: float, dur: float, amp: float, noise: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f0)
	for i in n:
		var t := float(i) / n
		phase += TAU * lerpf(f0, f1, t) / RATE
		out[i] = (sin(phase) * (1.0 - noise) + rng.randf_range(-1, 1) * noise) * amp * (1.0 - t) * minf(1.0, i / 80.0)
	return _wav(out)

func _notes(freqs: Array, each: float, amp: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for f in freqs:
		for i in int(each * RATE):
			var t: float = i / (each * RATE)
			out.append(sin(TAU * f * i / RATE) * amp * (1.0 - t) * minf(1.0, i / 80.0))
	return _wav(out)

## Struck-bell partials with a slow decay.
func _bell(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for i in int(dur * RATE):
		var t := float(i) / RATE
		var v := sin(TAU * freq * t) + 0.55 * sin(TAU * freq * 2.76 * t) * exp(-t * 2.0) + 0.35 * sin(TAU * freq * 5.4 * t) * exp(-t * 5.0)
		out.append(v * amp * 0.55 * exp(-t * 2.8) * minf(1.0, i / 60.0))
	return _wav(out)

## The Rain Bell: a bell that is deliberately a little crooked (two close, beating partials and a slow wobble).
func _crooked_bell(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for i in int(dur * RATE):
		var t := float(i) / RATE
		var v := sin(TAU * freq * t) + 0.8 * sin(TAU * freq * 1.013 * t) + 0.5 * sin(TAU * freq * 2.52 * t) * exp(-t * 2.2) + 0.3 * sin(TAU * freq * 4.1 * t) * exp(-t * 4.5)
		var wobble := 1.0 + 0.08 * sin(TAU * 3.1 * t)
		out.append(v * amp * 0.4 * wobble * exp(-t * 1.9) * minf(1.0, i / 60.0))
	return _wav(out)

static func theme_for(zone: String) -> String:
	if zone=="Festival of the Winds":return "cloudgrove_festival"
	if zone=="Lebellia":return "lebellia_royal"
	if zone in ["The Hearthroot Inn","Charter Hall","Rootsong Reading Hall","Hall of the Crown","Saffron Exchange","Glassbell Foundry","Petalglass Conservatory","House of Many Banners","Golden Freight Hall","Northwatch Observatory","Wayfarer Posthouse"]:return "lebellia_chamber"
	if zone=="Great Plains — Outer Watch":return "plains_outer_watch"
	if zone in ["Windgrass Reach","Briarwood Commons","Highwind Ridge"]:return "plains_windgrass"
	if zone in ["Rootside Refuge","Silt Accord"]:return "root_hearth"
	if zone in ["Lower Survey Landing","Lumenwater Trail"]:return "root_water"
	if zone=="Hushbell Hollow":return "root_memorial"
	if zone in ["Brass Archive","Mnemonic Annex","Lantern Vault"]:return "root_machine"
	if zone in ["Heartroot Walk","Silkweaver Terrace","Crownseed Orchards","Northwatch Highlands","Silvervine Cascades","Goldenbough Fields","Deepbark Hollow","Mossveil Grove","Amberway Crossing","Moonquill Woods"]:return "lebellia"
	if zone=="Cloudgrove":return "cloudgrove"
	if zone=="Willowmere":
		return "willowmere"
	if zone in ["Reedmarsh","Weeping Roots","Fogwood","Glasswater Shore"]:
		return "wetland"
	if zone in ["Cloudgrove","Starfall Heights","Rimeshelf","Storm Crown"]:
		return "heights"
	if zone in ["Emberdeep","The Silent Root","Hollow Belfry","Sunken Hollow","Amber Vault","Glass Caverns","Cinder Forge","Skyroot Undercroft","Unrung Deep","Bell Tower","Siltbound Vault"]:
		return "depths"
	return "village"

func _regional_stream(key:String)->AudioStream:
	var path:String=SETTLEMENT_TRACKS.get(key,"")
	if path!="" and ResourceLoader.exists(path):
		var stream:AudioStreamOggVorbis=load(path)
		if stream!=null:
			stream.loop=true
			return stream
	return _ambient(key)

func _ambient(key := "village") -> AudioStreamWAV:
	var melody: Array = REGION_THEMES.get(key, REGION_THEMES.village)
	var out := PackedFloat32Array()
	var each := int((1.2 if key=="village" or key.begins_with("root_") else 0.6) * RATE)
	for k in melody.size():
		for i in each:
			var t := float(i) / each
			var env := sin(PI * t)
			var pad := sin(TAU * (110.0 if key=="village" else melody[0]*0.5) * (k * each + i) / RATE) * 0.04 * sin(PI * float(k*each+i)/(melody.size()*each))
			var extra:=0.0
			if key.begins_with("root_"):
				var t_sec:=float(i)/RATE
				extra=(sin(TAU*melody[k]*1.5*t_sec)*.028+sin(TAU*melody[k]*2.76*t_sec)*.012*exp(-t_sec*3.0))*env
			out.append(pad + sin(TAU * melody[k] * i / RATE) * 0.07 * env + sin(TAU * melody[k] * 2.0 * i / RATE) * 0.015 * env + extra)
	return _wav(out, true)

const WORLD_BEDS := {
	"Bramble Memory Archive":"seedways",
	"Starweft Sunken Orrery":"celestial_works",
	"Shellsong Ancient Cistern":"submerged_histories",
	"Wickbun Sanctuary":"seedways",
	"Starpip Observatory Nest":"celestial_works",
	"Inknewt Quiet Pool":"submerged_histories",

	"Seedroot Burrow":"seedways",
	"Starweft Echo Vault":"celestial_works",
	"Shellsong Flood Grotto":"submerged_histories",
	"Bramblebrook Keeper's Cabin":"village",
	"Cloverbell Seed Pavilion":"village",
	"Oldroot Wayside Shrine":"village",
	"Aetherfern Windhouse":"cloudgrove",
	"Starweft Lens Tower":"cloudgrove",
	"Nimbus Wayfarer's Camp":"cloudgrove",
	"Moonreed Reedweaver's Hut":"willowmere",
	"Shellsong Shellhouse":"willowmere",
	"Tideglass Stilt Retreat":"willowmere",
	"The Seedroot Underway":"weeping",
	"The Suspended Root Gallery":"tower",
	"The Tidebound Root Cellar":"lumenwater",

 "Orchard Boughs": "orchard",
 "Rimeshelf": "rimeshelf",
 "Weeping Roots": "weeping",
 "Fogwood": "fogwood",
 "Bell Tower": "tower",
 "Storm Crown": "storm",
 "Reedmarsh": "reedmarsh",
 "Amber Fields": "amber",
 "Glasswater Shore": "glasswater",
 "Emberdeep": "emberdeep",
 "Starfall Heights": "starfall",
 "The Silent Root": "silent",
 "Lower Survey Landing": "landing",
 "Hushbell Hollow": "hushbell",
 "Silt Accord": "accord",
 "Lumenwater Trail": "lumenwater",
 "Brass Archive": "archive",
 "Mnemonic Annex": "annex",
 "Lantern Vault": "vault",
 "Great Plains — Outer Watch": "outerwatch",
 "Windgrass Reach": "windgrass",
 "Briarwood Commons": "briarwood",
 "Highwind Ridge": "highwind",
 "Hollow Belfry": "tower",
 "Sunken Hollow": "reedmarsh",
 "Amber Vault": "amber",
 "Glass Caverns": "glasswater",
 "Cinder Forge": "emberdeep",
 "Skyroot Undercroft": "cloudgrove",
 "Unrung Deep": "silent",
 "Siltbound Vault": "lumenwater",
 "The Drowsy Lily": "village",
 "Bramble's Storeroom": "village",
 "Tansy's Smithy": "emberdeep",
 "Puddle's Brewhouse": "village",
 "The Mill House": "village",
 "Reedmarsh Lodge": "reedmarsh",
 "Amber Lodge": "amber",
 "Glasswater Lodge": "glasswater",
 "Emberdeep Lodge": "emberdeep",
 "Starfall Lodge": "starfall",
 "Last Lantern Lodge": "silent",
 "The Skyhall": "cloudgrove",
 "Windwrights' Guild": "cloudgrove",
 "The Perch Inn": "cloudgrove",
 "Reeve's Cottage": "cloudgrove",
 "Netmender's Cottage": "cloudgrove",
 "Dewdrift Conservatory": "cloudgrove",
 "Cloudbell Bellhouse": "cloudgrove",
 "Kitefen Atelier": "cloudgrove",
 "Zephyr Observatory": "starfall",
 "Driftglass Archive": "cloudgrove", "Grand Academy of Wisdom": "cloudgrove", "Lenswright Laboratory": "cloudgrove", "Windscript Scriptorium": "cloudgrove", "Hall of the Five Orders": "cloudgrove", "Astral Proving Grounds": "cloudgrove", "Grandmaster Sanctum": "cloudgrove", "Palace of the Eternal Scholars": "cloudgrove", "Forbidden Library": "cloudgrove", "Aerie Commons": "cloudgrove", "Windwright Exchange": "cloudgrove", "Celestial Harbor": "cloudgrove", "Hanging Gardens": "cloudgrove", "Royal Aerie": "cloudgrove", "Festival of the Winds": "cloudgrove", "Skyroot Memory Archive": "cloudgrove", "Forgotten Citadel": "cloudgrove", "Lapis Hearth": "cloudgrove", "Sage House": "cloudgrove", "Silkwind Row": "cloudgrove",
 "Sunleaf Tailor": "village",
 "Moonweave Reading Room": "cloudgrove",
 "Reedwatch House": "reedmarsh",
 "Amber Seedbank": "amber",
 "Silverwind Herbarium": "cloudgrove",
 "Bellkeeper Cottage": "willowmere",
 "Reedmarket Rest": "willowmere",
 "Willow Archive": "willowmere"
}
static func settlement_bed_for(zone:String)->String:
	if zone=="Lebellia" or zone in ["The Hearthroot Inn","Charter Hall","Rootsong Reading Hall","Hall of the Crown","Saffron Exchange","Glassbell Foundry","Petalglass Conservatory","House of Many Banners","Golden Freight Hall","Northwatch Observatory","Wayfarer Posthouse"]:return "lebellia_royal"
	match zone:
		"Chimecross":return "village"
		"Heartroot Walk","Silkweaver Terrace","Crownseed Orchards","Northwatch Highlands","Silvervine Cascades","Goldenbough Fields","Deepbark Hollow","Mossveil Grove","Amberway Crossing","Moonquill Woods":return "lebellia"
		"Willowmere":return "willowmere"
		"Cloudgrove":return "cloudgrove"
		"Rootside Refuge":return "root_hearth"
	return WORLD_BEDS.get(zone,"")

func set_region(zone: String) -> void:
	requested_bed=settlement_bed_for(zone)
	requested_region = theme_for(zone)
	_select_region("campaign_finale" if finale_music else (festival_region if festival_region!="" else requested_region))

func set_festival(key:String)->void:
	if key==festival_region:return
	festival_region=key
	_select_region("campaign_finale" if finale_music else (festival_region if festival_region!="" else requested_region))

func set_finale_music(on:bool)->void:
	if finale_music==on:return
	finale_music=on
	_select_region("campaign_finale" if finale_music else (festival_region if festival_region!="" else requested_region))

func _select_region(key:String)->void:
	if key==pending_region:
		if not fading_out:
			var bed:String="" if finale_music else requested_bed
			if bed!=active_bed:_select_settlement_bed(bed)
		return
	pending_region=key
	fading_out=key!=region_key
	if not fading_out:
		var bed:String="" if finale_music else requested_bed
		if bed!=active_bed:_select_settlement_bed(bed)

func _apply_buses() -> void:
	for bus in BUSES:
		var level: float = bus_volume[bus] * (1.0 if bus == "SFX" else duck)
		var index := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.0001, level)))
		AudioServer.set_bus_mute(index, level <= 0.0)

func set_bus_volume(bus: String, v: float) -> void:
	bus_volume[bus] = clampf(v, 0.0, 1.0)
	_apply_buses()

## How low music and ambience should sit right now.
func duck_target() -> float:
	var target := DUCK_STINGER if stinger_time > 0.0 else 1.0
	var game := get_parent()
	if game != null and game.has_method("in_combat") and bool(game.get("started")) and is_instance_valid(game.get("player")):
		if game.in_combat():
			target = minf(target, DUCK_COMBAT)
		var hud: Variant = game.get("hud")
		if is_instance_valid(hud) and is_instance_valid(hud.dialog_panel) and hud.dialog_panel.visible:
			target = minf(target, DUCK_DIALOG)
	return target

func update_duck(delta: float) -> void:
	stinger_time = maxf(0.0, stinger_time - delta)
	_duck_poll -= delta
	if _duck_poll <= 0.0:
		_duck_poll = 0.2
		_duck_target = duck_target()
	if duck == _duck_target:
		return
	# Down quickly so the cue is heard, back up gently.
	duck = move_toward(duck, _duck_target, delta * (4.0 if _duck_target < duck else 0.9))
	_apply_buses()

func _process(delta: float) -> void:
	update_duck(delta)
	if fading_out:
		fade = maxf(0.0, fade - delta * 2.5)
		_apply()
		if fade <= 0.0:
			if not region_tracks.has(pending_region):
				# Keep only the original loop and the current regional loop.
				for key in region_tracks.keys():
					if key != "village":
						region_tracks.erase(key)
				region_tracks[pending_region] = _regional_stream(pending_region)
			region_key = pending_region
			music.stream = region_tracks[region_key]
			music.play()
			_select_settlement_bed("" if finale_music else requested_bed)
			fading_out = false
		_apply()
	elif fade < 1.0:
		fade = minf(1.0,fade + delta * 1.8)
		_apply()

func footstep(zone: String) -> void:
	var key:="step_"+step_surface(zone)
	if not streams.has(key):
		var path:="res://art/adventure_audio/"+key+".wav"
		streams[key]=load(path) if ResourceLoader.exists(path) else _tone(250,90,.075,.09,.75)
	steps.stream=streams[key]
	steps.volume_db=linear_to_db(maxf(.0001,volume*.45))
	steps.pitch_scale=randf_range(.94,1.06)
	steps.play()

func _select_settlement_bed(key:String)->void:
	active_bed=key
	settlement_ambience.stop()
	settlement_ambience.stream=null
	var path:String=SETTLEMENT_BEDS.get(key,"")
	if path=="" or not ResourceLoader.exists(path):return
	var bed:=load(path) as AudioStreamOggVorbis
	if bed==null:return
	bed.loop=true
	settlement_ambience.stream=bed
	_apply()
	settlement_ambience.play()

func _apply() -> void:
	music.volume_db = linear_to_db(maxf(0.0001, volume * fade if music_on else 0.0))
	# Subtle ambience follows the same master volume, regional fade and music mute.
	settlement_ambience.volume_db = linear_to_db(maxf(0.0001,volume*fade*.42 if music_on else 0.0))

func set_volume(v: float) -> void:
	# Clamp like set_bus_volume: a corrupt save's volume must not become
	# linear_to_db(999) of gain.
	volume = clampf(v, 0.0, 1.0)
	_apply()

func set_music(on: bool) -> void:
	music_on = on
	_apply()

func play(name: String) -> void:
	if players.is_empty() or (name.begins_with("ui") and not ui_enabled):
		return
	# Two short reaction cues generated on first use, not during game startup.
	if not streams.has(name):
		match name:
			"steamveil":streams[name]=_notes([523.0,698.5,932.3],.075,.18)
			"cinderwind":streams[name]=_notes([392.0,587.3,784.0],.065,.20)
			"refuge_rest":streams[name]=_notes([196.0,246.94,293.66],.18,.085)
			"refuge_exchange":streams[name]=_notes([293.66,392.0,493.88],.085,.09)
			"refuge_archive":streams[name]=_bell(392.0,.42,.09)
			"underroot_line":streams[name]=_tone(196.0,293.66,.22,.085,.12)
			"underroot_disc":streams[name]=_notes([146.83,220.0],.13,.09)
			"underroot_ring":streams[name]=_bell(440.0,.45,.095)
			"regional_seam":streams[name]=_tone(205.0,92.0,.22,.12,.25)
			"regional_glider":streams[name]=_tone(310.0,720.0,.16,.10,.68)
			"regional_globe":streams[name]=_bell(585.0,.32,.12)
			"regional_drum":streams[name]=_tone(168.0,98.0,.13,.16,.21)
			"regional_root":streams[name]=_notes([130.8,196.0,246.94],.11,.13)
			"regional_hoof":streams[name]=_tone(130.0,59.0,.29,.15,.25)
			"regional_stones":streams[name]=_notes([460.0,390.0,325.0],.06,.11)
			"regional_storm_feather":streams[name]=_tone(178.0,510.0,.22,.12,.79)
			"regional_ripples":streams[name]=_notes([588.0,663.0,479.0],.075,.10)
			"regional_hedges":streams[name]=_tone(345.0,180.0,.21,.10,.58)
			"regional_veins":streams[name]=_notes([138.6,207.7,311.1],.13,.115)
			"regional_dust":streams[name]=_tone(250.0,125.0,.21,.10,.76)
			"unaa_awake":streams[name]=_notes([261.63,392.0,523.25,659.25],.19,.13)
			"rain_bell":streams[name]=_crooked_bell(523.25,1.9,.3)
			_:return
	if name=="loot":
		var now:=Time.get_ticks_msec()
		if now-last_loot_ms<180:return
		last_loot_ms=now
	if STINGERS.has(name):
		stinger_time = maxf(stinger_time, STINGERS[name])
		_duck_poll = 0.0
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = streams[name]
	p.volume_db = linear_to_db(maxf(0.0001, volume))
	p.pitch_scale = randf_range(0.985, 1.015) if name.begins_with("ui") or name=="deny" else randf_range(0.94, 1.06)
	p.play()
