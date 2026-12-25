@tool
extends Label
class_name TransLabel

var lasttrans = ""
func _process(dt):
	if text != lasttrans:
		lasttrans=text
		text=Manager.translate.get_translation(text,text)
		
