
class_name SaveSystem
extends Node

var save_path: String
var cur_slot: int
var temp_data: Dictionary = {}


func _init(slot: int = 0) -> void:
	cur_slot = slot
	save_path = "user://saves/slot_%d.json" % cur_slot

func change_slot(slot: int) -> void:
	cur_slot = slot
	save_path = "user://saves/slot_%d.json" % cur_slot
	load_data()

# write(["player", "inv", "tool_1"], 12)
func write(path: Array, value: Variant) -> void:
	if path.is_empty():
		return

	var current: Dictionary = temp_data

	for i in range(path.size() - 1):
		var key = path[i]

		if not current.has(key) or not current[key] is Dictionary:
			current[key] = {}

		current = current[key]

	current[path[-1]] = value

func read(path: Array, default: Variant = null) -> Variant:
	var current: Variant = temp_data

	for key in path:
		if not current is Dictionary or not current.has(key):
			return default
		current = current[key]
	return current

func write_data() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("user://saves/")
	)

	var file = FileAccess.open(save_path, FileAccess.WRITE)

	if file == null:
		push_error("Could not write save file: " + save_path)
		return

	file.store_string(JSON.stringify(temp_data, "\t"))
	file.close()


func load_data() -> void:
	temp_data.clear()
	if not FileAccess.file_exists(save_path):
		return
	var file = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_error("Could not read save file: " + save_path)
		return
	var json = JSON.new()
	var error = json.parse(file.get_as_text())
	file.close()
	if error != OK:
		push_error("Invalid JSON in save file!")
		return
	if json.data is Dictionary:
		temp_data = json.data
	else:
		push_error("Save file root must be a Dictionary!")
