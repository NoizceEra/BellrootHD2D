extends SceneTree
## Headless check for the pixelfx sprite-sheet pipeline.
## Run: <godot console> --headless --path . --script tools/test_pixelfx.gd

const Combat := preload("res://scripts/combat.gd")

const SHEETS := [
	"fire/fireball",
	"ice/frost-nova",
	"lightning/thunderclap",
	"nature/quake",
	"impacts/hit-spark",
	"melee/sword-slash",
	"holy/heal/heal",
	"holy/smite",
	"arcane/mana-burst",
	"weather/rain/rain",
	"weather/fog/fog",
	"weather/snow/snow",
	"weather/storm/storm",
	"weather/god-rays/god-rays",
	"weather/god-rays/god-rays-web",
	"weather/fireflies/fireflies-web",
	"weather/falling-leaves/falling-leaves-web",
	"weather/fog/fog-web",
]

func _initialize() -> void:
	var fails := 0
	print("pixelfx selftest")
	for id in SHEETS:
		if not PixelFX.has_sheet(id):
			print("  FAIL missing sheet: ", id)
			fails += 1
			continue
		var fx := PixelFX.new()
		fx.setup(id, {})
		var n: int = fx.frames.size()
		var cell: Vector2 = fx.frames[0].size if n > 0 else Vector2.ZERO
		var ok: bool = n > 1 and cell.x > 0.0 and cell.y > 0.0
		if id.ends_with("-web"):
			var tex_size: Vector2=fx._sprite.texture.get_size()
			ok=ok and tex_size.x<=2400 and tex_size.y<=2160
			for frame in fx.frames:
				ok=ok and frame.end.x<=tex_size.x and frame.end.y<=tex_size.y
		print("  %s %-28s frames=%-4d cell=%dx%d fps=%.0f" % ["OK  " if ok else "FAIL", id, n, int(cell.x), int(cell.y), fx.fps])
		if not ok:
			fails += 1
		fx.free()

	var first:=PixelFX.new()
	var second:=PixelFX.new()
	first.setup("fire/fireball",{"fps":12})
	var hits:=PixelFX.metadata_hits
	second.setup("fire/fireball",{})
	var independent:=first.frames.size()==second.frames.size() and first.fps==12 and PixelFX.metadata_hits==hits+1
	first.frames.clear()
	independent=independent and not second.frames.is_empty() and PixelFX.metadata_cache.size()<=PixelFX.METADATA_CAP
	print("  ", "OK" if independent else "FAIL"," metadata cache reuse, independent animation state")
	if not independent:
		fails+=1
	first.free()
	second.free()
	# live spawn into a 3D tree: every element a skill can pick must produce a billboarded sprite
	var root := Node3D.new()
	get_root().add_child(root)
	for el in Combat.SKILL_FX.keys():
		var id := PixelFX.pick(Combat.SKILL_FX[el])
		var fx := PixelFX.spawn(root, id, Vector3(0, 1, 0), {"height": 2.6, "additive": true})
		if fx == null:
			print("  FAIL spawn for element %s (candidates %s)" % [el, Combat.SKILL_FX[el]])
			fails += 1
			continue
		var sprite_ok: bool = fx.get_child_count() == 1 and fx.get_child(0) is Sprite3D
		print("  %s spawn %-9s -> %-26s sprite3d=%s" % ["OK  " if sprite_ok else "FAIL", el, id, sprite_ok])
		if not sprite_ok:
			fails += 1
		fx.free()
	root.free()

	print("pixelfx: %d sheets checked, %d failures" % [SHEETS.size(), fails])
	quit(1 if fails > 0 else 0)
