extends SceneTree
## Shader warm-up: runs once under the card, finishes, reveals the game, leaves no stray nodes. Run with -- --force-warmup [--shot=<png>]
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var w:Node=load("res://main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	var wu:Node=w.warmup
	if wu==null:
		print("WARMUP checks=0 failures=1 (no warmup created; pass --force-warmup)")
		quit(1)
		return
	var fails:=0
	var t0:=Time.get_ticks_msec()
	print("items to warm: ",wu.items.size())
	if wu.items.size()+wu.reveal.size()<30: fails+=1
	if wu.reveal.is_empty(): fails+=1
	var shot:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):shot=a.substr(7)
	var taken:=false
	while wu.running and Time.get_ticks_msec()-t0<120000:
		await process_frame
		if shot!="" and not taken and wu.bar.value>0.5:
			root.get_texture().get_image().save_png(shot)
			taken=true
	for entry in wu.hidden:
		if is_instance_valid(entry[0]) and entry[0].layers==wu.HIDDEN_LAYER:
			fails+=1
			print("still hidden: ",entry[0].get_path())
			break
	if w.camera.cull_mask & wu.HIDDEN_LAYER == 0: fails+=1
	print("warmup stats: ",wu.stats," wall=",(Time.get_ticks_msec()-t0)/1000.0)
	if wu.running: fails+=1
	await process_frame
	if is_instance_valid(wu.layer) and wu.layer.is_inside_tree(): fails+=1
	print("WARMUP checks=7 failures=",fails)
	quit(1 if fails>0 else 0)
