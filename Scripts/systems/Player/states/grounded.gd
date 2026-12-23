class_name GroundedState
extends PlatformerState

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.motor.apply_ground_movement(delta)
#endregion
