extends SceneTree
const IDS = ["sailwhorl", "willowsnap_gharial", "spoutling_gargoyle", "rushclaw_grazer"]
const FACING_VECTORS = [
    Vector2.DOWN, Vector2(1,1), Vector2.RIGHT, Vector2(1,-1),
    Vector2.UP, Vector2(-1,-1), Vector2.LEFT, Vector2(-1,1)]
func _initialize():
    var count := 0
    for i in range(8):
        # The browser/desktop enemy dispatch uses this same Pixel.dir_from rule.
        var v: Vector2 = FACING_VECTORS[i]
        if posmod(roundi((PI / 2.0 - v.angle()) / (PI / 4.0)), 8) != i:
            push_error("Facing contract failed")
            quit(1)
            return
    for id in IDS:
        var path: String = "res://art/enemies/" + id + ".png"
        if not ResourceLoader.exists(path, "Texture2D"):
            path = "res://" + id + ".png"
        var tex := load(path) as Texture2D
        if tex == null or tex.get_size() != Vector2(1920,1024):
            push_error("Bad imported texture: " + id)
            quit(1)
            return
        for mobile in [false,true]:
            var sampled: Texture2D = tex
            if mobile:
                var small := tex.get_image()
                small.resize(small.get_width()/2,small.get_height()/2,Image.INTERPOLATE_NEAREST)
                sampled = ImageTexture.create_from_image(small)
            var s := int(sampled.get_height()/8)
            for dir in range(8):
                for col in range(15):
                    var t := AtlasTexture.new()
                    t.atlas = sampled
                    t.region = Rect2(col * s,dir * s,s,s)
                    var im := t.get_image()
                    if im == null or im.get_size() != Vector2i(s,s) or im.get_used_rect().size.x < 10:
                        push_error("Bad atlas cell %s/%d/%d (%s)" % [id,dir,col,mobile])
                        quit(1)  # failure, not SKIP: runner treats 2 as env-skip
                        return
                    count += 1
    print("PASS: ", count, " Godot atlas regions (standard + half size), 8 facing vectors")
    quit(0)
