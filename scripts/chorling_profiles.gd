## Tamer reference and bonuses. The existing Data entry owns each critter's
## name, sprite identifier, color, and wild spawn; this table owns its kit.
const Data := preload("res://scripts/data.gd")
const LivingWorld := preload("res://scripts/living_world.gd")
const Names := preload("res://scripts/player_name.gd")

const PROFILES := {
	"lilychime":{"role":"Battle resource support","skill":"Lilyglass Echo","active":"During combat, restores 12% maximum mana when your mana is below half.","passive":"Stillwater Shell: 3% additional damage resistance.","clue":"Restore the Listening Waters in Lilyglass Fen, then offer a Dewberry near the return skiff.","stat":"ward","amount":.03},
	"drizzlet": {"role": "Ranged control", "skill": "Rain Spit",
		"active": "Spits an icy water jet at an engaged foe, dealing damage and slowing it.",
		"passive": "Flowing Breath: skills cost 6% less.",
		"clue": "Look for it near the muddy paths in the western Weeping Roots.", "stat": "cost", "amount": 0.06},
	"puffernote": {"role": "Mobility support", "skill": "Gust Guard",
		"active": "Puffs a small wind shield around you after a hit, while enemies are nearby.",
		"passive": "Tailwind: move 20% faster.",
		"clue": "Find it in Orchard Boughs, north of the path east from Chimecross.", "stat": "chorling_speed", "amount": 0.2},
	"mossbell": {"role": "Party healer", "skill": "Mossmend",
		"active": "Heals the living party member with the lowest percentage of health.",
		"passive": "Rooted Heart: 8% more maximum health.",
		"clue": "Search the western side of Weeping Roots, southwest of Drizzlet.", "stat": "hp", "amount": 0.08},
	"hushcap": {"role": "Stealth and peel", "skill": "Hushing Spores",
		"active": "Briefly staggers up to three engaged foes close to you without dealing damage.",
		"passive": "Quiet Steps: enemies notice the party at half their normal distance.",
		"clue": "Look in the Fogwood, northeast of Chimecross across the stream.", "stat": "chorling_aggro", "amount": -0.5},
	"cindersong": {"role": "Sustained offense", "skill": "Ember Peck",
		"active": "Pecks engaged foes with frequent bursts of fire.",
		"passive": "Kindled Note: 5% more skill power.",
		"clue": "Find it on the northwestern trails of Rimeshelf.", "stat": "power", "amount": 0.05},
	"knockroot": {"role": "Defense and armor break", "skill": "Rootknock",
		"active": "A heavy blow stuns one foe and makes it take more damage for a short time.",
		"passive": "Bark Guard: 6% additional damage resistance.",
		"clue": "Search the eastern Weeping Roots, beyond its center paths.", "stat": "ward", "amount": 0.06},
	"thundersnoot": {"role": "Burst offense", "skill": "Thunder Sneeze",
		"active": "Calls a strong lightning strike on a long cooldown.",
		"passive": "Quick Spark: skill cooldowns are 5% shorter.",
		"clue": "Look for it in the northern Storm Crown past the eastern roads.", "stat": "haste", "amount": 0.05},
	"glimmermoth": {"role": "Area exposure", "skill": "Glimmer Dust",
		"active": "Reveals weaknesses in a group of nearby foes so they take more damage.",
		"passive": "Keen Light: 4 percentage points of additional critical chance.",
		"clue": "Search the orchard's northwestern edge, not far past Chimecross.", "stat": "crit", "amount": 0.04},
}

static func info(id: String) -> Dictionary:
	if not PROFILES.has(id):
		return {}
	var profile: Dictionary = PROFILES[id].duplicate()
	profile.name = Data.CHORLINGS[id].name
	profile.color = Data.CHORLINGS[id].color
	return profile

## Only the active *befriended* companion applies a bonus.
static func bonus(flags: Dictionary, key: String) -> float:
	var id: Variant = flags.get("companion", "")
	var owned: Variant = flags.get("chorlings", [])
	if not (id is String and owned is Array and id in owned and PROFILES.has(id)):
		return 0.0
	var profile: Dictionary = PROFILES[id]
	return float(profile.amount)*(1.2 if LivingWorld.evolved(flags,id) else 1.0) if profile.stat == key else 0.0

const COOLDOWNS := {"drizzlet":4.0,"puffernote":10.0,"mossbell":5.0,"hushcap":9.0,"cindersong":1.6,"knockroot":7.0,"thundersnoot":9.0,"glimmermoth":6.0,"lilychime":12.0}
const BOND_CAP := 30
static func bond(flags:Dictionary,id:String)->int:
	var data:Variant=flags.get("chorling_bond",{})
	return clampi(int(data.get(id,0)),0,BOND_CAP) if data is Dictionary else 0
static func normalize(flags:Dictionary)->void:
	var owned:Array=[]
	for id in flags.get("chorlings",[]):
		if PROFILES.has(id) and not id in owned:
			owned.append(id)
	var bonds:Dictionary={}
	for id in owned:
		if bond(flags,id)>0:
			bonds[id]=bond(flags,id)
	var names:Dictionary={}
	for id in owned:
		var nick:=nickname(flags,id)
		if nick!="":
			names[id]=nick
	flags.chorlings=owned
	flags.chorling_bond=bonds
	flags.chorling_names=names
	flags.chorling_stance=stance(flags)
	if not flags.get("companion","") in owned:
		flags.companion=""
## Player-chosen nickname for a befriended Chorling; species name otherwise.
static func nickname(flags:Dictionary,id:String)->String:
	var data:Variant=flags.get("chorling_names",{})
	if not data is Dictionary or id not in flags.get("chorlings",[]):
		return ""
	var raw:Variant=data.get(id,"")
	var name:String=Names.clean(raw) if raw is String else ""
	return name if Names.valid(name) else ""
static func display_name(flags:Dictionary,id:String)->String:
	var nick:=nickname(flags,id)
	if nick!="":
		return nick
	return str(Data.CHORLINGS[id].name) if Data.CHORLINGS.has(id) else id
static func rank(flags:Dictionary,id:String)->String:
	var n:=bond(flags,id)
	return "Kindred" if n>=30 else ("Trusted" if n>=10 else "New friend")
static func record_assist(flags:Dictionary,id:String)->bool:
	if not id in flags.get("chorlings",[]) or flags.get("companion","")!=id or bond(flags,id)>=BOND_CAP:
		return false
	if not flags.get("chorling_bond",null) is Dictionary:
		flags.chorling_bond={}
	flags.chorling_bond[id]=bond(flags,id)+1
	return true
static func stance(flags:Dictionary)->String:
	return "manual" if flags.get("chorling_stance","auto")=="manual" else "auto"

static func speed(flags: Dictionary) -> float:
	return 1.0 + bonus(flags, "chorling_speed")

static func aggro(flags: Dictionary) -> float:
	return 1.0 + bonus(flags, "chorling_aggro")
