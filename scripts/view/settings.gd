## The parent settings, stored on the device with a version number.
extends RefCounted

const VERSION: int = 1

var stealing_enabled: bool = true

var _path: String


func _init(path: String = "user://settings.cfg") -> void:
	_path = path
	var file: ConfigFile = ConfigFile.new()
	# A missing, damaged or newer file gives the default settings.
	if file.load(_path) != OK or file.get_value("meta", "version", 0) != VERSION:
		return
	var stored: Variant = file.get_value("game", "stealing_enabled", true)
	if stored is bool:
		stealing_enabled = stored


func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value("meta", "version", VERSION)
	file.set_value("game", "stealing_enabled", stealing_enabled)
	var error: Error = file.save(_path)
	if error != OK:
		push_warning("Settings not saved: %s" % error_string(error))
