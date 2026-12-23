
extends Area2D

@export var destruct_particle: Texture2D
@export var ending_sprite: Texture2D;
@export_group("Explosion")
@export var init_vel_max: float = 650.0
@export var init_vel_min: float = 250.0
@export_range(0, 180) var explosion_spread: float = 90.0
@export var explosion_gravity: Vector2 = Vector2(0, 600)
@export var explosion_scale: float = 1.0

@onready var particle: GPUParticles2D = $GPUParticles2D
var destroyed = false;

func _ready() -> void:
	var mat := particle.process_material as ParticleProcessMaterial
	mat.direction = Vector3(0, -1, 0)
	mat.spread = explosion_spread
	mat.initial_velocity_min = init_vel_min
	mat.initial_velocity_max = init_vel_max
	mat.gravity = Vector3(
		explosion_gravity.x,
		explosion_gravity.y,
		0
	)
	mat.scale_min = explosion_scale * 0.7
	mat.scale_max = explosion_scale * 1.3
	particle.texture = destruct_particle
	particle.emitting = false


func detroy(noder: Node2D) -> void:
	if not noder.is_in_group("destructive") or destroyed:
		return
	var dir := (global_position - noder.global_position).normalized()
	var mat := particle.process_material as ParticleProcessMaterial
	mat.direction = Vector3(dir.x, dir.y, 0)
	particle.restart()
	particle.emitting = true
	if ending_sprite:
		$Sprite2D.texture = ending_sprite
		destroyed = true
	else:
		$Sprite2D.queue_free()
		await get_tree().create_timer(1.5).timeout
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	detroy(body)


func _on_area_entered(area: Area2D) -> void:
	detroy(area)
