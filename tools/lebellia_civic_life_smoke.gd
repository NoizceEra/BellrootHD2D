extends SceneTree
const Civic:=preload("res://scripts/lebellia_civic_life.gd")
const City:=preload("res://scripts/lebellia.gd")

func _init()->void:
	var failures:Array[String]=[]
	var layout:Dictionary=City.layout()
	var ids:Dictionary={}
	var wards:Dictionary={}
	var civilians:Dictionary={}
	var guards:Dictionary={}
	var lite_guards:Dictionary={}
	var lite_count:=0
	for route:Array in Civic.ROUTES:
		var id:=str(route[0])
		if ids.has(id):failures.append("duplicate id: "+id)
		ids[id]=true
		wards[str(route[1])]=int(wards.get(str(route[1]),0))+1
		if not Civic.valid_route(route,layout):failures.append("unsafe route: "+id)
		var sheet:=str(route[3])
		if sheet.begins_with("lebellia_guard_"):
			guards[sheet]=int(guards.get(sheet,0))+1
			if bool(route[5]):lite_guards[sheet]=int(lite_guards.get(sheet,0))+1
		else:
			# Named wardrobe variants are frog anatomy, not additional species.
			var species:String={"npc_lebellia_nella":"frog","npc_lebellia_clove":"frog","npc_lebellia_skip":"frog","merchant":"frog","owl_archivist":"owl","turtle_bracken":"turtle"}.get(sheet,"")
			if species=="":failures.append("unclassified civilian sheet: "+sheet)
			else:civilians[species]=int(civilians.get(species,0))+1
			if not ResourceLoader.exists("res://art/heroes/"+sheet+".png"):failures.append("missing civilian texture: "+sheet)
		if bool(route[5]):lite_count+=1
	var expected_wards:=["crown","archive","guild","market","artisan","garden","transit","lodge","embassy","exchange","watch","commons"]
	if Civic.ROUTES.size()!=24:failures.append("standard count is not 24")
	if lite_count!=12:failures.append("lite count is not 12")
	for ward in expected_wards:
		if int(wards.get(ward,0))!=2:failures.append("ward does not have two inhabitants: "+ward)
	for sheet in ["lebellia_guard_frog","lebellia_guard_owl","lebellia_guard_turtle","lebellia_guard_rat"]:
		if int(guards.get(sheet,0))!=3:failures.append("guard sheet is not equally represented: "+sheet)
	var lite_values:Array=[]
	for sheet in ["lebellia_guard_frog","lebellia_guard_owl","lebellia_guard_turtle","lebellia_guard_rat"]:lite_values.append(int(lite_guards.get(sheet,0)))
	if lite_values.max()-lite_values.min()>1:failures.append("lite guard diversity is unbalanced")
	if civilians.keys().size()!=3 or civilians.values().min()!=4 or civilians.values().max()!=4:failures.append("civilian species are not balanced 4/4/4")
	if failures.is_empty():
		print("lebellia_civic_life_smoke: PASS (24 standard, 12 lite, 12 wards)")
		quit(0)
	else:
		for failure in failures:push_error(failure)
		quit(1)
