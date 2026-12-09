extends SceneTree
const Look=preload("res://scripts/look.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
func _initialize() -> void:
	var ids: Array[String]=["Amber Artisan","Moonweave Traveler","Rosewood Sentinel"]
	var families: Array[String]=["hammer","staff","sword"]
	var canvas:=Image.create_empty(720,640,false,Image.FORMAT_RGBA8)
	canvas.fill(Color("1c2821"))
	for i in range(ids.size()):
		var choice: Dictionary={}
		Wardrobe.set_preset(choice,ids[i])
		var encoded:=Wardrobe.encode(choice,families[i])
		for j in range(3):
			var frame:=Look.compose("look:robe0.none."+families[i]+"0|"+encoded,[0,1,3][j],0)
			frame.resize(240,240,Image.INTERPOLATE_NEAREST)
			# Draw 3 rows of 200px each with transparent sprite on a warm forest background.
			frame.resize(200,200,Image.INTERPOLATE_NEAREST)
			canvas.blend_rect(frame,Rect2i(0,0,200,200),Vector2i(j*240+20,i*210+5))
	var result:=canvas.save_png("res://build/qa/settlements/wardrobe-ensembles.png")
	print("WARDROBE_PREVIEW ",result)
	quit(0 if result==OK else 1)
