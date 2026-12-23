extends Node
## Optional cosmetic data only. No gameplay dependency or core resource replacement.
signal ready_pack(id:String)
const Catalog:=preload("res://scripts/pack_catalog.gd")
const IDS:=Catalog.IDS
const MAX_BYTES:=Catalog.MAX_BYTES
const RETRY_MS:=30000
var manifest:Dictionary={}
var base:=""
var states:Dictionary={}
var requests:Dictionary={}
var failures:Dictionary={}
var retry_at:Dictionary={}
var cache_prefix:="optional_"
var downloaded_bytes:=0
var cache_hits:=0
func configure(url:String, data:Dictionary)->void:
	base=url.trim_suffix("/")
	for id in IDS:
		var r:Variant=data.get(id)
		if not r is Dictionary:
			continue
		var digest:=str(r.get("sha256",""))
		var rx:=RegEx.new()
		rx.compile("^[0-9a-f]{64}$")
		var bytes:=int(r.get("bytes",0))
		if rx.search(digest)==null or bytes<=0 or bytes>MAX_BYTES or r.get("file")!=id+"-"+digest+".pck":
			continue
		manifest[id]={"file":r.file,"sha256":digest,"bytes":bytes}
func setup_web()->void:
	if not OS.has_feature("web"):
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--optional-packs="):
			var data:Variant=JSON.parse_string(arg.trim_prefix("--optional-packs="))
			if data is Dictionary:
				configure(str(JavaScriptBridge.eval("location.origin"))+"/packs",data)
func state(id:String)->String:
	return str(states.get(id,"idle"))
func request_pack(id:String)->void:
	if not manifest.has(id) or state(id) in ["ready","loading"] or int(failures.get(id,0))>=2 or Time.get_ticks_msec()<int(retry_at.get(id,0)):
		return
	var r:Dictionary=manifest[id]
	var path:String="user://"+cache_prefix+r.file
	states[id]="loading"
	if FileAccess.file_exists(path):
		if _mount(id,path):
			cache_hits+=1
			return
		DirAccess.remove_absolute(path)
	var req:=HTTPRequest.new()
	req.timeout=20.0
	req.body_size_limit=int(r.bytes)
	req.max_redirects=0
	req.accept_gzip=not OS.has_feature("web")  # the browser has already decompressed; doing it twice fails
	add_child(req)
	requests[id]=req
	req.request_completed.connect(_complete.bind(id,path),CONNECT_ONE_SHOT)
	if req.request(base+"/"+str(r.file))!=OK:
		_dispose(id)
		_failed(id)
func _dispose(id:String)->void:
	if requests.has(id):
		requests[id].queue_free()
		requests.erase(id)
func _failed(id:String)->void:
	states[id]="failed"
	failures[id]=int(failures.get(id,0))+1
	retry_at[id]=Time.get_ticks_msec()+RETRY_MS
func _mount(id:String,path:String)->bool:
	var r:Dictionary=manifest[id]
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null:
		return false
	var size:=f.get_length()
	f.close()
	if size!=int(r.bytes) or FileAccess.get_sha256(path)!=r.sha256:
		return false
	if not ProjectSettings.load_resource_pack(ProjectSettings.globalize_path(path),false):
		return false
	for entry in Catalog.files(id):
		if not FileAccess.file_exists(entry.destination):
			return false
	states[id]="ready"
	ready_pack.emit.call_deferred(id)
	return true
func _complete(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray,id:String,path:String)->void:
	_dispose(id)
	var r:Dictionary=manifest[id]
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or body.size()!=int(r.bytes):
		_failed(id)
		return
	var ctx:=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(body)
	if ctx.finish().hex_encode()!=r.sha256:
		_failed(id)
		return
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null:
		_failed(id)
		return
	f.store_buffer(body)
	f.close()
	if not _mount(id,path):
		DirAccess.remove_absolute(path)
		_failed(id)
		return
	downloaded_bytes+=body.size()
