class_name PlayerSensors
extends Node2D

## Aggregates player sensor nodes and exposes gameplay-facing queries.

#region Nodes
@onready var wall_ray: RaySensor2D = $WallRay
@onready var ledge_hand_ray: RaySensor2D = $LedgeHandRay
@onready var ledge_head_ray: RaySensor2D = $LedgeHeadRay
@onready var ledge_floor_ray: RaySensor2D = $LedgeFloorRay
@onready var ceiling_ray: RaySensor2D = $CeilingRay
@onready var beam_predict_ray: RaySensor2D = $BeamPredictRay
#endregion

#region Setup
func configure(config: PlayerConfig, body: CollisionObject2D = null) -> void:
	wall_ray.configure(Vector2(0.0, 0.0), Vector2(18.0, 0.0), body)
	ledge_hand_ray.configure(Vector2(0.0, config.ledge_hand_y), Vector2(config.ledge_forward, 0.0), body)
	ledge_head_ray.configure(Vector2(0.0, config.ledge_head_y), Vector2(config.ledge_forward, 0.0), body)
	ledge_floor_ray.configure(Vector2(0.0, config.ledge_head_y - 2.0), Vector2(0.0, 30.0), body)
	ceiling_ray.configure(Vector2(0.0, -14.0), Vector2(0.0, -64.0), body)
	beam_predict_ray.configure(Vector2(0.0, 0.0), Vector2(0.0, 0.0), body)
	beam_predict_ray.enabled = false
#endregion

#region Facing
func set_facing(facing: int) -> void:
	scale.x = -1.0 if facing < 0 else 1.0

func facing_dir() -> int:
	return -1 if scale.x < 0.0 else 1
#endregion

#region Wall
func is_wall_detected() -> bool:
	return wall_ray.is_hit()

func wall_normal_x() -> float:
	if not wall_ray.is_hit():
		return 0.0
	return wall_ray.hit_normal().x

func is_wall_beam_reflect() -> bool:
	if not wall_ray.is_hit():
		return false
	var collider := wall_ray.get_collider()
	if collider is Node and (collider as Node).has_meta("block_type"):
		return StringName(str((collider as Node).get_meta("block_type"))) == &"beam_reflect"
	return false
#endregion

#region Ledge
func get_ledge_hit() -> Dictionary:
	if not ledge_hand_ray.is_hit():
		return {}
	if ledge_head_ray.is_hit():
		return {}

	var hand_point: Vector2 = ledge_hand_ray.hit_point()
	var dir: float = float(facing_dir())
	var top_origin_global := Vector2(hand_point.x + dir * 2.0, global_position.y + ledge_head_ray.position.y - 2.0)
	ledge_floor_ray.global_position = top_origin_global
	ledge_floor_ray.target_position = Vector2(0.0, 30.0)
	ledge_floor_ray.force_raycast_update()
	if not ledge_floor_ray.is_colliding():
		return {}

	var normal := ledge_floor_ray.get_collision_normal()
	if normal.y > -0.7:
		return {}
	var collider := ledge_floor_ray.get_collider()
	if collider is Node and (collider as Node).has_meta("block_type"):
		if StringName(str((collider as Node).get_meta("block_type"))) == &"disappearing":
			return {}
	return {
		"floor_point": ledge_floor_ray.get_collision_point(),
		"dir": facing_dir(),
	}
#endregion

#region Ceiling
func get_ceiling_distance() -> float:
	ceiling_ray.force_raycast_update()
	if not ceiling_ray.is_colliding():
		return INF
	return ceiling_ray.global_position.distance_to(ceiling_ray.get_collision_point())
#endregion

#region Beam prediction
func predict_beam_hits_vertical_wall(origin: Vector2, direction: Vector2, distance: float) -> bool:
	if beam_predict_ray == null or distance <= 0.0 or direction.length_squared() <= 0.000001:
		return false
	beam_predict_ray.global_position = origin
	var world_target := origin + direction.normalized() * distance
	beam_predict_ray.target_position = beam_predict_ray.to_local(world_target)
	beam_predict_ray.force_raycast_update()
	if not beam_predict_ray.is_colliding():
		return false
	# Only beam-reflect blocks bounce the beam (any surface orientation).
	var collider := beam_predict_ray.get_collider()
	if collider is Node and (collider as Node).has_meta("block_type"):
		var t := StringName(str((collider as Node).get_meta("block_type")))
		return t == &"beam_reflect"
	return false
#endregion
