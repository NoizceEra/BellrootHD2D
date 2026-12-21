extends RefCounted
## Purely visual, nonblocking regional landmarks. Does not alter weather, NPC
## positions, dungeons, interactions, progression or saved world state.
const Zones := preload("res://scripts/zones.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")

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

## A separate shared material for petals/reeds. No per-instance shaders or lights.
static func _petal_material() -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color.WHITE
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.9
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    return mat

## Cluster silhouettes are decorative meshes only: no shadows, physics or AI.
## Reuses one MultiMesh draw surface for all 6 territories.
static func _scatter_blooms(holder: Node3D, zone: Dictionary, colors: Array, lite: bool, seed: RandomNumberGenerator) -> void:
    var petals := PrismMesh.new()
    petals.size = Vector3(0.18, 0.13, 0.28)
    petals.material = _petal_material()
    var instances := MultiMesh.new()
    instances.transform_format = MultiMesh.TRANSFORM_3D
    instances.use_colors = true
    instances.mesh = petals
    var count := 16 if lite else 64
    instances.instance_count = count
    var anchor := Vector3(float(zone.at.x), 0.0, float(zone.at.y))
    for i in count:
        var x := seed.randf_range(5.0, Zones.WIDTH - 5.0)
        var z := seed.randf_range(5.0, Zones.DEPTH - 5.0)
        var world_z := anchor.z + z
        # Road/belfry access and important encounter sight lines remain open.
        var safe := absf(world_z - Zones.road_z(zone)) > 5.5
        var size := seed.randf_range(0.55, 1.0) if safe else 0.12
        var basis := Basis(Vector3.UP, seed.randf_range(-PI, PI))
        basis = basis.scaled(Vector3.ONE * size)
        instances.set_instance_transform(i, Transform3D(basis, Vector3(anchor.x + x, 0.08 * size, world_z)))
        var accent: Color = colors[(i + 1) % colors.size()]
        instances.set_instance_color(i, accent.lightened(0.12))
    var layer := MultiMeshInstance3D.new()
    layer.name = "MeadowBlooms"
    layer.multimesh = instances
    layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    layer.visibility_range_end = 28.0 if lite else 56.0
    # QA 2026-12-21: instances carry world coordinates but the node
    # sat at the map origin, so the visibility range was judged from
    # (0,0,0) — blooms drew at the village/orchard/roots/fogwood
    # spots (no instances anywhere near) and never in their own zone
    # (x110-290, always past the range). Recentre on the zone and
    # stamp the zone-rect AABB so range/frustum culling judge the
    # layer where its instances actually are. Instance world
    # positions are unchanged (transforms shift by -centre).
    var centre := anchor + Vector3(Zones.WIDTH * 0.5, 0.0, Zones.DEPTH * 0.5)
    for i in count:
        var t := instances.get_instance_transform(i)
        t.origin -= centre
        instances.set_instance_transform(i, t)
    layer.position = centre
    layer.custom_aabb = AABB(
        Vector3(-Zones.WIDTH * 0.5, -1.0, -Zones.DEPTH * 0.5),
        Vector3(Zones.WIDTH, 2.0, Zones.DEPTH))
    holder.add_child(layer)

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
    # Same prim cut as village tufts (QA 2026-12-21): near-point top,
    # buried bottom; one band, no caps = 8 prims vs 20, same silhouette.
    grass.rings = 0
    grass.cap_top = false
    grass.cap_bottom = false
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
        # QA 2026-12-21: same origin bug as MeadowBlooms above —
        # world-coordinate instances under a node at (0,0,0) drew at
        # every core spot and never in-zone. Recentre on the zone
        # with a zone-rect AABB; instance world positions unchanged.
        var centre := anchor + Vector3(Zones.WIDTH * 0.5, 0.0, Zones.DEPTH * 0.5)
        for i in count:
            var t := mm.get_instance_transform(i)
            t.origin -= centre
            mm.set_instance_transform(i, t)
        meadow.position = centre
        meadow.custom_aabb = AABB(
            Vector3(-Zones.WIDTH * 0.5, -1.0, -Zones.DEPTH * 0.5),
            Vector3(Zones.WIDTH, 2.0, Zones.DEPTH))
        holder.add_child(meadow)
        _scatter_blooms(holder, zone, colors, lite, seed)
        _details(holder, zone, lite)
        _architecture(holder, zone, lite)

        # A nonblocking scenic model announces the biome without obstructing roads.
        var center: Vector3 = Vector3(anchor.x + Zones.WIDTH * 0.5, 0.0, anchor.z + Zones.DEPTH * 0.48)
        _landmark(holder, zone_name, center, colors, lite)
        # Named scenic join (placement 2026-12-19 11:15): the detail /
        # silhouette / landmark pieces above are named, so the world
        # join sweep never reaches them (85 resident surfaces across
        # the 6 zones). Opt this holder in explicitly — 10 m
        # proximity clusters, 58+6 range and material guards, prims and
        # colours identical, holder group/name untouched. Flora
        # MultiMesh and the WayfinderStone primitive are not ArrayMesh
        # pieces and stay as authored.
        StaticBatch.join_kit_landmarks(holder, 0, true)
        # The established model is the region's readable landmark. No
        # extra blocking rock cluster is placed on the player's sightline.

## One scenic model, draw-call ratchet style (QA Fogwood profile
## 2026-12-18): these 36 models were raw multi-node GLB instances
## (arch alone 72 nodes x2 zones = 144 surfaces) with no range cull
## and shadows on, resident from every spot on the map. Join each
## into one surface per material like main._prop, cull at the
## streamed-scenery radius, and skip the shadow pass — silhouettes
## at 0.33-0.85 scale lose nothing. Scenes the join refuses keep
## their authored nodes but still get the cull + shadow-off.
static func _scenic_model(asset_id: String, node_name: String) -> Node3D:
    var scene := load("res://art/models/%s.glb" % asset_id) as PackedScene
    if scene == null:
        return null
    var merged := StaticBatch.merged_prop_mesh(scene)
    if merged != null:
        var mi := MeshInstance3D.new()
        mi.name = node_name
        mi.mesh = merged
        mi.visibility_range_end = 58.0
        mi.visibility_range_end_margin = 6.0
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        return mi
    var model := scene.instantiate() as Node3D
    model.name = node_name
    for node in model.find_children("*", "GeometryInstance3D", true, false):
        var gi := node as GeometryInstance3D
        gi.visibility_range_end = 58.0
        gi.visibility_range_end_margin = 6.0
        gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return model

## Scenic clusters use existing Bellroot meshes and avoid quest landmarks.
## Keeping them far from roads prevents collisions or NPC occlusion.
static func _details(holder: Node3D, zone: Dictionary, lite: bool) -> void:
    var palette := {
        "Reedmarsh": ["lilypad", "fern"],
        "Amber Fields": ["flowers_gold", "dewbush"],
        "Glasswater Shore": ["flowers_blue", "crystals"],
        "Emberdeep": ["shroom_amber", "mossy_rock"],
        "Starfall Heights": ["shroom_violet", "crystals"],
        "The Silent Root": ["shroom_violet", "mossy_rock"]
    }
    var ids: Array = palette.get(str(zone.name), [])
    var anchor := Vector3(float(zone.at.x), 0.0, float(zone.at.y))
    for i in range(1 if lite else 3):
        var asset_id: String = str(ids[i % ids.size()])
        var model := _scenic_model(asset_id, "ScenicDetail_%d" % i)
        if model == null:
            continue
        var x := 11.0 + float(i) * 18.0
        var z := 10.0 if i % 2 == 0 else 15.0
        model.position = anchor + Vector3(x, 0, z)
        model.rotation.y = float(i) * 1.31
        model.scale = Vector3.ONE * (0.46 if lite else 0.65)
        holder.add_child(model)

## Small region-coded architectural silhouettes using existing Bellroot art.
## Decorative only: no collision shapes, travel edges, lore or map data.
static func _architecture(holder: Node3D, zone: Dictionary, lite: bool) -> void:
    var sets := {
        "Reedmarsh": ["arch", "lantern_string"],
        "Amber Fields": ["stall", "windmill"],
        "Glasswater Shore": ["arch", "observatory"],
        "Emberdeep": ["forge", "winch"],
        "Starfall Heights": ["observatory", "storm_rod"],
        "The Silent Root": ["root_arch", "statue"]
    }
    var ids: Array = sets.get(str(zone.name), [])
    if ids.is_empty():
        return
    var anchor := Vector3(float(zone.at.x), 0.0, float(zone.at.y))
    for i in range(1 if lite else 2):
        var asset := str(ids[i])
        var detail := _scenic_model(asset, "CulturalSilhouette_%d" % i)
        if detail == null:
            continue
        # North-edge scenic display; away from road_z and mapped dungeon doors.
        detail.position = anchor + Vector3(9.0 + i * 42.0, 0.0, 3.5)
        detail.scale = Vector3.ONE * (0.33 if lite else 0.44)
        detail.rotation.y = 0.35 + float(i) * 1.9
        holder.add_child(detail)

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
    var model := _scenic_model(str(choice[0]), "IdentityLandmark")
    if model != null:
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
    # Opt 2026-12-19: named stone is exempt from cull_unmerged and drew
    # at any distance (6 far surfaces at every census spot).
    base.visibility_range_end = 58.0
    base.visibility_range_end_margin = 6.0
    holder.add_child(base)
