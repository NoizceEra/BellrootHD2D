extends SceneTree
const Packs=preload("res://scripts/optional_packs.gd")
const Fx=preload("res://scripts/pixelfx.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func wait_pack(p:Node,id:String)->void:
	for i in 1000:
		if p.state(id)!="loading":return
		await create_timer(.02).timeout
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].begins_with("http://127.0.0.1:"):quit(2);return
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://build/web/packs/manifest.json"))
	var p:=Packs.new()
	root.add_child(p)
	p.cache_prefix="qa_ur22_"+str(Time.get_ticks_usec())+"_"+str(randi())+"_"
	var path:String="user://"+p.cache_prefix+manifest.fog.file
	check("initial optional sheet absent",not Fx.has_sheet("optional/fog"))
	p.configure(args[0]+"/missing",manifest)
	p.request_pack("fog")
	await wait_pack(p,"fog")
	check("404 rejected",p.state("fog")=="failed" and p.failures.fog==1)
	check("missing pack not mounted or cached",not Fx.has_sheet("optional/fog") and not FileAccess.file_exists(path))
	p.request_pack("fog")
	check("retry cooldown",p.state("fog")=="failed" and p.failures.fog==1)
	# Failed request leaves core rendering resources available.
	check("core combat sheet unaffected",Fx.has_sheet("holy/heal"))
	check("unrelated pack idle",p.state("falling-leaves")=="idle")
	p.base=args[0]+"/packs"
	p.retry_at.fog=0
	p.request_pack("fog")
	await wait_pack(p,"fog")
	check("valid retry mounted",p.state("fog")=="ready" and Fx.has_sheet("optional/fog"))
	var fx:=Fx.new()
	fx.setup("optional/fog",{"height":4.4})
	check("real texture loaded",not fx.frames.is_empty() and fx._sprite.texture!=null)
	fx.free()
	var c:=Packs.new()
	root.add_child(c)
	c.cache_prefix=p.cache_prefix
	c.configure(args[0]+"/missing",manifest)
	c.request_pack("fog")
	check("valid cache reuse",c.state("fog")=="ready" and c.cache_hits==1 and c.downloaded_bytes==0)
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f!=null:
		f.store_string("corrupt fixture")
		f.close()
	var d:=Packs.new()
	root.add_child(d)
	d.cache_prefix=p.cache_prefix
	d.configure(args[0]+"/packs",manifest)
	d.request_pack("fog")
	await wait_pack(d,"fog")
	check("corrupt cache replaced via verified download",d.state("fog")=="ready" and d.cache_hits==0 and d.downloaded_bytes==int(manifest.fog.bytes) and FileAccess.get_sha256(path)==manifest.fog.sha256)
	DirAccess.remove_absolute(path)
	for n in [p,c,d]:n.queue_free()
	await process_frame
	print("UNDERROOT_PACK_RECOVERY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
