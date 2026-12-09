extends SceneTree
const Look=preload("res://scripts/look.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
func _initialize() -> void:
	var ids:=["Willowmere Court","Shellwright Envoy","Lanternkeeper"]
	var families:=["staff","hook","staff"]
	var canvas:=Image.create_empty(720,640,false,Image.FORMAT_RGBA8)
	canvas.fill(Color("243d35"))
	for i in ids.size():
		var choices: Dictionary={}
		if not Wardrobe.set_preset(choices,ids[i]):
			quit(1)
			return
		var encoded:=Wardrobe.encode(choices,families[i])
		for j in 3:
			var frame:=Look.compose("look:robe0.none."+families[i]+"0|"+encoded,[0,1,3][j],0)
			if frame.is_empty() or not frame.get_used_rect().has_area():
				quit(1)
				return
			frame.resize(200,200,Image.INTERPOLATE_NEAREST)
			canvas.blend_rect(frame,Rect2i(0,0,200,200),Vector2i(j*240+20,i*210+5))
	var folder:="res://build/qa/ren05"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var result:=canvas.save_png(folder+"/wardrobe-ensembles.png")
	print("REN05_WARDROBE_PREVIEW ",result)
	quit(0 if result==OK else 1)
