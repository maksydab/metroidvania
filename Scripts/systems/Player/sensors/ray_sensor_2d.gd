class_name RaySensor2D
extends RayCast2D

## Reusable 2D ray sensor node. Query it directly from the sensors aggregator.

#region Setup
func configure(local_pos: Vector2, local_target: Vector2, excluded: Object = null) -> void:
	position = local_pos
	target_position = local_target
	enabled = true
	exclude_parent = true
	collide_with_areas = false
	collide_with_bodies = true
	if excluded != null:
		add_exception(excluded)
#endregion

#region Queries
func is_hit() -> bool:
	force_raycast_update()
	return is_colliding()

func hit_point() -> Vector2:
	return get_collision_point()

func hit_normal() -> Vector2:
	return get_collision_normal()
#endregion
