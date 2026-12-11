extends SceneTree
const Story:=preload("res://scripts/lebellia_story.gd")
var checks:=0
var failures:=0

func check(label:String,condition:bool)->void:
	checks+=1
	if not condition:
		failures+=1
		push_error(label)

func probe(label:String,flags:Dictionary,ready:bool,completed:bool,number:int)->void:
	var before:=flags.duplicate(true)
	var status:=Story.underroot_briefing_status(flags)
	var message:=Story.underroot_brief(flags)
	check(label+" readiness",status.briefing_available==ready)
	check(label+" crossing",status.crossing_complete==completed)
	check(label+" count",status.testimonies_recorded==number and status.testimonies_required==3)
	check(label+" copy",message.contains("no new passage") if ready else message.contains("closed") and message.contains("%d/3" % number))
	check(label+" no mutation",flags==before)
	check(label+" repeat",status==Story.underroot_briefing_status(flags) and message==Story.underroot_brief(flags))

func _initialize()->void:
	var voices:=["lebellia_charter","lebellia_council","lebellia_records"]
	var finished:={"m24_lantern":{"done":true}}
	probe("fresh",{},false,false,0)
	probe("legacy",{"done":true,"chorus":true},false,false,0)
	probe("only crossing",{"quests":finished},false,true,0)
	probe("only testimony",{"testimonies":voices},false,false,3)
	probe("eligible",{"quests":finished,"testimonies":voices},true,true,3)
	probe("duplicates",{"quests":finished,"testimonies":[voices[0],voices[0],voices[0],"unknown"]},false,true,1)
	probe("foreign testimony",{"quests":finished,"testimonies":[voices[0],voices[1],"unknown"]},false,true,2)
	probe("malformed quests",{"quests":"broken","testimonies":voices},false,false,3)
	probe("malformed final quest",{"quests":{"m24_lantern":true},"testimonies":voices},false,false,3)
	probe("forged string",{"quests":{"m24_lantern":{"done":"true"}},"testimonies":voices},false,false,3)
	probe("malformed testimony",{"quests":finished,"testimonies":"lebellia_charter"},false,true,0)
	probe("false done",{"quests":{"m24_lantern":{"done":false}},"testimonies":voices},false,false,3)
	print("UNDERROOT_BRIEFING: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
