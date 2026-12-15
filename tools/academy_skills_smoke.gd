extends SceneTree
const S=preload("res://scripts/skills.gd")
const Art=preload("res://scripts/skill_art.gd")
var count:=0
var fails:=0
func check(ok:bool,label:String)->void:
	count+=1
	if not ok:
		fails+=1
		push_error(label)
func _initialize()->void:
	for cls in S.KITS:
		var b:=S.blank()
		for i in range(S.AcademyArts.FIRST,S.AcademyArts.BASIC_END):
			var id:=str(i)
			var level:=S.unlock_level(id)
			check(not S.knows(b,id),"starts locked")
			check(not S.equip(b,level,id,0),"cannot equip unknown")
			check(not S.can_learn(b,level,id,cls),"no menu bypass")
			check(not S.AcademyArts.grant(b,level-1,i,S.points(b,level-1)),"level gate")
			var before:=S.points(b,level)
			check(S.AcademyArts.grant(b,level,i,before),"study")
			check(S.points(b,level)==before-1,"point spent")
			check(S.knows(b,id),"known")
			check(not S.knows(b,cls+":"+id),"no alternate id")
			check(not S.AcademyArts.grant(b,level,i,S.points(b,level)),"no duplicate")
			check(S.equip(b,level,id,i-S.AcademyArts.FIRST),"equip")
			var base:=S.effective(cls,b,id)
			check(not base.is_empty() and float(base.cost)>0 and float(base.cd)>0,"effective art")
			check(S.rank_up(b,level,id),"rank")
			check(S.set_mod(b,level,cls,id,S.KIND_MODS[base.kind][0]),"modifier")
			check(Art.key(cls,id)=="k_"+str(base.kind),"icon identity")
			var saved:Dictionary=JSON.parse_string(JSON.stringify(b))
			check(S.knows(saved,id),"save round trip")
		check(b.learned.size()==3,"three lessons")
	print("ACADEMY_SKILLS ",count," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
