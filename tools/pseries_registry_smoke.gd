extends SceneTree
const Registry=preload("res://scripts/region_registry.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Catalog=preload("res://scripts/pack_catalog.gd")
const Zones=preload("res://scripts/zones.gd")
const Rooms=preload("res://scripts/interiors.gd")
func _initialize()->void:
	var reg:=Registry.new()
	var ids:Dictionary={}
	for id in reg.entries:
		var row:Dictionary=reg.entries[id]
		if ids.has(id) or reg.destination(row.arrival)!=id:
			push_error("Invalid or duplicate destination "+id)
			quit(1)
			return
		ids[id]=true
		for pack in row.optional_packs:
			if not Catalog.IDS.has(pack):
				quit(1)
				return
	for id in Rooms.LIST:
		# Interior ownership mirrors region_registry: only Cloudgrove and
		# Willowmere Reedgate rooms keep their region streamed while inside;
		# capital/hinterland-local and mainland rooms resolve to "".
		var door:Vector3=Rooms.LIST[id].door
		var expected: String="willowmere" if Willow.reedgate_holds(door) else ("cloudgrove" if Cloud.holds(door) else "")
		if reg.destination(Rooms.entry_spot(id))!=expected:
			push_error("Room ownership mismatch "+id+" expected="+expected+" got="+reg.destination(Rooms.entry_spot(id))+" door_dest="+reg.destination(Rooms.LIST[id].door))
			quit(1)
			return
	var bounds:Rect2=Cloud.rects()[0]
	for r:Rect2 in Cloud.rects():
		bounds=bounds.merge(r)
	bounds=bounds.grow(2)
	var points:Array[Vector2i]=[]
	for x in range(floori(bounds.position.x),ceili(bounds.end.x)):
		for z in range(floori(bounds.position.y),ceili(bounds.end.y)):
			points.append(Vector2i(x,z))
	var start:=Time.get_ticks_usec()
	var expected:Dictionary={}
	for cell in points:
		if Cloud.walkable(cell.x+0.5,cell.y+0.5):
			expected[cell]=true
	var legacy_usec:=Time.get_ticks_usec()-start
	start=Time.get_ticks_usec()
	var occupied:=Cloud.rail_cells()
	for cell in points:
		if occupied.has(cell)!=expected.has(cell):
			push_error("Cell parity mismatch "+str(cell))
			quit(1)
			return
	var index_usec:=Time.get_ticks_usec()-start
	var report:=reg.report()
	report["cell_checks"]=points.size()
	report["occupied_cells"]=occupied.size()
	report["legacy_usec"]=legacy_usec
	report["index_usec"]=index_usec
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries5"))
	var f:=FileAccess.open("res://build/qa/pseries5/registry.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	print("REGISTRY_PASS ",points.size()," cells, ",occupied.size()," occupied, legacy ",legacy_usec," us, indexed ",index_usec," us; ",ids.size()," destinations")
	quit(0)
