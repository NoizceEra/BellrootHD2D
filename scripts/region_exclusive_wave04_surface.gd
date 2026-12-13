extends RefCounted
## Wave 4 isolated native preview. These data do not spawn or award foes by themselves.
const PROFILES := {
	"cobblepeck": {
		"name": "Cobblepeck", "zone": "Chimecross", "landmark": "Chimecross - southwest wall verge",
		"home": Vector3(-15.8, 0.0, 20.1), "start": Vector3(-11.9, 0.0, 22.2),
		"pocket": Rect2(-20.9, 17.4, 7.7, 5.7),
		"level": 1, "hp": 45, "dmg": 7, "size": 1.08, "fly": 0.0,
		"element": "earth", "weak": "wind", "material": "loose_slate_cog", "material_name": "Loose Slate Cog",
		"pattern": "scatter", "windup": 1.4, "recover": 1.4, "radius": 4.0, "half_width": 0.78, "aggro": 3.8,
		"rule": "Three taps mark three stones. Their landing tiles lock before the drop. Stand between the marks, then strike while it gathers its slate.",
		"flavor": "A low, slate-feathered bird whose chunky brass beak clicks like the mill's ratchet."
	},
	"thundercomb_roc": {
		"name": "Thundercomb Roc", "zone": "Cloudgrove", "stream": "cloudgrove", "landmark": "Galecrest Verge - northwest shelf",
		"home": Vector3(49.1, 0.0, -242.1), "start": Vector3(55.4, 0.0, -242.6),
		"pocket": Rect2(47.0, -243.1, 6.1, 3.6),
		"level": 14, "hp": 73, "dmg": 15, "size": 1.29, "fly": 0.37,
		"element": "lightning", "weak": "ice", "material": "comb_plume", "material_name": "Comb Plume",
		"pattern": "storm_stripes", "windup": 1.4, "recover": 1.5, "radius": 4.0, "half_width": 0.58, "aggro": 3.9,
		"rule": "Its gold crest stands up and fixes the storm stripes. Step across to the quiet stripe before the crack, then strike when the crest falls.",
		"flavor": "A storm-gray roc with a raised golden comb and split pinions."
	},
	"lilyglass_lurker": {
		"name": "Lilyglass Lurker", "zone": "Willowmere", "stream": "willowmere_fen", "landmark": "Lilyglass Fen - northeast bank",
		"home": Vector3(-84.7, 0.0, -158.25), "start": Vector3(-89.45, 0.0, -159.7),
		"pocket": Rect2(-87.8, -160.4, 7.3, 5.4),
		"level": 14, "hp": 70, "dmg": 14, "size": 1.18, "fly": 0.0,
		"element": "ice", "weak": "lightning", "material": "glasslily_film", "material_name": "Glasslily Film",
		"pattern": "ripples", "windup": 1.45, "recover": 1.45, "radius": 4.0, "half_width": 0.52, "aggro": 3.9,
		"rule": "Two bright ripples lock in place; the pale ones are decoys. Dodge the bright rings, then strike the exposed glass pad.",
		"flavor": "A flat glass lily rosette floats above two little feet; its translucent fringes catch the bank's lantern light."
	}
}
