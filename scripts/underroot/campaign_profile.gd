extends RefCounted
## Native playtest profile only. Public clients and normal saves remain unchanged.
const FLAG:="--qa-world-tree-saga"
const REQUIRED:=["--qa-underroot-charter","--qa-underroot-routes","--qa-underroot-deep-combat","--qa-underroot-persistence","--qa-great-plains"]
const OPTIONAL:=["--lite","--low-spec","--regional-exclusive-preview"]
const FILE:="underroot-wave03.json"
static func requested(args:Array)->bool:return FLAG in args
static func resolve(args:Array,engine_args:Array,folder:String,world_url:String,is_web:bool)->String:
	if not requested(args) or is_web or not world_url.is_empty() or folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder):return ""
	if not REQUIRED.all(func(v):return v in args):return ""
	for arg in args:
		if arg!=FLAG and arg not in REQUIRED and arg not in OPTIONAL:return ""
	for arg in engine_args:
		if str(arg).begins_with("--world-url="):return ""
	return folder.path_join(FILE).simplify_path()
