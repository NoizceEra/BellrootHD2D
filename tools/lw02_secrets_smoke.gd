extends SceneTree
const LW:=preload("res://scripts/living_world.gd")
const Save:=preload("res://scripts/save_store.gd")
const Game:=preload("res://scripts/game.gd")
var fails:=0
func check(ok:bool,what:String)->void:
	if not ok:fails+=1
	print("PASS " if ok else "FAIL ",what)
func _initialize()->void:
	var flags:=Game.fresh_flags()
	var baseline:=flags.duplicate(true)
	check(not LW.secret_visible(flags,"garden_bell"),"Hidden until inspected")
	check(not LW.solve_secret(flags,"garden_bell","rest") and flags==baseline,"Cannot skip discovery")
	flags.inspected_sites.append("orchard_marker")
	baseline=flags.duplicate(true)
	check(LW.secret_visible(flags,"garden_bell"),"Inspected clue visible")
	check(not LW.solve_secret(flags,"garden_bell","fire") and flags==baseline,"Wrong answer does not mutate")
	check(LW.solve_secret(flags,"garden_bell","rest") and LW.secret_solved(flags,"garden_bell"),"Correct answer records once")
	check(not LW.solve_secret(flags,"garden_bell","rest"),"Replay denied")
	check(flags.coins==baseline.coins and flags.bag==baseline.bag,"No items or currency granted")
	var data:Dictionary={"class":"hammer","flags":flags,"level":1,"xp":0,"pos":[0,0]}
	check(Save.valid(data),"New secret state passes save validation")
	data.flags.living_world.secrets.append("garden_bell")
	check(not Save.valid(data),"Duplicate saved secret denied")
	data.flags.living_world.secrets=["garden_bell"]
	data.flags.inspected_sites=[]
	check(not Save.valid(data),"Uninspected saved secret denied")
	data.flags.living_world={}
	check(Save.valid(data),"Legacy state still valid")
	check(not LW.secret_visible(flags,"sky_archive") and not LW.secret_visible(flags,"fen_shrine"),"New riddles initially hidden")
	check(not LW.solve_secret(flags,"sky_archive","both") and not LW.solve_secret(flags,"fen_shrine","balance"),"Cannot bypass regional chapters")
	flags.sky="tie"
	flags.willowmere_journey={"phase":3,"defeated":[],"sluices":["west","east"],"choice":"share","patrol":false,"patrols":0}
	check(LW.secret_visible(flags,"sky_archive") and LW.secret_visible(flags,"fen_shrine"),"Chapters unlock optional riddles")
	check(LW.solve_secret(flags,"sky_archive","both") and LW.solve_secret(flags,"fen_shrine","balance"),"Both regional answers record")
	check(not LW.solve_secret(flags,"sky_archive","both") and not LW.solve_secret(flags,"fen_shrine","balance"),"Regional replay rejected")
	check(Save.valid(data),"Regional discoveries validate")
	flags.sky=""
	check(not Save.valid(data),"Sky secret without oath rejected")
	flags.sky="free"
	check(Save.valid(data),"Both sky choices preserve discovery")
	flags.willowmere_journey={"phase":0}
	check(not Save.valid(data),"Fen secret without completed chapter rejected")
	check(LW.secret_anchor("sky_archive")==preload("res://scripts/cloudgrove.gd").landing(),"Sky clue at existing landing")
	check(LW.secret_anchor("fen_shrine")==preload("res://scripts/willowmere_fen.gd").STATION,"Fen clue at existing station")
	check(LW.awakening_color("mossbell")!=LW.awakening_color("lilychime"),"Distinct local form tints")
	print("LW02_SECRET_SMOKE failures=",fails)
	quit(1 if fails else 0)
