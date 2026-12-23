extends RefCounted
## Read-only presentation derived from the validated Great Plains chapter.
## Backlog #45: the ending now remembers the Chapter V finale beats
## the player actually lived — the long bridge held with the three
## cabals as allies (#41, key plains_bridge_held, written "for the
## epilogue") and Wren's second lantern at the mended crossing
## (#44, key chimecross_wren_letter_seen). Reads existing
## flags.chests keys only; no new save fields, no gate, no reward.
## Saves without those beats read exactly as before.
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
const BRIDGE_HELD:="plains_bridge_held"
const Legwork=preload("res://scripts/chapter_legwork.gd")
const SECOND_LANTERN:="chimecross_wren_letter_seen"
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
	var closing:="The western and eastern lanterns agree. Your World Tree Saga is complete. Beyond this waystation, the Outer Realms await. Other lands and uncharted horizons may hold echoes we have yet to understand."
	if SECOND_LANTERN in chests:
		closing="The western and eastern lanterns agree. And far behind you, at the mended crossing in Chimecross, Wren has lit a second lantern beside the first — one for the road home, one for the road out — so whoever is still out there, being listened for kindly and from far away, has a light to walk toward. And one morning, out of the east, Sedge walks back down that lit road — older, slower, grinning like a sentence that refused to end — and Wren meets him at the crossing with two cups and no questions she has not already forgiven. Old friends again, they do what old friends who kept the lights do: they teach the young ones where the road bends, hand them the spare lanterns, and stand watch together so the next generation can walk further, braver, and never unwatched. Your World Tree Saga is complete. Beyond this waystation, the Outer Realms await. Other lands and uncharted horizons may hold echoes we have yet to understand."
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
