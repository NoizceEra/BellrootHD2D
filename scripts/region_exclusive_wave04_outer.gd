extends RefCounted
## Wave 4 optional native pockets. Anchors are outside civic, survey and road corridors.
const PROFILES := {
	"hedge_herald": {
		"name":"Hedge Herald","zone":preload("res://scripts/lebellia.gd").NAME,"stream":"lebellia",
		"home":Vector3(362,0,-55),"start":Vector3(368,0,-55),
		"level":16,"material":"gilt_hedge_sprig","material_name":"Gilt Hedge Sprig",
		"hp":255,"dmg":17,"size":1.32,"fly":0.0,"element":"earth","weak":"fire",
		"pattern":"hedge_fan","windup":1.5,"recover":2.4,"radius":3.85,"half_width":0.48,"aggro":3.9,
		"rule":"Its golden eyespots fan open. Step into the unmarked wedge between the pruning walls, then strike when the fan folds.",
	},
	"veinlight_borewyrm": {
		"name":"Veinlight Borewyrm","zone":preload("res://scripts/underroot/routes.gd").NAMES.underroot_accord,"stream":"underroot_accord",
		"home":Vector3(964,0,308),"start":Vector3(958,0,308),
		"level":22,"material":"veinlight_scale","material_name":"Veinlight Scale",
		"hp":415,"dmg":21,"size":1.60,"fly":0.0,"element":"earth","weak":"lightning",
		"pattern":"vein_tracks","windup":1.6,"recover":2.5,"radius":4.18,"half_width":0.70,"aggro":4.2,
		"rule":"Watch the light trace the stone. Once the emergence marks stop moving, leave them and strike the wyrm when it surfaces.",
	},
	"prairie_dustcloak": {
		"name":"Prairie Dustcloak","zone":preload("res://scripts/underroot/great_plains_story.gd").NAME,"stream":"great_plains_frontier",
		"home":Vector3(1303,0,422),"start":Vector3(1309,0,422),
		"level":25,"material":"sunseed_floss","material_name":"Sunseed Floss",
		"hp":365,"dmg":22,"size":1.55,"fly":0.0,"element":"wind","weak":"lightning",
		"pattern":"dust_funnel","windup":1.45,"recover":2.35,"radius":4.35,"half_width":0.80,"aggro":4.35,
		"rule":"Its dust narrows into a bright funnel. Break to either side, then attack the lit core when the dust drops.",
	},
}
