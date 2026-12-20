class_name PlayerIdle
extends PlayerState

const IDLE_ANIM := "idle"

func on_enter() -> void:
	force_anim(IDLE_ANIM)

func physics_update(_dt: float) -> void:
	ensure_anim(IDLE_ANIM)
