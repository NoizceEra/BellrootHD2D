extends SceneTree
const A=preload("res://scripts/realm_atlas.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Module=preload("res://scripts/region_module.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	check(A.CLOUD_DISTRICTS.size()==34,"all islands")
	check(A.WILLOW_DISTRICTS.size()==6,"all wetland areas")
	check(Willow.holds(Vector3(-140,0,-75)) and not Willow.holds(Vector3(-140,0,-62.5)),"Lilygate Row ground")
	for x in range(-128,-119):
		check(Willow.holds(Vector3(float(x),0,-75)) and A.realm(Vector3(float(x),0,-75))=="willowmere","Lilygate bridge connection")
	check(Fen.quay_holds(Vector3(-100,0,-110)) and not Fen.quay_holds(Vector3(-100,0,-100)),"Lantern Quay ground")
	for z in range(-119,-117):
		check(Fen.holds(Vector3(-100,0,float(z))) and A.realm(Vector3(-100,0,float(z)))=="willowmere","Lantern Quay boardwalk")
	check(A.realm(Vector3(-100,0,-110))=="willowmere" and Fen.holds(Vector3(-100,0,-110)),"Lantern Quay in the fen stream")
	check(not Fen.holds(Vector3(-87.5,0,-110)) and not Fen.holds(Vector3(-100,0,-101.5)),"Lantern Quay edge void")
	check(Willow.garden_holds(Vector3(-65,0,-76)) and not Willow.holds(Vector3(-65,0,-65.5)),"Dewfall Garden ground")
	for x in range(-80,-75):
		check(Willow.garden_bridge_holds(Vector3(float(x),0,-76)) and A.realm(Vector3(float(x),0,-76))=="willowmere","Dewfall bridge connection")
	check(A.realm(Vector3(-65,0,-76))=="willowmere" and Willow.holds(Vector3(-65,0,-84.2)),"Dewfall Garden realm")
	check(A.HOME_DISTRICTS.size()==6,"homeland districts")
	for id in ["chimecross","cloudgrove","willowmere"]:
		var rows:Array=A.HOME_DISTRICTS if id=="chimecross" else A.CLOUD_DISTRICTS if id=="cloudgrove" else A.WILLOW_DISTRICTS
		for viewport in [Vector2(900,287),Vector2(400,300),Vector2(287,400)]:
			var f:=A.fit(id,viewport)
			check(Rect2(Vector2.ZERO,viewport).grow(.01).encloses(f),"aspect-fit viewport")
			check(absf(f.size.aspect()-A.bounds(id).size.aspect())<.001,"no distorted coordinates")
			for row in rows:
				var pos:=Vector3(row[1]+row[3]*.5,0,row[2]+row[4]*.5)
				check(f.has_point(A.project(id,pos,viewport)),"district visible "+row[0])
				check(A.realm(pos)==id,"district classified "+row[0])
	var layout:=Module.read("res://content/regions/willowmere_lilyglass.json")
	check(not layout.is_empty(),"expanded layout accepted by original validator")
	for i in range(107,137):
		check(Cloud.walkable(Cloud.CENTRE.x+i,Cloud.CENTRE.z-3),"Larkglass connected walking line")
	for i in range(21,48):
		check(Fen.holds(Fen.CENTRE+Vector3(i,0,11)),"Sedgewater streamed connection")
	check(not Cloud.walkable(Cloud.CENTRE.x+114,Cloud.CENTRE.z-7),"off-bridge sky void")
	for z in range(7,25):
		check(Cloud.walkable(158.0,Cloud.CENTRE.z+z),"Academy bridge and island ground")
	check(not Cloud.walkable(154.0,-159.0),"Academy bridge side void")
	for x in range(103,153):
		check(Cloud.walkable(Cloud.CENTRE.x+x,Cloud.CENTRE.z+20),"academy wing connected ground")
	check(not Cloud.walkable(Cloud.CENTRE.x+117,Cloud.CENTRE.z+16),"wing bridge side void")
	check(not Fen.holds(Fen.CENTRE+Vector3(27,0,0)),"off-boardwalk wetland void")
	check(A.realm(Fen.CENTRE+Vector3(39,0,11))=="willowmere","annex overrides broad Cloud classifier")
	var grove_rows:=A.CLOUD_DISTRICTS.filter(func(row):return row[0]=="Crown Grove")
	check(grove_rows.size()==1,"Crown Grove appears once")
	if grove_rows.size()==1:
		check(grove_rows[0]==["Crown Grove",18.0,-246.0,24.0,16.0,"settled"],"Crown Grove atlas geometry")
	for z in range(-74,-54):
		check(Cloud.walkable(30.0,Cloud.CENTRE.z+z),"Crown Grove bridge and island")
	check(not Cloud.walkable(33.0,-228.0),"Crown Grove bridge side remains void")
	check(not Cloud.walkable(30.0,-247.0),"Crown Grove north edge remains void")
	print("REALM_ATLAS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
