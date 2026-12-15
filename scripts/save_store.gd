extends RefCounted
const RPG = preload("res://scripts/rpg.gd")
const PATH = "user://save-v1.json"


static func read_one(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 262144:
		return {}
	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return data if RPG.valid(data) else {}


static func load_state(path: String = PATH) -> Dictionary:
	var data: Dictionary = read_one(path)
	if data.is_empty():
		data = read_one(path + ".bak")
	return data


static func write_state(s: Dictionary, path: String = PATH) -> bool:
	if not RPG.valid(s):
		return false
	var tmp: String = path + ".tmp"
	var file = FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(s))
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK or read_one(tmp).is_empty():
		return false
	var abs_path: String = ProjectSettings.globalize_path(path)
	var abs_tmp: String = ProjectSettings.globalize_path(tmp)
	var abs_backup: String = abs_path + ".bak"
	# Keep the last valid snapshot. A failed final rename still leaves a readable backup.
	if not read_one(path).is_empty():
		if DirAccess.copy_absolute(abs_path, abs_backup + ".tmp") != OK:
			return false
		if DirAccess.rename_absolute(abs_backup + ".tmp", abs_backup) != OK:
			return false
	return DirAccess.rename_absolute(abs_tmp, abs_path) == OK
