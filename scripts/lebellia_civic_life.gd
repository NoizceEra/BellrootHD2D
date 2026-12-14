extends RefCounted
## Authored, cosmetic capital inhabitants. Service NPCs and ecosystem circuits are untouched.
const Willow:=preload("res://scripts/willowmere.gd")
const Lite:=preload("res://scripts/lite.gd")
const CENTRE:=Vector3(420,0,0)
const CLEARANCE:=1.25
const HEARTROOT_RADIUS:=8.0
const SERVICE_CLEARANCE:=3.25
const CENTRAL_TRAFFIC_HALF_WIDTH:=4.5

# [id, ward, display name, sheet, role, lite, ax, az, bx, bz]
# Each circuit is a deliberately short two-point occupational patrol in a clear ward lane.
const ROUTES:Array=[
	["crown_baker_nella","crown","Baker Nella","npc_lebellia_nella","brewer",false,-10,-34,-6,-34],
	["crown_watch_oryx","crown","Royal Watch Oryx","lebellia_guard_frog","tinker",true,10,-34,6,-34],
	["archive_scribe_wisp","archive","Scribe Wisp","owl_archivist","owl_archivist",false,-51,-36,-47,-36],
	["archive_watch_quill","archive","Royal Watch Quill","lebellia_guard_owl","tinker",true,-29,-36,-25,-36],
	["guild_runner_pip","guild","Guild Runner Pip","turtle_bracken","gatherer",true,25,-36,29,-36],
	["guild_watch_marrow","guild","Royal Watch Marrow","lebellia_guard_turtle","tinker",false,47,-36,51,-36],
	["market_porter_clove","market","Porter Clove","npc_lebellia_clove","merchant",false,-50,-15,-46,-15],
	["market_watch_sable","market","Royal Watch Sable","lebellia_guard_rat","tinker",true,-30,15,-26,15],
	["artisan_glazier_fenn","artisan","Glazier Fenn","owl_archivist","tinker",true,26,-15,30,-15],
	["artisan_watch_brass","artisan","Royal Watch Brass","lebellia_guard_frog","tinker",false,46,15,50,15],
	["garden_tender_petal","garden","Garden Tender Petal","turtle_bracken","gatherer",true,-50,36,-46,36],
	["garden_watch_ivy","garden","Royal Watch Ivy","lebellia_guard_owl","tinker",false,-30,36,-26,36],
	["transit_courier_skip","transit","Courier Skip","npc_lebellia_skip","gatherer",false,-10,36,-6,36],
	["transit_watch_stone","transit","Royal Watch Stone","lebellia_guard_turtle","tinker",true,6,36,10,36],
	["lodge_host_mallow","lodge","Host Mallow","owl_archivist","brewer",true,26,36,30,36],
	["lodge_watch_russet","lodge","Royal Watch Russet","lebellia_guard_rat","tinker",false,46,36,50,36],
	["embassy_interpreter_reed","embassy","Interpreter Reed","turtle_bracken","merchant",true,-59,-27,-59,-23],
	["embassy_watch_copper","embassy","Royal Watch Copper","lebellia_guard_frog","tinker",false,-59,23,-59,27],
	["exchange_teamster_bram","exchange","Teamster Bram","merchant","farmer",false,59,-27,59,-23],
	["exchange_watch_lark","exchange","Royal Watch Lark","lebellia_guard_owl","tinker",true,59,23,59,27],
	["watch_cartographer_minnow","watch","Cartographer Minnow","owl_archivist","owl_archivist",true,-16,-54,-12,-54],
	["watch_guard_shell","watch","Royal Watch Shell","lebellia_guard_turtle","tinker",false,12,-54,16,-54],
	["commons_storyteller_burr","commons","Storyteller Burr","turtle_bracken","gatherer",false,-16,54,-12,54],
	["commons_watch_ember","commons","Royal Watch Ember","lebellia_guard_rat","tinker",true,12,54,16,54]
]

static func _point_clear(p:Vector2,layout:Dictionary)->bool:
	var size:Array=layout.get("size",[])
	if size.size()!=2:return false
	var edge:=Vector2(float(size[0])*.5,float(size[1])*.5)
	if absf(p.x)>=edge.x-CLEARANCE or absf(p.y)>=edge.y-CLEARANCE:return false
	if p.length()<HEARTROOT_RADIUS:return false
	# Keep the capital's two axial public thoroughfares free of cosmetic circuits.
	if absf(p.x)<=CENTRAL_TRAFFIC_HALF_WIDTH or absf(p.y)<=CENTRAL_TRAFFIC_HALF_WIDTH:return false
	for building in layout.get("buildings",[]):
		if absf(p.x-float(building.x))<=float(building.w)*.5+CLEARANCE and absf(p.y-float(building.z))<=float(building.d)*.5+CLEARANCE:return false
	for npc in layout.get("npcs",[]):
		if p.distance_to(Vector2(float(npc.x),float(npc.z)))<SERVICE_CLEARANCE:return false
	return true

static func valid_route(route:Array,layout:Dictionary)->bool:
	if route.size()!=10:return false
	var a:=Vector2(float(route[6]),float(route[7]))
	var b:=Vector2(float(route[8]),float(route[9]))
	if a==b:return false
	# Sample the full segment, not merely its endpoints, against authored rectangles.
	for i in 17:
		if not _point_clear(a.lerp(b,float(i)/16.0),layout):return false
	return true

static func build(w:Node,layout:Dictionary)->void:
	var index:=0
	for route:Array in ROUTES:
		if (Lite.on() and not bool(route[5])) or not valid_route(route,layout):continue
		var a:=CENTRE+Vector3(float(route[6]),0,float(route[7]))
		var b:=CENTRE+Vector3(float(route[8]),0,float(route[9]))
		var points:Array[Vector3]=[a,b]
		Willow._resident(w,str(route[3]),a,str(route[2]),"lebellia_civic_"+str(route[0]),points)
		var resident:=w.get_node_or_null("lebellia_civic_"+str(route[0]))
		if resident!=null:
			if str(route[3]).begins_with("lebellia_guard_"):
				var species:String=str(route[3]).trim_prefix("lebellia_guard_")
				var ward:String=str(route[1])
				var suit:String="aegis" if ward in ["crown","guild","embassy","watch"] else ("marshal" if ward in ["archive","market","garden","lodge"] else "watch")
				# Explicit assignment ensures every species wears each of the three suits.
				var uniform:Dictionary={"crown":"aegis","artisan":"marshal","embassy":"watch","archive":"marshal","garden":"watch","exchange":"aegis","guild":"aegis","transit":"watch","watch":"marshal","market":"watch","lodge":"marshal","commons":"aegis"}
				suit=uniform[ward]
				preload("res://scripts/capital_species_3d.gd").attach(resident,"roam_armor_"+species+"_"+suit)
				resident.set_meta("capital_armour",suit)
			resident.configure_ecosystem(100+index,"royal_watch" if str(route[3]).begins_with("lebellia_guard_") else str(route[4]))
			if is_instance_valid(resident.sign):resident.sign.hide()
		index+=1
