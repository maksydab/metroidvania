class_name PlayerWalk
extends PlayerState

const WALK_ANIM := "walk"

func on_enter() -> void:
	force_anim(WALK_ANIM)

func physics_update(_dt: float) -> void:
	ensure_anim(WALK_ANIM)
