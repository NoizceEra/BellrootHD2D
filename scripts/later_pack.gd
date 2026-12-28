extends Node
## Mounts the "far lands" pack after the shell checks its exact bytes.
## Native/editor runs already have every resource. A failed mount never
## silently permits Continue, and an explicit retry does not change saves.
signal arrived
signal state_changed(state: String)
const PATH := "/tmp/bellroot-later.pck"
var mounted := true
var bytes := 0
var mount_path := PATH
var state := "mounted"
var _poll_elapsed := 0.0

func setup(args: PackedStringArray) -> void:
	for arg in args:
		if arg.begins_with("--later-pack="):
			bytes = int(arg.trim_prefix("--later-pack="))
	mounted = bytes <= 0
	state = "mounted" if mounted else "idle"
	set_process(not mounted)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	set_process(not mounted)

func _set_state(next: String) -> void:
	if state == next:
		return
	state = next
	state_changed.emit(state)

func request() -> void:
	if mounted:
		return
	_set_state("loading")
	set_process(true)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootRequestLaterPack?.()")

func _process(delta: float) -> void:
	# A native smoke may supply an isolated mount path. Web uses the shell
	# status as a fence: never read a partial file while copy is in flight.
	if OS.has_feature("web"):
		_poll_elapsed += delta
		if _poll_elapsed < 0.2:
			return
		_poll_elapsed = 0.0
		var remote := str(JavaScriptBridge.eval("window.bellrootLaterPackState || 'idle'"))
		if remote == "failed":
			_set_state("failed")
			return
		if remote != "staged":
			_set_state("loading" if remote == "loading" else "idle")
			return
	if not FileAccess.file_exists(mount_path):
		if OS.has_feature("web"):
			_mount_failed()
		return
	var file := FileAccess.open(mount_path, FileAccess.READ)
	var exact := file != null and file.get_length() == bytes
	if file != null:
		file.close()
	if not exact or not ProjectSettings.load_resource_pack(mount_path, false):
		_mount_failed()
		return
	mounted = true
	set_process(false)
	_set_state("mounted")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootAcceptLaterPack?.()")
	print("Later-region pack mounted")
	arrived.emit()

func _mount_failed() -> void:
	# Stop polling this unusable file. A retry starts a new verified copy.
	# No stale file can be mounted while the shell reports loading/failed.
	set_process(false)
	_set_state("failed")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootRejectLaterPack?.()")
	push_warning("The later-region pack could not be mounted; retry is available")
