extends RefCounted
## Sound preferences, kept apart from the journey save so they survive a new game,
## a quit without saving and loading an older checkpoint. On web, user:// is IndexedDB.

const KEYS := ["volume", "music", "ui_sounds", "music_volume", "ambience_volume", "sfx_volume"]

static func path() -> String:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	return qa.path_join("audio_settings.cfg") if not qa.is_empty() else "user://audio_settings.cfg"

static func write(options: Dictionary, file := "") -> bool:
	var config := ConfigFile.new()
	for key in KEYS:
		if options.has(key):
			config.set_value("audio", key, options[key])
	return config.save(path() if file.is_empty() else file) == OK

## Overlays stored preferences on options; missing or malformed values are left alone.
static func read_into(options: Dictionary, file := "") -> void:
	var config := ConfigFile.new()
	if config.load(path() if file.is_empty() else file) != OK:
		return
	for key in KEYS:
		var value: Variant = config.get_value("audio", key, null)
		if key in ["music", "ui_sounds"]:
			if value is bool:
				options[key] = value
		elif (value is float or value is int) and is_finite(float(value)):
			options[key] = clampf(float(value), 0.0, 1.0)
