extends RefCounted
## Third and fourth tactical action for every advancement, and two late-base actions.
## Existing IDs 0..23 are preserved; new base IDs 24..25, branch IDs 26..43.

const BASE := {
	"bellstaff": [{"name": "Cradle Song", "kind": "heal", "cost": 18, "cd": 10.0, "tip": "Cradle Song is a setup technique: mend a wounded ally.", "amount": 76},{"name": "Bellflower Field", "kind": "resonance", "cost": 22, "cd": 15.0, "tip": "Bellflower Field is a follow-up technique: plant a healing and harming bell.", "dmg": 11, "amount": 13, "radius": 3.5, "ticks": 4}],
	"bow": [{"name": "Reed Barrage", "kind": "chain", "cost": 18, "cd": 9.0, "tip": "Reed Barrage is a setup technique: link pressure across nearby foes.", "dmg": 29, "jumps": 4, "range": 11.0, "status": "slow", "dur": 1.8, "style": "arrow"},{"name": "Thistle Step", "kind": "dash", "cost": 16, "cd": 6.0, "tip": "Thistle Step is a follow-up technique: reposition out of danger.", "distance": 5.8}],
	"blades": [{"name": "Ringing Feint", "kind": "strike", "cost": 18, "cd": 6.0, "tip": "Ringing Feint is a setup technique: open one enemy to punishment.", "dmg": 52, "range": 3.1, "status": "break", "dur": 1.8},{"name": "Sparkskip", "kind": "dash", "cost": 16, "cd": 6.0, "tip": "Sparkskip is a follow-up technique: reposition out of danger.", "distance": 5.8}],
	"hammer": [{"name": "Boulder Toss", "kind": "blast", "cost": 18, "cd": 11.0, "tip": "Boulder Toss is a setup technique: control a patch of ground.", "dmg": 33, "range": 9.5, "radius": 3.5, "delay": 0.5, "status": "slow", "dur": 1.8},{"name": "Mossguard", "kind": "shield", "cost": 22, "cd": 11.0, "tip": "Mossguard is a follow-up technique: raise a personal ward.", "amount": 83}],
	"windhook": [{"name": "Whirling Hook", "kind": "pull", "cost": 18, "cd": 10.0, "tip": "Whirling Hook is a setup technique: draw foes into your reach.", "dmg": 36, "radius": 5.2, "status": "slow", "dur": 1.8},{"name": "Rime Gust", "kind": "blast", "cost": 22, "cd": 11.0, "tip": "Rime Gust is a follow-up technique: control a patch of ground.", "dmg": 33, "range": 9.5, "radius": 3.5, "delay": 0.5, "status": "slow", "dur": 1.8}],
}

const BRANCH := {
	"choirsage": [{"name": "Warm Refrain", "kind": "resonance"},{"name": "Dawn Mercy", "kind": "party_heal"}],
	"seraph_cantor": [{"name": "Angel Shelter", "kind": "party_shield"},{"name": "Heaven Answer", "kind": "party_heal"}],
	"tidal_oracle": [{"name": "Welling Circle", "kind": "resonance"},{"name": "Riverlight", "kind": "heal"}],
	"dawnwarden": [{"name": "Morning Rampart", "kind": "party_shield"},{"name": "Sunrise Repulse", "kind": "nova"}],
	"sunbulwark": [{"name": "Halo Brace", "kind": "shield"},{"name": "Dawnbreak Toll", "kind": "nova"}],
	"lightsworn": [{"name": "Solstice Vault", "kind": "leap"},{"name": "Brightbrand", "kind": "strike"}],
	"starchime": [{"name": "Star Thread", "kind": "chain"},{"name": "Astral Shard", "kind": "bolt"}],
	"comet_herald": [{"name": "Meteor Wake", "kind": "blast"},{"name": "Comet Spear", "kind": "bolt"}],
	"nova_weaver": [{"name": "Starlit Matrix", "kind": "blast"},{"name": "Celestial Chain", "kind": "chain"}],
	"gloamstalker": [{"name": "Quarry Whisper", "kind": "bolt"},{"name": "Underbrush Step", "kind": "dash"}],
	"nightfeather": [{"name": "Dusk Needle", "kind": "bolt"},{"name": "Ghost Quiver", "kind": "chain"}],
	"thornwarden": [{"name": "Thorntrap", "kind": "blast"},{"name": "Living Palisade", "kind": "party_shield"}],
	"skysplitter": [{"name": "Thunder Shaft", "kind": "bolt"},{"name": "Horizon Splinter", "kind": "chain"}],
	"heavenpiercer": [{"name": "Needle of Sky", "kind": "bolt"},{"name": "Rift Quiver", "kind": "blast"}],
	"stormfletcher": [{"name": "Skyhail", "kind": "blast"},{"name": "Cloudline Dash", "kind": "dash"}],
	"echowarden": [{"name": "Singing Arrow", "kind": "chain"},{"name": "Hedgerow Well", "kind": "resonance"}],
	"harmonist": [{"name": "Far Hymn", "kind": "party_heal"},{"name": "Rootbound Burst", "kind": "blast"}],
	"windchanter": [{"name": "Whistling Pinion", "kind": "chain"},{"name": "Tailwind Step", "kind": "dash"}],
	"mistleaper": [{"name": "Mistshard", "kind": "bolt"},{"name": "Veilstep", "kind": "dash"}],
	"veilwalker": [{"name": "Mirror Cuts", "kind": "nova"},{"name": "Ghost Advance", "kind": "charge"}],
	"phantom_tide": [{"name": "Undertow Murmur", "kind": "pull"},{"name": "Mistbound Halo", "kind": "shield"}],
	"hushfang": [{"name": "Hushmark", "kind": "strike"},{"name": "Quiet Pursuit", "kind": "charge"}],
	"deathbell": [{"name": "Final Whisper", "kind": "strike"},{"name": "Last Knell", "kind": "charge"}],
	"shadowclapper": [{"name": "Shatterstep", "kind": "dash"},{"name": "Flicker Chain", "kind": "chain"}],
	"stormdancer": [{"name": "Thunder Dance", "kind": "chain"},{"name": "Bright Rush", "kind": "charge"}],
	"thunder_regent": [{"name": "Storm Sigil", "kind": "blast"},{"name": "Crown Arc", "kind": "chain"}],
	"sparkblade": [{"name": "Conductive Aegis", "kind": "shield"},{"name": "Flashblade", "kind": "strike"}],
	"great_toller": [{"name": "Sentinel Bell", "kind": "shield"},{"name": "Gatecrash", "kind": "charge"}],
	"belfry_colossus": [{"name": "Rooted Tower", "kind": "party_shield"},{"name": "Towerfall", "kind": "nova"}],
	"oathkeeper": [{"name": "Vow of Dawn", "kind": "party_heal"},{"name": "Oathshield", "kind": "party_shield"}],
	"knellbreaker": [{"name": "Sundering Arc", "kind": "strike"},{"name": "Gravel Storm", "kind": "blast"}],
	"worldringer": [{"name": "Faultline", "kind": "blast"},{"name": "Earthsong Break", "kind": "nova"}],
	"ironclapper": [{"name": "Iron Mark", "kind": "strike"},{"name": "Anvil Leap", "kind": "leap"}],
	"hearthringer": [{"name": "Warm Hearth", "kind": "resonance"},{"name": "Ember Ward", "kind": "shield"}],
	"emberchoir": [{"name": "Cinder Hymn", "kind": "resonance"},{"name": "Furnace Wave", "kind": "nova"}],
	"warbanner": [{"name": "Rally Banner", "kind": "party_shield"},{"name": "Marching Bell", "kind": "resonance"}],
	"galebinder": [{"name": "Wind Snare", "kind": "pull"},{"name": "Squall Knots", "kind": "blast"}],
	"maelstrom": [{"name": "Current Coil", "kind": "pull"},{"name": "Stormbound Arc", "kind": "chain"}],
	"frostweaver": [{"name": "Snowbound Circle", "kind": "blast"},{"name": "Winter Shelter", "kind": "party_shield"}],
	"skyreaver": [{"name": "Aerial Hook", "kind": "leap"},{"name": "Hook Rend", "kind": "strike"}],
	"heavenfall": [{"name": "Falling Stars", "kind": "blast"},{"name": "Heavenbreak", "kind": "leap"}],
	"chainmaster": [{"name": "Hookchain", "kind": "pull"},{"name": "Steel Reap", "kind": "strike"}],
	"zephyr": [{"name": "Windwhirl", "kind": "nova"},{"name": "Feather Escape", "kind": "dash"}],
	"tempest_dancer": [{"name": "Cyclone Steps", "kind": "leap"},{"name": "Spiralling Gale", "kind": "nova"}],
	"cloudmonk": [{"name": "Quiet Spring", "kind": "heal"},{"name": "Stillwind Aegis", "kind": "party_shield"}],
}

static func extra_base(cls: String, slot: int) -> Dictionary:
	if not BASE.has(cls) or slot < 0 or slot >= 2:
		return {}
	return BASE[cls][slot].duplicate(true)

static func branch_art(cls: String, branch: Dictionary, slot: int, level: int) -> Dictionary:
	var id: String = str(branch.get("id", ""))
	if not BRANCH.has(id) or slot < 0 or slot >= 2:
		return {}
	var sketch: Dictionary = BRANCH[id][slot]
	return _make(str(sketch.name), str(sketch.kind), cls, level, slot)

static func _make(name: String, kind: String, cls: String, level: int, stage: int) -> Dictionary:
	var high: bool = level >= 40
	var cost_factor: float = 1.0 if stage == 0 else 1.22
	var a := {"name": name, "kind": kind, "cost": roundi((32.0 if high else 18.0) * cost_factor), "cd": 15.0 if high else 9.0, "tip": name + " is a " + ("follow-up" if stage else "setup") + " technique."}
	match kind:
		"bolt":
			a.merge({"dmg": 93 if high else 43, "range": 15.5 if high else 12.0, "cd": 9.0 if high else 6.0}, true)
		"chain":
			a.merge({"dmg": 59 if high else 29, "jumps": 6 if high else 4, "range": 14.0 if high else 11.0, "cd": 13.0 if high else 9.0}, true)
		"blast":
			a.merge({"dmg": 64 if high else 33, "range": 12.0 if high else 9.5, "radius": 4.4 if high else 3.5, "delay": 0.5, "cd": 15.0 if high else 11.0}, true)
		"nova":
			a.merge({"dmg": 82 if high else 40, "radius": 4.4 if high else 3.4, "cd": 14.0 if high else 9.0}, true)
		"strike":
			a.merge({"dmg": 106 if high else 52, "range": 3.1, "cd": 10.0 if high else 6.0}, true)
		"charge":
			a.merge({"dmg": 101 if high else 48, "range": 8.5 if high else 6.5, "cd": 13.0 if high else 9.0}, true)
		"leap":
			a.merge({"dmg": 99 if high else 44, "distance": 8.0 if high else 6.5, "radius": 3.6 if high else 2.8, "cd": 14.0 if high else 10.0}, true)
		"pull":
			a.merge({"dmg": 70 if high else 36, "radius": 6.6 if high else 5.2, "cd": 14.0 if high else 10.0}, true)
		"dash":
			a.merge({"distance": 7.2 if high else 5.8, "cd": 7.0 if high else 6.0}, true)
		"shield":
			a.merge({"amount": 156 if high else 83, "cd": 15.0 if high else 11.0}, true)
		"party_shield":
			a.merge({"amount": 118 if high else 61, "cd": 22.0 if high else 17.0}, true)
		"heal":
			a.merge({"amount": 142 if high else 76, "cd": 16.0 if high else 10.0}, true)
		"party_heal":
			a.merge({"amount": 114 if high else 63, "cd": 24.0 if high else 17.0}, true)
		"resonance":
			a.merge({"dmg": 22 if high else 11, "amount": 26 if high else 13, "radius": 4.4 if high else 3.5, "ticks": 5 if high else 4, "cd": 19.0 if high else 15.0}, true)
		_:
			return {}
	if kind in ["strike", "charge", "bolt", "chain", "blast", "nova", "pull", "leap"]:
		a["status"] = "break" if kind in ["strike", "charge", "bolt"] else "slow"
		a["dur"] = 2.4 if high else 1.8
	if cls == "bow" and kind in ["bolt", "chain", "blast"]:
		a["style"] = "arrow"
	var details: Array[String] = []
	for key in ["dmg", "amount", "radius", "range", "distance", "jumps", "ticks"]:
		if a.has(key):
			details.append("%s: %s" % [{"dmg": "Damage", "amount": "Healing / ward", "radius": "Radius", "range": "Reach", "distance": "Travel", "jumps": "Targets", "ticks": "Pulses"}[key], str(a[key])])
	if a.has("status"):
		details.append("%s for %ss" % [str(a.status).capitalize(), str(a.dur)])
	a.tip = "%s. %s." % [name, "; ".join(details)]
	return a
