extends RefCounted
## Data-only layout compiler. No executable script paths or arbitrary materials.
const Catalog=preload("res://scripts/pack_catalog.gd")
const MATERIALS=["cobble","wood","white","blue","gold","seed_glow","grass","path","water","lily"]
const KINDS=["box","prism","cylinder","tree","label"]
static func number(v:Variant,lo:float,hi:float)->bool:
	return (v is float or v is int) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi
static func vector(v:Variant,lo:float,hi:float)->bool:
	return v is Array and v.size()==3 and v.all(func(n):return number(n,lo,hi))
static func vec(v:Array)->Vector3:
	return Vector3(v[0],v[1],v[2])
static func valid(d:Variant)->bool:
	if not d is Dictionary or d.get("schema")!=1:
		return false
	var rx:=RegEx.new()
	rx.compile("^[a-z][a-z0-9_]{0,47}$")
	if not d.get("id") is String or rx.search(d.id)==null or not d.get("name") is String or d.name.length()>80:
		return false
	var b:Variant=d.get("bounds")
	if not b is Array or b.size()!=4 or not number(b[0],-500,500) or not number(b[1],-500,500) or not number(b[2],1,100) or not number(b[3],1,100):
		return false
	var packs:Variant=d.get("optional_packs")
	if not packs is Array or packs.size()>Catalog.IDS.size() or not packs.all(func(id):return Catalog.IDS.has(id)):
		return false
	var rows:Variant=d.get("objects")
	if not rows is Array or rows.is_empty() or rows.size()>256:
		return false
	for r in rows:
		if not r is Dictionary or not KINDS.has(r.get("kind")) or not vector(r.get("position"),-500,500):
			return false
		var p:Array=r.position
		if p[0]<b[0] or p[0]>b[0]+b[2] or p[2]<b[1] or p[2]>b[1]+b[3] or not number(p[1],-20,30):
			return false
		match r.kind:
			"box","prism":
				if not vector(r.get("size"),.01,100) or not MATERIALS.has(r.get("material")) or not r.get("solid",false) is bool or (r.kind=="prism" and r.get("solid",false)):
					return false
			"cylinder":
				if not MATERIALS.has(r.get("material")) or not number(r.get("top"),0,10) or not number(r.get("bottom"),.01,10) or not number(r.get("height"),.01,30) or not number(r.get("sides"),3,24) or int(r.sides)!=float(r.sides):
					return false
			"tree":
				if not r.get("color") is String or r.color.length()!=6 or not Color.html_is_valid(r.color):
					return false
			"label":
				if not r.get("text") is String or r.text.length()>80:
					return false
	return true
static func read(path:String)->Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()>128000:
		return {}
	var d:Variant=JSON.parse_string(f.get_as_text())
	return d if valid(d) else {}
static func build(world:Node,d:Dictionary,at:Callable,materials:Dictionary,tree:Callable,label:Callable)->bool:
	if not valid(d):
		return false
	for r in d.objects:
		if r.has("material") and not materials.has(r.material):
			return false
	for r in d.objects:
		var p:Vector3=vec(r.position)
		p=at.call(p.x,p.y,p.z)
		match r.kind:
			"box":world._box(p,vec(r.size),materials[r.material],r.get("solid",false))
			"prism":
				var mesh:=PrismMesh.new()
				mesh.size=vec(r.size)
				world._mesh(mesh,p,materials[r.material])
			"cylinder":world._cyl(p,r.top,r.bottom,r.height,materials[r.material],int(r.sides))
			"tree":tree.call(world,p,Color(r.color))
			"label":label.call(world,p,r.text)
	return true
