class_name AirborneState
extends PlatformerState

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.motor.apply_air_movement(delta)
	player.motor.apply_gravity(delta)
	player.velocity.x*=player.config.air_drag
	player.sensor.cap_wall_slide()
#endregion
