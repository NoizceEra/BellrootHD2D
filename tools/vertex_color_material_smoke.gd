extends SceneTree
## Foundry kits carry colour only in COLOR_0 (material baseColor is white).
## Every mesh handed out by scenery.mesh_of() for a kit prop must therefore
## render vertex colour as albedo, or placed props appear grey/white in game.
## Also checks the raw GLB surface really carries a colour array, so a future
## kit built without COLOR_0 fails here instead of shipping colourless.
const Scenery := preload("res://scripts/scenery.gd")
const KITS := [
	"fogwood_wave1/fog_bell_post",
	"lantern_bell_family/roadside_lantern_post_tall",
	"chorling_habitats/drizzlet_rain_basin",
	"witness_regions/amber_seed_shrine",
	"icons/bell_emblem_stand",
	"lebellia_charter/calendar_keeper_peg_counter",
	"willowmere_story/reedgate_arch",
	"chimecross_story/garden_wall_gate",
]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var scenery = Scenery.new()
	for id in KITS:
		var mesh: Mesh = scenery.mesh_of(id)
		check(mesh != null, id + " mesh loads")
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			check(colours.size() > 0, id + " surface %d has COLOR_0" % s)
			var varied := false
			for c in colours:
				if c.r < 0.98 or c.g < 0.98 or c.b < 0.98:
					varied = true
					break
			check(varied, id + " surface %d colour is not all white" % s)
			var mat := mesh.surface_get_material(s)
			var uses_vertex := false
			if mat is BaseMaterial3D:
				uses_vertex = (mat as BaseMaterial3D).vertex_color_use_as_albedo
			elif mat is ShaderMaterial:
				uses_vertex = (mat as ShaderMaterial).shader != null
			print(id, " surface ", s, " material=", mat, " vertex_albedo=", uses_vertex,
				" albedo=", (mat as BaseMaterial3D).albedo_color if mat is BaseMaterial3D else "shader")
			check(uses_vertex, id + " surface %d material uses vertex colour as albedo" % s)
	print("vertex_color_material_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
