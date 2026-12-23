extends Node
## Mounts the "far lands" pack. tools/split_web_pack.py moves later-region art
## out of the boot pack; web/playtest.html fetches it after the engine starts and
## copies it to PATH. Native and editor runs have everything already.
signal arrived
const PATH := "/tmp/bellroot-later.pck"
var mounted := true
var bytes := 0

func setup(args: PackedStringArray) -> void:
	for arg in args:
		if arg.begins_with("--later-pack="):
			bytes = int(arg.trim_prefix("--later-pack="))
	mounted = bytes <= 0
	set_process(not mounted)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	set_process(not mounted)

func _process(_delta: float) -> void:
	if not FileAccess.file_exists(PATH):
		return
	set_process(false)
	if ProjectSettings.load_resource_pack(PATH, false):
		mounted = true
		print("Later-region pack mounted")
		arrived.emit()
	else:
		push_error("The later-region pack could not be mounted")
