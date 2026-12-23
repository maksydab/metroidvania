class_name PlatformerState
extends RefCounted

#region Lifecycle
func enter(_player: Player) -> void:
	pass

func exit(_player: Player) -> void:
	pass
#endregion

#region Physics
func physics_update(_player: Player, _delta: float) -> void:
	pass
#endregion

#region Animation
func animation(_player: Player) -> Dictionary:
	return PlayerAnimator.pose()
#endregion
