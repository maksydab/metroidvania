class_name TranslationSystem
extends Node

var lang = "english"
var translations: Dictionary = {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	lang = Manager.settings.get_setting("lang","english")
	load_translations()

func _process(delta: float) -> void:
	pass
func get_translation(key: String, def: String = "Error") -> String:
	var val = translations.get(key, "")
	if val != "":
		return val
	return def
func change_lang(lange:String):
	print("changed lang to ",lange)
	Manager.settings.set_setting("lang",lange)
	lang=lange
	load_translations()
func load_translations():
	var file = FileAccess.open("res://assets/translations/"+lang+"/main.csv", FileAccess.READ)

	if file == null:
		return

	file.get_csv_line()

	while not file.eof_reached():
		var row = file.get_csv_line()

		if row.size() >= 2:
			translations[row[0]] = row[1]

	file.close()
