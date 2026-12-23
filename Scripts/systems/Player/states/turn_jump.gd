class_name TurnJumpState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
    if player.is_on_wall() and not player.is_on_floor():
        player.wall.jump_count += 1
    var dir: int = player.jump.high_dir
    if dir == 0:
        dir = player.facing
    # Mid-air promotion: keep current velocity/elapsed and blend smoothly.
    if player.jump.promote_active:
        player.jump.high = true
        player.jump.high_dir = dir
        player.jump.turn_jump_timer = player.config.turn_jump_seconds
        player.fx.set_wall_slide(false)
        player.fx.set_dash(false)
        return
    player.motor.start_jump(true, dir)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
    if player.motor.apply_promote_blend(delta):
        player.sensor.cap_wall_slide()
        return
    player.motor.apply_jump_air_movement(delta)
    player.motor.apply_jump_gravity(delta)
    player.sensor.cap_wall_slide()
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
    return player.motor.jump_animation()
#endregion
