extends Node

var lang = "eng"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	pass
func get_translation(key:String,def:String="Error"):
	pass
func change_lang(lange:String):
	Manager.settings.set_setting("lang",lange)
	lang=lange
