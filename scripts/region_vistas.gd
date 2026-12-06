extends RefCounted
## Purely visual, nonblocking regional landmarks. Does not alter weather, NPC
## positions, dungeons, interactions, progression or saved world state.
const Zones := preload("res://scripts/zones.gd")

const ACCENTS := {
    "Reedmarsh": [Color("90b76b"), Color("b4d5a0"), Color("d7c77d")],
    "Amber Fields": [Color("b49b54"), Color("ebd47b"), Color("b79b6a")],
    "Glasswater Shore": [Color("8ac2c9"), Color("b9dfe2"), Color("d2e8da")],
    "Emberdeep": [Color("a86c58"), Color("df9872"), Color("c27860")],
    "Starfall Heights": [Color("888cb8"), Color("b8a7d4"), Color("b2bfdc")],
    "The Silent Root": [Color("575669"), Color("888498"), Color("827c9c")]
}

static func _flora_material() -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("e3e2dc")
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.96
    mat.metallic = 0.0
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    return mat

## Wind only bends the upper grass tips. A single shader draws all blades;
## mobile/lite keeps the existing still StandardMaterial3D for reliability.
static func _wind_flora_material() -> ShaderMaterial:
    var shader := Shader.new()
    shader.code = """
shader_type spatial;
render_mode cull_disabled;
void vertex() {
    float tip = clamp((VERTEX.y + 0.275) / 0.55, 0.0, 1.0);
    float gust = sin(TIME * 1.2 + float(INSTANCE_ID) * 0.71 + VERTEX.z * 0.9);
    VERTEX.x += gust * 0.055 * tip;
}
void fragment() {
    ALBEDO = COLOR.rgb;
    ROUGHNESS = 0.96;
}
"""
    var mat := ShaderMaterial.new()
    mat.shader = shader
    return mat

static func _stone_material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    return mat

static func build(host: Node3D, lite: bool) -> void:
    var seed := RandomNumberGenerator.new()
    seed.seed = 81634
    var grass := CylinderMesh.new()
    grass.top_radius = 0.006
    grass.bottom_radius = 0.065
    grass.height = 0.55
    grass.radial_segments = 4
    grass.rings = 1
    var grass_material: Material = _flora_material() if lite else _wind_flora_material()
    grass.material = grass_material
    for zone in Zones.LIST:
        var zone_name: String = str(zone.name)
        var colors: Array = ACCENTS.get(zone_name, ACCENTS["Reedmarsh"])
        var anchor: Vector3 = Vector3(float(zone.at.x), 0.0, float(zone.at.y))
        var holder := Node3D.new()
        holder.name = "Vista_" + zone_name.replace(" ", "_")
        holder.add_to_group("bellroot_regional_vistas")
        host.add_child(holder)

        # An inexpensive MultiMesh layer brings a different plant silhouette
        # and palette into each region. Stay clear of both traversable roads.
        var count: int = 38 if lite else 142
        var mm := MultiMesh.new()
        mm.transform_format = MultiMesh.TRANSFORM_3D
        mm.use_colors = true
        mm.mesh = grass
        mm.instance_count = count
        for i in count:
            var x: float = seed.randf_range(4.0, Zones.WIDTH - 3.0)
            var z: float = seed.randf_range(3.0, Zones.DEPTH - 3.0)
            # Regional roads sit at +/-36. Keep the ground and sky clear for
            # wayfinding, player silhouettes and camera-facing NPC dialogue.
            var road_z: float = Zones.road_z(zone)
            var near_road: bool = absf(anchor.z + z - road_z) < 4.5
            var base_size: float = seed.randf_range(0.62, 1.23)
            if near_road:
                base_size *= 0.40
            var basis := Basis(Vector3.UP, seed.randf_range(-PI, PI))
            basis = basis.scaled(Vector3(base_size * 0.75, base_size, base_size * 0.75))
            mm.set_instance_transform(i, Transform3D(basis, Vector3(anchor.x + x, 0.18 * base_size, anchor.z + z)))
            var tint: Color = colors[i % colors.size()]
            mm.set_instance_color(i, tint.lerp(Color.WHITE, seed.randf_range(0.0, 0.12)))
        var meadow := MultiMeshInstance3D.new()
        meadow.name = "PaletteFlora"
        meadow.multimesh = mm
        meadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        meadow.visibility_range_end = 36.0 if lite else 80.0
        holder.add_child(meadow)

        # A nonblocking scenic model announces the biome without obstructing roads.
        var center: Vector3 = Vector3(anchor.x + Zones.WIDTH * 0.5, 0.0, anchor.z + Zones.DEPTH * 0.48)
        _landmark(holder, zone_name, center, colors, lite)
        # The established model is the region's readable landmark. No
        # extra blocking rock cluster is placed on the player's sightline.

## An established HD-2D model gives each region a deliberate silhouette.
## The landmark is scenic, never a new quest marker or movement barrier.
static func _landmark(holder: Node3D, name: String, center: Vector3, colors: Array, lite: bool) -> void:
    var model_ids := {
        "Reedmarsh": ["spirit_lantern", 0.85],
        "Amber Fields": ["gold_tree", 0.52],
        "Glasswater Shore": ["ice_spire", 0.8],
        "Emberdeep": ["forge", 0.57],
        "Starfall Heights": ["float_rock", 0.88],
        "The Silent Root": ["root_arch", 0.7]
    }
    var choice: Array = model_ids.get(name, model_ids["Reedmarsh"])
    var scene: PackedScene = load("res://art/models/%s.glb" % str(choice[0]))
    var model: Node3D = scene.instantiate()
    model.name = "IdentityLandmark"
    model.position = center + Vector3(4.0, 0.0, -1.5)
    model.scale = Vector3.ONE * float(choice[1]) * (0.86 if lite else 1.0)
    model.rotation.y = 0.44
    holder.add_child(model)

    # A subtle colored wayfinding stone instead of a bright floating prompt.
    var pebble := CylinderMesh.new()
    pebble.top_radius = 0.56
    pebble.bottom_radius = 0.66
    pebble.height = 0.16
    pebble.radial_segments = 8
    var base := MeshInstance3D.new()
    base.name = "WayfinderStone"
    base.mesh = pebble
    base.material_override = _stone_material((colors[0] as Color).darkened(0.22))
    base.position = center + Vector3(4.0, 0.10, -1.5)
    base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    holder.add_child(base)
