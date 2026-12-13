extends RefCounted
## Read-only presentation derived from the validated Great Plains chapter.
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
static func pages(flags:Dictionary)->Dictionary:
	if not preload("res://scripts/underroot/campaign_completion.gd").complete(flags):return {}
	var share:bool=flags.underroot_act.choice=="share"
	return {
		"heading":"THE WORLD TREE SAGA",
		"subtitle":"Beyond the last bell",
		"welcome":Plains.speech("fox_scout",flags),
		"reflection":"The bells ring once more. The crossing holds. Beneath the roots, you listened to the stories of the Accord and brought their memories into the light.",
		"choice":"You prepared a second copy of the records for the Accord witnesses." if share else "You entrusted the preserved records to UNAA-XII.",
		"closing":"The western and eastern lanterns agree. Your World Tree Saga is complete. Beyond this waystation, the Outer Realms await. Other lands and uncharted horizons may hold echoes we have yet to understand.",
		"credits":"Bellroot development team • World, story, art, audio and gameplay
Built with Godot Engine (MIT license).
Thank you for walking these roads."
	}
