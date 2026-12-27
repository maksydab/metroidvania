@tool
extends Label
class_name TransLabel
@export var translate: bool = true
var lasttrans: String = ""
var lastlang:String = ""
var og_text:String
func _ready():
	og_text = text;
func _process(_dt):
	if not translate:
		return
	if Engine.is_editor_hint():
		return
	if text != lasttrans or lastlang != Manager.translate.lang:
		lasttrans = og_text
		await get_tree().process_frame
		text = Manager.translate.get_translation(lasttrans, lasttrans)
		lastlang = Manager.translate.lang
