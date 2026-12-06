## Prints fight numbers for typical builds:  godot --headless --path . -- --balance
const Items := preload("res://scripts/items.gd")
const Data := preload("res://scripts/data.gd")

const SLOTS := ["head", "gloves", "boots", "cloak", "amulet", "ring", "charm", "bell"]
## name, calling, level, gear tier (-1 none), enemy, enemy level
const CASES := [
	["new keeper", "bellstaff", 1, -1, "imp", 1], ["new bruiser", "hammer", 1, -1, "imp", 1],
	["early, copper", "blades", 5, 0, "golem", 5], ["mid, silver", "blades", 10, 1, "golem", 9],
	["end, chorus", "blades", 20, 2, "golem", 8], ["far: marsh 14", "blades", 14, 1, "golem", 12], ["far: ember 30", "blades", 30, 3, "golem", 28], ["far: root 44", "blades", 44, 4, "golem", 42],
	["Belfry 5 boss", "blades", 10, 1, "boss", 10],
	["Belfry 15 boss", "blades", 20, 2, "rimewarden", 25], ["Belfry 30 boss", "blades", 20, 2, "boss", 32],
]

static func dress(game: Node, cls: String, level: int, tier: int) -> void:
	game.choose_class(cls)
	var p: Node = game.player
	p.builds = {}
	p.level = level
	game.flags.gear = {}
	game.flags.mastery = {}
	game.flags.murmurs = []
	game.ensure_gear()
	var main: String = {"bellstaff": "spirit", "bow": "agility", "blades": "might", "hammer": "might", "windhook": "might"}[cls]
	var free: int = p.Skills.attr_points(p.build(), level)
	p.Skills.add_attr(p.build(), level, main, free * 2 / 3)
	p.Skills.add_attr(p.build(), level, "vigor", p.Skills.attr_points(p.build(), level))
	if tier >= 0:
		for slot in SLOTS:
			var id := "%s_%d" % [slot, tier]
			if Items.ITEMS.has(id):
				game.flags.gear[slot] = id
		for slot in ["weapon", "armour"]:
			var worn: String = game.flags.gear[slot]
			game.flags.gear[slot] = worn.left(-1) + str(tier)
	p.refresh_stats()
	p.hp = p.max_hp

static func run(game: Node) -> void:
	game.new_game("bellstaff")
	var p: Node = game.player
	print("case                 | hp    | resist | crit | kill secs | blows to fall")
	for c in CASES:
		dress(game, c[1], c[2], c[3])
		var a: Dictionary = p.scaled("0")
		var e: Dictionary = Data.ENEMIES[c[4]]
		var crit: float = minf(1.0, p.bonus("crit") + 0.01 * p.attr("agility"))
		var dps: float = a.dmg * p.power() * (1.0 + 0.75 * crit) / maxf(0.2, a.cd)
		var foe_hp: float = e.hp * Data.foe_hp_mult(c[5], e.has("guardian"))
		var blow: float = e.dmg * Data.foe_dmg_mult(c[5]) * (1.0 - p.bonus("ward"))
		print("%-20s | %5d | %5d%% | %3d%% | %9.1f | %13.1f" % [c[0], p.max_hp, roundi(p.bonus("ward") * 100), roundi(crit * 100), foe_hp / dps, p.max_hp / blow])
