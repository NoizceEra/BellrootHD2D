extends SceneTree
const S=preload("res://scripts/lebellia_story.gd")
const Copy=preload("res://scripts/narrative_copy.gd")
func _initialize()->void:
	var flags:Dictionary={"quests":{},"testimonies":[]}
	assert(S.witness("archive",flags)==S.SPEECH.archive)
	assert(S.witness("watch",flags)==S.SPEECH.watch)
	flags.quests={"m24_lantern":{"done":true}}
	var before:=flags.duplicate(true)
	assert("resonance mark" in S.witness("archive",flags))
	assert("hear the charter" in S.witness("watch",flags))
	assert(flags==before)
	flags.testimonies=S.VOICES.values()
	assert("survey briefing" in S.witness("watch",flags))
	assert(S.witness("market",flags)==S.SPEECH.market)
	assert(Copy.valid(JSON.parse_string(FileAccess.get_file_as_string(Copy.SOURCE))))
	assert(Copy.quest("m24_lantern",{"name":"old","ask":"old","count":4}).count==4)
	print("LEBELLIA_WITNESS 9 checks, 0 failures")
	quit()
