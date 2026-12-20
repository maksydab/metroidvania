## Make the owner this node is attached to have immediately editable children when instantiated
@tool
class_name SetEditableOnReady
extends BehaviorComponent

func _ready() -> void:
	super._ready()
	var target_parent: Node = _target_node.get_parent()
	if is_instance_valid(target_parent):
		target_parent.set_editable_instance(_target_node, true)
		if get_tree().edited_scene_root != get_parent():
			queue_free()
