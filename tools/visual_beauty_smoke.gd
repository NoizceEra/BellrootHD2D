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
    print("VISUAL_BEAUTY_SMOKE_PASS: six grades, lite fallback and both foliage materials")
    quit(0)
