extends SceneTree
const Packs=preload("res://scripts/optional_packs.gd")
const Fx=preload("res://scripts/pixelfx.gd")
var fails:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		fails+=1
func wait_for(p:Node,id:String)->void:
	for i in 500:
		if p.state(id)!="loading":
			return
		await create_timer(.02).timeout
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].begins_with("http://127.0.0.1:"):
		quit(2)
		return
	if not FileAccess.file_exists("res://build/qa/pseries4/packs/manifest.json"):
		print("SKIP pseries_optional_http: run tools/pseries_optional_http_fixture.py first to build build/qa/pseries4/packs")
		quit(2)
		return
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://build/qa/pseries4/packs/manifest.json"))
	var p:=Packs.new()
	root.add_child(p)
	p.cache_prefix="qa_pseries4_"
	for r in manifest.values():
		DirAccess.remove_absolute("user://"+p.cache_prefix+r.file)
	p.configure(args[0]+"/bad",manifest)
	p.request_pack("fog")
	await wait_for(p,"fog")
	check(p.state("fog")=="failed" and not Fx.has_sheet("optional/fog"),"same-length tampered pack rejected before mount")
	check(not FileAccess.file_exists("user://"+p.cache_prefix+manifest.fog.file),"corrupt download never cached")
	p.request_pack("fog")
	check(p.state("fog")=="failed" and p.failures.fog==1,"retry cooldown")
	p.base=args[0]+"/packs"
	p.retry_at.fog=0
	p.request_pack("fog")
	await wait_for(p,"fog")
	check(p.state("fog")=="ready" and Fx.has_sheet("optional/fog"),"valid retry mounts")
	check(p.state("falling-leaves")=="idle" and not Fx.has_sheet("optional/falling-leaves"),"unrequested pack remains unloaded")
	var fx:=Fx.new()
	fx.setup("optional/fog",{"height":4.4})
	check(not fx.frames.is_empty() and fx._sprite.texture!=null,"mounted raw PNG/JSON renders")
	fx.free()
	p.request_pack("falling-leaves")
	await wait_for(p,"falling-leaves")
	check(p.state("falling-leaves")=="ready" and p.downloaded_bytes==int(manifest.fog.bytes)+int(manifest["falling-leaves"].bytes),"separate HTTP downloads")
	var cache:=Packs.new()
	root.add_child(cache)
	cache.cache_prefix=p.cache_prefix
	cache.configure(args[0]+"/missing",manifest)
	cache.request_pack("fog")
	check(cache.state("fog")=="ready" and cache.cache_hits==1 and cache.downloaded_bytes==0,"verified local cache reuse without HTTP")
	for r in manifest.values():
		DirAccess.remove_absolute("user://"+p.cache_prefix+r.file)
	print("OPTIONAL_HTTP_RESULT ",fails)
	quit(0 if fails==0 else 1)
