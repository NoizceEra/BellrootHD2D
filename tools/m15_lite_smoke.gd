extends SceneTree
const Lite := preload("res://scripts/lite.gd")
func _initialize() -> void:
    var forced: bool = "--lite" in OS.get_cmdline_user_args() or "--low-spec" in OS.get_cmdline_user_args()
    if forced and not Lite.on():
        push_error("LITE_FAIL forced budget ignored")
        quit(1)
        return
    var counts := [[2600, 600], [320, 100], [900, 320], [120, 45], [500, 180]]
    for count in counts:
        var expected: int = count[1] if Lite.on() else count[0]
        if Lite.particles(count[0], count[1]) != expected:
            push_error("LITE_FAIL particle budget")
            quit(1)
            return
    print("LITE_PASS: mobile/browser fallback and five deterministic particle budgets; active=", Lite.on())
    quit(0)
