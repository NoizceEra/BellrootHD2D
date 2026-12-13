extends RefCounted
## Wave 2: optional solo-native test pockets, never civic actors or road encounters.
const PROFILES := {
	"spoutling_gargoyle": {
		"name":"Spoutling Gargoyle","zone":preload("res://scripts/lebellia.gd").NAME,
		"home":Vector3(362,0,55),"start":Vector3(368,0,55),
		"level":12,"material":"fountain_patina","material_name":"Fountain Patina",
		"hp":185,"dmg":13,"size":1.15,"fly":0.0,"element":"ice","weak":"lightning",
		"pattern":"jet","windup":1.35,"recover":2.15,"radius":3.45,"half_width":0.48,"aggro":3.45,
		"rule":"Watch the water run up its fins. Step out of the narrow jet and strike while the stone crouches dry.",
	},
	"rushclaw_grazer": {
		"name":"Rushclaw Grazer","zone":preload("res://scripts/underroot/great_plains_story.gd").NAME,
		"home":Vector3(1337,0,423),"start":Vector3(1331,0,423),
		"level":24,"material":"rushbarb","material_name":"Rushbarb",
		"hp":340,"dmg":22,"size":1.55,"fly":0.0,"element":"earth","weak":"fire",
		"pattern":"rake","windup":1.48,"recover":2.4,"radius":4.3,"half_width":1.05,"aggro":4.4,
		"rule":"The lifted rake-claw paints one grass strip. Step off that strip, then get in while the wrist is down.",
	},
}
