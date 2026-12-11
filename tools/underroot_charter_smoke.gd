extends SceneTree
const Charter=preload("res://scripts/underroot/charter.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func eligible()->Dictionary:
	return {"quests":{"m24_lantern":{"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],"coins":23,"bag":{"bark":3}}

func deny(label:String,flags:Dictionary,intent:Variant,shared:bool,reason:String)->void:
	var before:=flags.duplicate(true)
	var result:=Charter.propose(flags,intent,shared)
	check(label+" rejected",not result.ok and result.reason==reason and not result.has("flags"))
	check(label+" unchanged",flags==before)

func _initialize()->void:
	deny("fresh",{},"accept",false,"prerequisites_missing")
	deny("decline",eligible(),"decline",false,"explicit_accept_required")
	deny("truthy intent",eligible(),true,false,"explicit_accept_required")
	deny("shared",eligible(),"accept",true,"shared_authority_required")
	var missing:=eligible()
	missing.testimonies.pop_back()
	deny("missing testimony",missing,"accept",false,"prerequisites_missing")
	var broken:=eligible()
	broken.quests.m24_lantern.done="true"
	deny("malformed crossing",broken,"accept",false,"prerequisites_missing")
	for value in [null,false,{},{"schema":"wrong","accepted":true},{"schema":Charter.SCHEMA,"accepted":"true"},{"schema":Charter.SCHEMA,"accepted":true,"reward":100}]:
		var bad:=eligible()
		bad[Charter.KEY]=value
		deny("bad existing "+str(value),bad,"accept",false,"invalid_existing_state")
	var original:=eligible()
	var baseline:=original.duplicate(true)
	var proposal:=Charter.propose(original,"accept")
	check("valid proposal",proposal.ok and proposal.reason=="proposal_only")
	check("no input mutation",original==baseline)
	check("state accepted",Charter.state(proposal.flags)=="accepted")
	check("not travel entitlement",not proposal.has("destination") and not proposal.has("reward"))
	check("same inventory",proposal.flags.coins==23 and proposal.flags.bag==original.bag)
	proposal.flags.bag.bark=99
	check("deep copy",original.bag.bark==3)
	deny("duplicate",proposal.flags,"accept",false,"already_accepted")
	var serialized:Variant=JSON.parse_string(JSON.stringify(proposal.flags))
	check("roundtrip",serialized is Dictionary and Charter.state(serialized)=="accepted")
	for i in 100:
		var before:=eligible()
		var proposed:=Charter.propose(before,"accept")
		check("discarded proposal "+str(i),proposed.ok and Charter.state(before)=="unoffered" and before==eligible())
	print("UNDERROOT_CHARTER: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
