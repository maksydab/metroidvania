class_name AirborneState
extends PlatformerState

#region Physics
func physics_update(player: Player, delta: float) -> void:
    player.motor.apply_air_movement(delta)
    player.motor.apply_gravity(delta)
    player.sensor.cap_wall_slide()
#endregion
