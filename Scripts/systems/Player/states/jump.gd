class_name JumpState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
    player.motor.start_jump(false, player.facing)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
    player.motor.apply_jump_air_movement(delta)
    player.motor.apply_jump_gravity(delta)
    player.sensor.cap_wall_slide()
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
    return player.motor.jump_animation()
#endregion
