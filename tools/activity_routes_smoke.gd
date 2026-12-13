extends SceneTree
const A=preload("res://scripts/settlement_activity_data.gd")
func _initialize()->void:
	var n:=0
	var failures:=0
	for id in A.ROUTES:
		var path:String="res://content/regions/lebellia.json" if id=="lebellia" else "res://content/regions/willowmere_reedgate.json"
		var layout:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		for row in A.records(id,false):
			if not A.clear(id,row,layout):
				push_error("unsafe "+id+" "+str(row));failures+=1
			n+=1
		print(id," standard=",A.records(id,false).size()," lite=",A.records(id,true).size())
	print("ACTIVITY_ROUTES ",n-failures,"/",n," safe")
	quit(0 if failures==0 else 1)
