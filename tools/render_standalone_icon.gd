extends SceneTree
func _init()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2:
		push_error("Usage: --script render_standalone_icon.gd -- <svg> <png>")
		quit(2)
		return
	var svg:=FileAccess.get_file_as_string(args[0])
	if svg.is_empty():
		quit(3)
		return
	svg=svg.replace('viewBox="0 0 32 32"','width="32" height="32" viewBox="0 0 32 32"')
	var image:=Image.new()
	var err:=image.load_svg_from_string(svg,8.0)
	if err!=OK or image.get_width()!=256 or image.get_height()!=256:
		push_error("Existing favicon SVG did not rasterize at 256x256")
		quit(4)
		return
	quit(0 if image.save_png(args[1])==OK else 5)
