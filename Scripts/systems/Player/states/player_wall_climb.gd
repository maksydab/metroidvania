class_name PlayerWallClimb
extends PlayerState

func on_enter() -> void:
	force_anim("wall_climb")
	player.velocity.y = stats.wall_climb_velocity
	player.saved_position = player.position

func physics_update(_delta: float) -> void:
	var distance := absf(player.position.y - player.saved_position.y)
	if distance >= stats.wall_climb_length or player.is_on_ceiling():
		player.velocity.y = 0.0
		switch_state("WallSlide")
	elif player.is_ledge() and stats.can_ledge_climb:
		switch_state("LedgeJump")
