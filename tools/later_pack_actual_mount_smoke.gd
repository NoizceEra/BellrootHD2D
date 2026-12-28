extends SceneTree
## Exercise actual exported boot PCK in an empty working directory with the
## exact real far-lands pack. Isolated scratch only; never load stored hero.
var checks := 0
var fails := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("LATER_ACTUAL_MOUNT_FAIL " + label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if args.size() != 1 or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var path := scratch.path_join("actual-later-pack-attempt.pck")
	if FileAccess.file_exists(path):
		quit(2)
		return
	var original := FileAccess.open(args[0], FileAccess.READ)
	if original == null:
		quit(2)
		return
	var expected := original.get_length()
	original.close()
	var assets := ["res://art/arrivals/lebellia_arrival.ogv", "res://art/arrivals/cloudgrove_painted.png", "res://art/ambience/cloudgrove_skyline.ogg", "res://art/ambience/willowmere_restscape.ogg"]
	for asset in assets:
		check(not ResourceLoader.exists(asset), "old far asset absent in boot " + asset)
	var pack: Node = load("res://scripts/later_pack.gd").new()
	root.add_child(pack)
	pack.mount_path = path
	pack.setup(PackedStringArray(["--later-pack=%d" % expected]))
	var bad := FileAccess.open(path, FileAccess.WRITE)
	bad.store_string("short download")
	bad.close()
	pack._process(0.2)
	check(not pack.mounted and pack.state == "failed" and not pack.is_processing(), "short actual pack path rejects")
	check(DirAccess.copy_absolute(args[0], path) == OK, "exact original far-land bytes copied")
	check(FileAccess.get_sha256(path) == FileAccess.get_sha256(args[0]), "copied original SHA")
	var mounted_events: Array = []
	pack.arrived.connect(func(): mounted_events.append(1))
	pack.request()
	pack._process(0.2)
	check(pack.mounted and pack.state == "mounted" and mounted_events == [1], "actual far-lands PCK mounts once after retry")
	for asset in assets:
		check(ResourceLoader.load(asset) != null, "original actual asset readable " + asset)
	pack.request()
	check(not pack.is_processing() and mounted_events.size() == 1, "ready request inert")
	pack.queue_free()
	await process_frame
	print("LATER_ACTUAL_MOUNT ", checks, " checks; ", fails, " failures")
	quit(0 if fails == 0 else 1)
