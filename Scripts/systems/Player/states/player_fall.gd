class_name PlayerFall
extends State
# i love fact that i sometimes need to prevent stuff like is the player state attached to player state, but trust me it was required
var player: Player:
	get:
		if _player == null:
			_player = this_node as Player
		return _player

var stats: PlayerStats:
	get:
		if _stats == null and player != null:
			_stats = player.stats
		return _stats

var _player: Player
var _stats: PlayerStats

func physics_update(dt: float) -> void:
	if stats == null:
		return
	if player.velocity.y > 0.0:
		player.velocity.y += stats.gravity * 0.5 * dt
		player.velocity.y = minf(player.velocity.y, stats.max_fall_speed)
