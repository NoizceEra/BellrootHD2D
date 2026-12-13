extends RefCounted
## Three optional Wave 3 native preview pockets; anchors stay off civic and survey routes.
const PROFILES := {
	"marchbox": {
		"name":"Marchbox","zone":preload("res://scripts/lebellia.gd").NAME,"stream":"lebellia",
		"home":Vector3(478,0,55),"start":Vector3(472,0,55),
		"level":15,"material":"lapis_drumskin","material_name":"Lapis Drumskin",
		"hp":225,"dmg":16,"size":1.25,"fly":0.0,"element":"steel","weak":"lightning",
		"pattern":"beats","windup":1.5,"recover":2.25,"radius":3.55,"half_width":0.65,"aggro":3.7,
		"rule":"Watch the warning strokes. Cross to the silent side, then strike while the drum rests.",
	},
	"fossilfern_titan": {
		"name":"Fossilfern Titan","zone":preload("res://scripts/underroot/routes.gd").NAMES.underroot_archive,"stream":"underroot_archive",
		"home":Vector3(938,0,408),"start":Vector3(944,0,408),
		"level":22,"material":"fossil_frond","material_name":"Fossil Frond",
		"hp":440,"dmg":22,"size":1.85,"fly":0.0,"element":"earth","weak":"fire",
		"pattern":"root_fork","windup":1.65,"recover":2.6,"radius":4.45,"half_width":0.53,"aggro":4.35,
		"rule":"Two bands of roots crack the stone. Stand in the gap or step out past either band, then advance during recovery.",
	},
	"thistlebeard_bison": {
		"name":"Thistlebeard Bison","zone":preload("res://scripts/underroot/great_plains_story.gd").NAME,"stream":"great_plains_frontier",
		"home":Vector3(1262,0,377),"start":Vector3(1268,0,377),
		"level":26,"material":"thistle_fleece","material_name":"Thistle Fleece",
		"hp":395,"dmg":23,"size":1.60,"fly":0.0,"element":"earth","weak":"fire",
		"pattern":"broken_ring","windup":1.55,"recover":2.55,"radius":4.25,"half_width":0.52,"aggro":4.25,
		"rule":"When it stomps, move through one of the marked breaks in the ring of thistles. Close in after the ring passes.",
	},
}
