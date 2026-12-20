extends SceneTree
## Chapter II-A beats: Quiet Chorus, Lilychime's memory, Pell's bottle. Pure state plus ground checks.
const Story=preload("res://scripts/willowmere_story.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	for s in Story.SPOTS:
		check(Fen.holds(s.at),String(s.id)+" stands on Fen ground")
	var f:Dictionary={"chests":[],"chorlings":[]}
	check(Story.near(Story.spot("quiet_chorus").at)=="quiet_chorus","near chorus")
	check(Story.near(Vector3(0,0,0))=="","near nothing")
	check(Story.prompt(Story.spot("tide_bottle").at)=="[E]  Pell's Bottle","bottle prompt")
	check(not Story.ready(f,"lilychime_memory"),"memory needs Lilychime")
	check(Story.visit(f,"lilychime_memory").contains("not with you"),"memory locked line")
	check(f.chests.is_empty(),"locked visit records nothing")
	check(Story.visit(f,"tide_bottle")==Story.spot("tide_bottle").locked,"bottle locked first")
	check(Story.visit(f,"quiet_chorus")==Story.spot("quiet_chorus").first,"chorus first line")
	check(Story.visit(f,"quiet_chorus")==Story.spot("quiet_chorus").again,"chorus repeat line")
	check(f.chests.count(Story.CHORUS)==1,"chorus recorded once")
	check(Story.visit(f,"tide_bottle")==Story.spot("tide_bottle").locked,"bottle still locked without Lilychime")
	f.chorlings.append("lilychime")
	check(Story.visit(f,"lilychime_memory")==Story.spot("lilychime_memory").first,"memory first line")
	check(Story.visit(f,"tide_bottle")==Story.spot("tide_bottle").first,"bottle sends")
	check(Story.visit(f,"tide_bottle")==Story.spot("tide_bottle").again,"bottle repeat")
	check(f.chests.count(Story.BOTTLE)==1 and f.chests.count(Story.MEMORY)==1,"each beat recorded once")
	print("WILLOW_STORY checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
