extends SceneTree
## Run against the exported boot PCK with this external script. No editor source
## path fallback and no far-lands pack; mount only the optional storybook.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(2)
		return
	var checks := 0
	var failures := 0
	var assets: Array[String] = []
	for i in range(1, 7):
		assets.append("res://art/prologue/page_%d.jpg" % i)
		assets.append("res://art/prologue/sheet_%d.jpg" % i)
		assets.append("res://art/narration/p%d.ogg" % i)
	for path in assets:
		checks += 1
		if ResourceLoader.exists(path): failures += 1; push_error("Prologue leaked into core: " + path)
	checks += 1
	if not ProjectSettings.load_resource_pack(args[0], false): failures += 1; push_error("Unable to mount prologue")
	for path in assets:
		checks += 1
		var resource: Resource = ResourceLoader.load(path)
		if resource == null: failures += 1; push_error("Missing mounted media: " + path)
	print("PROLOGUE_MOUNT ", checks, " checks; ", failures, " failures")
	quit(1 if failures else 0)
