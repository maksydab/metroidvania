class_name PlayerSensor
extends RefCounted

## Environment queries (walls, ledges) for the player.

#region State
var p: Player
var sensors: PlayerSensors
#endregion

#region Setup
func setup(player: Player, player_sensors: PlayerSensors = null) -> void:
	p = player
	sensors = player_sensors
#endregion

#region Wall Queries
func wall_normal_x() -> float:
	if sensors != null:
		var n := sensors.wall_normal_x()
		if n != 0.0:
			return n
	return p.get_wall_normal().x

func is_wall_beam_reflect() -> bool:
	return sensors != null and sensors.is_wall_beam_reflect()

func is_holding_wall() -> bool:
	if p.is_on_floor():
		return false
	var wall_detected := sensors.is_wall_detected() if sensors != null else p.is_on_wall()
	if not wall_detected:
		return false
	if is_wall_beam_reflect():
		return false
	return _is_pressing_into_wall(wall_normal_x())

func cap_wall_slide() -> void:
	if not is_holding_wall():
		return
	if p.velocity.y > p.config.wall_slide_speed:
		p.velocity.y = p.config.wall_slide_speed
#endregion

#region Ledge Queries
func can_grab_ledge() -> bool:
	if p.is_on_floor() or p.ledge.cooldown > 0.0 or p.wall.jump_timer > 0.0:
		return false
	if p.sm.current_name == &"ledge_grab" or p.sm.current_name == &"ledge_jump" or p.sm.current_name == &"ledge_getup":
		return false
	if p.velocity.y < -20.0:
		return false
	if not _is_pushing_dir(p.facing):
		return false
	if sensors == null:
		return false
	if is_wall_beam_reflect():
		return false

	var hit := sensors.get_ledge_hit()
	if hit.is_empty():
		return false

	var dir: int = int(hit.get("dir", p.facing))
	var floor_point: Vector2 = hit["floor_point"]
	p.ledge.snap_position = Vector2(floor_point.x - float(dir) * 13.0, floor_point.y + 13.0)
	p.ledge.wall_dir = dir
	return true
#endregion

#region Wall Kick Queries
func should_wall_kick() -> bool:
	if not p.config.wall_kick_enabled:
		return false
	if not p.dash.run_active or p.is_on_floor() or p.wall.kick_used or p.wall.kick_cooldown > 0.0:
		return false
	var wall_detected := sensors.is_wall_detected() if sensors != null else p.is_on_wall()
	if not wall_detected:
		return false
	if is_wall_beam_reflect():
		return false
	var n: float = wall_normal_x()
	if n == 0.0:
		return false
	if p.sm.current_name == &"wall_slide" or p.sm.current_name == &"wall_jump" or p.sm.current_name == &"wall_kick":
		return false
	if p.sm.current_name == &"ledge_grab" or p.sm.current_name == &"ledge_getup" or p.sm.current_name == &"ledge_jump":
		return false
	return _is_pressing_into_wall(n)
#endregion

#region Helpers
func _is_pressing_into_wall(normal_x: float) -> bool:
	return (normal_x < 0.0 and p.input.axis > 0.1) or (normal_x > 0.0 and p.input.axis < -0.1)

func _is_pushing_dir(dir: int) -> bool:
	return (dir > 0 and p.input.axis > 0.1) or (dir < 0 and p.input.axis < -0.1)
#endregion
