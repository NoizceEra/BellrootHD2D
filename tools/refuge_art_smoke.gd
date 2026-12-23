extends SceneTree
## Underroot refuge residents must compose visible idle art from imported sheets.
func _initialize()->void:
	var life=load("res://scripts/underroot/refuge_life.gd")
	var failures:=0
	for id in life.CLOTHES:
		var texture:ImageTexture=life._resident_frame(id,0,0)
		var image:Image=texture.get_image() if texture!=null else null
		if image==null or image.is_compressed() or image.is_invisible():
			failures+=1
			push_error("blank resident: "+id)
	print("REFUGE_ART %d checks, %d failures" % [life.CLOTHES.size(),failures])
	quit(0 if failures==0 else 1)
