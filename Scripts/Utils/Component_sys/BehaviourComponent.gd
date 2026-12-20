## Template for a component that affects its a target's behavior in some way
@abstract class_name BehaviorComponent
extends Node

## The target node that this component affects.
## If unassigned, it will default to this component's owner
@export var _target_node: Node

func _ready() -> void:
	if not is_instance_valid(_target_node) and is_instance_valid(owner):
		_target_node = owner
