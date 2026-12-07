extends SceneTree
## Export stable class-local skill IDs, names and icon source types for art generation.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Data := preload("res://scripts/data.gd")

func _initialize() -> void:
	var rows: Array = []
	for cls in Data.CLASSES:
		for i in Paths.END_INDEX:
			var a: Dictionary = Skills.base(cls, str(i))
			if a.is_empty():
				push_error("Missing catalog entry: %s/%d" % [cls, i])
				quit(1)
				return
			var row := {"cls": cls, "id": i, "name": str(a.name),
				"kind": str(a.kind), "style": str(a.get("style", "")),
				"level": Skills.unlock_level(str(i)),
				"element": str(a.get("element", Data.CLASSES[cls].element))}
			for stat in ["dmg", "amount", "cd", "cost", "radius", "range", "distance", "jumps", "ticks", "dur"]:
				if a.has(stat):
					row[stat] = a[stat]
			rows.append(row)
	if rows.size() != 220:
		push_error("Expected 220 abilities, found " + str(rows.size()))
		quit(1)
		return
	var f := FileAccess.open("res://tools/skill_icon_catalog.json", FileAccess.WRITE)
	if f == null:
		push_error("Cannot write skill art catalog")
		quit(1)
		return
	f.store_string(JSON.stringify(rows, "  "))
	f.close()
	print("SKILL_ICON_CATALOG_PASS: %d stable class-local records" % rows.size())
	quit(0)
