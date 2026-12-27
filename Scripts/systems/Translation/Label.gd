
@tool
extends Label
class_name TransLabel

@export var translate: bool = true

var lasttrans: String = ""
var lastlang: String = ""
var og_text: String = ""
var updating_translation: bool = false
func _ready():
	og_text = text
	lasttrans = text
func _process(_dt):
	if Engine.is_editor_hint() or not translate:
		return
	if not updating_translation and text != lasttrans:
		og_text = text
		lasttrans = text
	if lastlang != Manager.translate.lang or text != lasttrans:
		updating_translation = true
		text = Manager.translate.get_translation(og_text, og_text)
		lasttrans = text
		lastlang = Manager.translate.lang
		updating_translation = false
