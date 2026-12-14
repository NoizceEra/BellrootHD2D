extends RefCounted
## Diverse local citizens, no new service or network authority.
const Willow=preload("res://scripts/willowmere.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Civic=preload("res://scripts/lebellia_civic_life.gd")
const CENTER=Vector3(420,0,0)
static func records()->Array:
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://content/regions/lebellia_population.json"))
	return data if data is Array else []
static func build(w:Node,layout:Dictionary)->void:
	var i:=0
	for row in records():
		var a:=Vector3(float(row.a[0]),0,float(row.a[1]))
		var b:=Vector3(float(row.b[0]),0,float(row.b[1]))
		if not Civic.valid_route([row.id,row.ward,"",row.base,row.role,true,a.x,a.z,b.x,b.z],layout):continue
		var key:="lebellia_population_%02d"%i
		var points:Array[Vector3]=[CENTER+a,CENTER+b]
		Willow._resident(w,str(row.base),points[0],"",key,points)
		var citizen:=w.get_node_or_null(key) as Sprite3D
		if citizen!=null:
			Models.attach(citizen,str(row.id))
			citizen.configure_ecosystem(400+i,str(row.role))
			if is_instance_valid(citizen.sign):citizen.sign.hide()
		i+=1
