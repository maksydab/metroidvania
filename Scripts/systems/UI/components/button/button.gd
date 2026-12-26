@tool
extends TransLabel

var is_selected = false;
signal pressed;
func special():
	pressed.emit()
func select():
	is_selected=true
func deselect():
	is_selected=false
func _process(_delta: float) -> void:
	super._process(_delta)
	if is_selected and Input.is_action_just_pressed("abs_confirm") and is_visible_in_tree():
		await get_tree().process_frame
		special()
