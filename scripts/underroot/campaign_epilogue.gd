extends RefCounted
## Read-only presentation derived from the validated Great Plains chapter.
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
static func pages(flags:Dictionary)->Dictionary:
	if not preload("res://scripts/underroot/campaign_completion.gd").complete(flags):return {}
	var share:bool=flags.underroot_act.choice=="share"
	return {
		"heading":"THE WORLD TREE SAGA",
		"subtitle":"Beyond the last bell",
		"welcome":preload("res://scripts/underroot/windgrass_story.gd").speech("waystation",flags),
		"reflection":"Remember Wren and the silent wheel. Four bells ring again, the crossing holds, and the witnesses of Lebellia sent you beneath the roots. You listened to the Accord, recovered its memories, and carried the record into the open sky. The watch posts now share the route you surveyed.",
		"journey":[
			{"title":"I • The first bell","line":"From Wren and the silent wheel in Chimecross, you learned that even the smallest hands can help restore a home."},
			{"title":"II • The inner roads","line":"The four bells ring again. The crossing holds, and the voices of the realms are no longer separated by the silence."},
			{"title":"III • The charter","line":"The witnesses of Lebellia entrusted you with the survey. Their words led you beneath the roots."},
			{"title":"IV • The roads that remember","line":"You recovered the Accord's records and awakened UNAA-XII. The memories you carried are a beginning, not every answer."},
			{"title":"V • The open sky","line":"Rowan welcomed you beyond the Tree. With foxes, owls and automatons, you connected the watch posts from the western lantern to the eastern waystation."}
		],
		"choice":"You prepared a second copy of the records for the Accord witnesses." if share else "You entrusted the preserved records to UNAA-XII.",
		"closing":"The western and eastern lanterns agree. Your World Tree Saga is complete. Beyond this waystation, the Outer Realms await. You kept a road home open in Chimecross. Now that promise reaches beyond the Tree. Other lands and uncharted horizons may hold echoes we have yet to understand.",
		"credits":"Bellroot development team • World, story, art, audio and gameplay
Built with Godot Engine (MIT license).
Thank you for walking these roads."
	}
