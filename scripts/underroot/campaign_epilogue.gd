extends RefCounted
## Read-only presentation derived from the validated Great Plains chapter.
## Backlog #45: the ending now remembers the Chapter V finale beats
## the player actually lived — the long bridge held with the three
## cabals as allies (#41, key plains_bridge_held, written "for the
## epilogue") and Wren's second lantern at the mended crossing
## (#44, key chimecross_wren_letter_seen). Reads existing
## flags.chests keys only; no new save fields, no gate, no reward.
## Saves without the optional letter still get the owner-approved reunion.
## Existing earned optional beats retain their own distinct echoes.
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
const BRIDGE_HELD:="plains_bridge_held"
const Legwork=preload("res://scripts/chapter_legwork.gd")
const Letter=preload("res://scripts/chimecross_wren_letter.gd")
const SECOND_LANTERN:="chimecross_wren_letter_seen"
## The last scene of the first release, shown once after the ending is closed:
## a first sight of a tree nobody knew was there. It explains nothing.
## Writing approved by the owner 2026-12-23.
const GLIMPSE_SEEN:="story_glimpse_seen"
const GLIMPSE:=[
	["Narrator","The lanterns are only just out. The haze that has sat on the edge of the land for as long as anyone has watched it begins, without any fuss, to lift."],
	["Narrator","Rain first, moving off. Then the low cloud, folding back on itself like a tablecloth."],
	["Rowan","\"Stay still a moment,\" says Rowan. \"I've had this watch a long time. I have never seen the far side of that.\""],
	["Narrator","There is something standing there. Blue with distance. Too straight for weather, and much too wide for a hill."],
	["Narrator","A trunk. Above it, a great spread of leaves, holding a morning of its own."],
	["Narrator","It is a tree. Another tree."],
	["Narrator","Nobody says anything for a long time. Down in the grass, a Chorling very quietly offers one note to the distance."],
	["Narrator","High in those far branches, so small you might have made it up, a window is lit."],
	["Rowan","\"Well,\" says Rowan at last. \"The maps are going to need more paper.\""],
	["Narrator","The road does not stop here. It only got to where you could see the next part."],
]
static func glimpse_owed(flags:Dictionary)->bool:
	var chests:Variant=flags.get("chests",[])
	return chests is Array and not GLIMPSE_SEEN in chests and preload("res://scripts/underroot/campaign_completion.gd").complete(flags)
static func glimpse(game:Node)->void:
	if not is_instance_valid(game) or not glimpse_owed(game.flags):return
	# Marked seen only when the last page closes; left early, it plays again.
	game.hud.show_scene(GLIMPSE,func():
		if not glimpse_owed(game.flags):return
		game.flags.chests.append(GLIMPSE_SEEN)
		if not game.save_game():game.flags.chests.erase(GLIMPSE_SEEN))
static func pages(flags:Dictionary)->Dictionary:
	if not preload("res://scripts/underroot/campaign_completion.gd").complete(flags):return {}
	var share:bool=flags.underroot_act.choice=="share"
	var chests:Array=flags.get("chests",[]) if flags.get("chests",[]) is Array else []
	var sky:="Rowan welcomed you beyond the Tree. With foxes, owls and automatons, you connected the watch posts from the western lantern to the eastern waystation."
	if BRIDGE_HELD in chests:
		sky+=" And when the Discords came to hush the long bridge, the Quiet Chorus, the Hollow Hand and the Court of Listeners stood on the same deck and held it until dawn — rivals no longer, whatever else they still argue about."
	var inner:="The four bells ring again. The crossing holds, and the voices of the realms are no longer separated by the silence."
	if flags.get("sky","")=="tie":
		inner+=" In Cloudgrove the tethers hold by choice, and the sky towns keep their anchor with open eyes."
	elif flags.get("sky","")=="free":
		inner+=" In Cloudgrove the sails are loosed by choice, and the sky towns choose their own road through the fixed sky."
	var closing:="The western and eastern lanterns agree. Far behind you, at the mended crossing in Chimecross, Wren reads your letter aloud:\n\n\"" + Letter.letter_words(flags) + "\"\n\n"
	if SECOND_LANTERN in chests:
		closing+="Wren has lit a second lantern beside the first — one for the road home, one for the road out — so whoever is still out there, being listened for kindly and from far away, has a light to walk toward. "
	# The owner settled the reunion on 2026-12-20. This existing ending
	# belongs to every validated campaign, including older saves that
	# completed the route but missed the optional letter scene.
	closing+="And one morning, out of the east, Sedge walks back down that lit road — older, slower, grinning like a sentence that refused to end — and Wren meets him at the crossing with two cups and no questions she has not already forgiven. Old friends again, they do what old friends who kept the lights do: they teach the young ones where the road bends, hand them the spare lanterns, and stand watch together so the next generation can walk further, braver, and never unwatched. Your World Tree Saga is complete. Beyond this waystation, the Outer Realms await. The morning is not quite finished with you."
	# Owner-approved 2026-12-20 (W19 gap 1, landed #513):
	# acknowledge the companion who walked all five chapters. Read-only
	# existing flags; absent-companion saves read exactly as before.
	var companion:Variant=flags.get("companion","")
	var owned:Variant=flags.get("chorlings",[])
	if companion is String and companion!="" and owned is Array and companion in owned:
		closing+=" And beside your pack at the waystation, the Chorling who chose to walk with you settles in for the night, humming the road home and the road out in the same small note \u2014 a witness, as always, exactly where a witness belongs."
	# Forward hook (owner, 22 Dec 2026): UNAA-XII travels on. line approved by the owner 2026-12-23;
	# it repeats the boot record and settles nothing about XII.
	closing+=" UNAA-XII keeps the route record open. \"My maps are incomplete,\" it says. \"Shall we make them less so?\""
	var charter_card:="The witnesses of Lebellia entrusted you with the survey. Their words led you beneath the roots."
	if "lebellia_side_nine_days_done" in chests:
		charter_card+=" In Steward Talla's petition there is now one more page: somebody came round by the narrow way."
	# What the player chose to write down (chapter_legwork accounts). Lines approved by the owner 2026-12-23.
	var roads:="You recovered the Accord's records and awakened UNAA-XII. The memories you carried are a beginning, not every answer."
	charter_card+=str({"both":" In Luma's ledger one night is written twice, on purpose.","blank":" In Luma's ledger one line is blank, and says why."}.get(Legwork.choice(flags,"record"),""))
	roads+=str({"song":" The nursery book has a page called the pipe song.","unnamed":" The nursery book keeps one page without a title."}.get(Legwork.choice(flags,"names"),""))
	sky+=str({"reply":" Someone on the plains answers the far dark every night now: two long, one short.","wait":" Someone on the plains still watches one more night, every night."}.get(Legwork.choice(flags,"posts"),""))
	return {
		"heading":"THE WORLD TREE SAGA",
		"subtitle":"Beyond the last bell",
		"welcome":preload("res://scripts/underroot/windgrass_story.gd").speech("waystation",flags),
		"reflection":"Remember Wren and the silent wheel. Four bells ring again, the crossing holds, and the witnesses of Lebellia sent you beneath the roots. You listened to the Accord, recovered its memories, and carried the record into the open sky. The watch posts now share the route you surveyed.",
		"journey":[
			{"title":"I • The first bell","line":"From Wren and the silent wheel in Chimecross, you learned that even the smallest hands can help restore a home."},
			{"title":"II • The inner roads","line":inner},
			{"title":"III • The charter","line":charter_card},
			{"title":"IV • The roads that remember","line":roads},
			{"title":"V • The open sky","line":sky}
		],
		"choice":"You prepared a second copy of the records for the Accord witnesses." if share else "You entrusted the preserved records to UNAA-XII.",
		"closing":closing,
		"credits":"Bellroot development team • World, story, art, audio and gameplay
Built with Godot Engine (MIT license).
Thank you for walking these roads."
	}
