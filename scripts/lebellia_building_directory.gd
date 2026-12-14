extends RefCounted
## Names attach to existing authored building facades. No new collision.
const NAMES={"-48,-45":"Rootsong Library","-28,-45":"Ledgerbindery","-48,-27":"Ink & Quill House","-28,-27":"Witness Archive","28,-45":"Charter Academy","48,-45":"Charter Hall","28,-27":"Wayfarer Guild Annex","48,-27":"Sparring Register","-48,-9":"Saffron Exchange","-28,-9":"Copperleaf Mercantile","-48,9":"Spice Court","-28,9":"Seed & Sundry","28,-9":"Brasswright Workshop","48,-9":"Glassbell Foundry","28,9":"Lanternwright Atelier","48,9":"Toolmakers' House","28,27":"Hearthroot Inn","48,27":"Chorling Care House","28,45":"Wayfarers' Kitchen","48,45":"Quiet Bough Lodge","0,-44":"Hall of the Crown","-15,-44":"West Council Tower","15,-44":"East Watch Tower","-13,44":"Wayfarer Posthouse","13,44":"Roadkeepers' Office","-49,44":"Petalglass Conservatory","-27,44":"Lantern Garden Nursery","-66,-36":"Western Guest House","-66,-18":"House of Many Banners","-66,18":"Southern Embassy","-66,36":"Translation House","66,-36":"Freight Registry","66,-18":"Golden Freight Hall","66,18":"Caravan Supply House","66,36":"Wagonwrights' Depot","-27,-60":"Northwatch Observatory","27,-60":"Survey Records House","-27,60":"Commons Kitchen","27,60":"Storytellers' Hall"}
static func build(w:Node,layout:Dictionary)->void:
	var root:=Node3D.new();root.name="CapitalBuildingDirectory";w.add_child(root)
	var buildings:Array=layout.get("buildings",[])

	for i in buildings.size():
		var b:Dictionary=buildings[i]
		var key:=str(int(b.x))+","+str(int(b.z))
		if not NAMES.has(key):continue
		var l:=Label3D.new();l.name="BuildingName_"+str(i);l.text=NAMES[key]
		l.position=Vector3(420+float(b.x),minf(float(b.h)-.32,3.05),float(b.z)+float(b.d)/2+.23)
		l.font_size=23;l.pixel_size=.005;l.outline_size=5;l.modulate=Color("f8dfaa")
		l.visibility_range_end=13;l.billboard=BaseMaterial3D.BILLBOARD_DISABLED
		root.add_child(l)
