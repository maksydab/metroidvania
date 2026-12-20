extends Control

var is_selected = false;
signal pressed;
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
func special():
	pressed.emit()
func select():
	is_selected=true
func deselect():
	is_selected=false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_selected and Input.is_action_just_pressed("abs_confirm") and is_visible_in_tree():
		await get_tree().process_frame
		special()
