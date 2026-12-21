extends SceneTree
## headless: godot --headless --path . --script res://tools/visual_beauty_smoke.gd
const Grade := preload("res://scripts/visual_grade.gd")
const Vistas := preload("res://scripts/region_vistas.gd")

func _initialize() -> void:
    var scene_env := Environment.new()
    scene_env.adjustment_saturation = 1.0
    scene_env.adjustment_contrast = 1.0
    for zone in ["Reedmarsh", "Amber Fields", "Glasswater Shore", "Emberdeep", "Starfall Heights", "The Silent Root"]:
        var desired: Vector2 = Grade.target(zone, false)
        if desired.x < 0.85 or desired.x > 1.2 or desired.y < 0.95 or desired.y > 1.14:
            push_error("V01_FAIL: regional grade exceeds restrained limits " + zone)
            quit(1)
            return
        Grade.apply(scene_env, zone, false, 5.0)
        if absf(scene_env.adjustment_saturation - desired.x) > 0.001:
            push_error("V01_FAIL: grade did not converge " + zone)
            quit(1)
            return
    Grade.apply(scene_env, "Amber Fields", true, 5.0)
    if absf(scene_env.adjustment_saturation - 1.0) > 0.001:
        push_error("V01_FAIL: lite should return to neutral grade")
        quit(1)
        return
    if not Vistas._flora_material() is StandardMaterial3D or not Vistas._wind_flora_material() is ShaderMaterial:
        push_error("V02_FAIL: foliage must offer still and shader paths")
        quit(1)
        return
    var holder := Node3D.new()
    var zone: Dictionary = {"at": Vector2(110, -50)}
    var seed := RandomNumberGenerator.new()
    seed.seed = 81634
    Vistas._scatter_blooms(holder, zone, Vistas.ACCENTS["Reedmarsh"], true, seed)
    var blooms: MultiMeshInstance3D = holder.get_node_or_null("MeadowBlooms")
    if blooms == null or blooms.multimesh.instance_count != 16 or holder.get_child_count() != 1:
        push_error("V02_FAIL: lite blooms must remain one 16-instance decorative draw surface")
        quit(1)
        return
    # QA 2026-12-21: layer recentred on the zone (110,-50)+30,25 with
    # a zone-rect AABB; instance world positions stay inside the zone.
    # At the map origin the range cull drew blooms at core spots and
    # never in-zone.
    if blooms.position != Vector3(140, 0, -25) or not blooms.custom_aabb.has_volume():
        push_error("V02_FAIL: blooms layer must sit at zone centre with custom AABB")
        quit(1)
        return
    for i in blooms.multimesh.instance_count:
        var world_pos: Vector3 = blooms.position + blooms.multimesh.get_instance_transform(i).origin
        if world_pos.x < 110.0 or world_pos.x > 170.0 or world_pos.z < -50.0 or world_pos.z > 0.0:
            push_error("V02_FAIL: bloom instance world position outside its zone")
            quit(1)
            return
    holder.free()
    for zone_name in Vistas.ACCENTS:
        var zone_detail := Node3D.new()
        var region := {"name": zone_name, "at": Vector2(110, -50)}
        Vistas._details(zone_detail, region, true)
        if zone_detail.get_child_count() != 1:
            push_error("V02_FAIL: lite scenic detail missing in " + zone_name)
            quit(1)
            return
        zone_detail.free()
    print("VISUAL_BEAUTY_SMOKE_PASS: six grades, lite fallback, wind materials, bloom budget and scenic details")
    quit(0)
