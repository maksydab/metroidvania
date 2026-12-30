class_name PlayerFX
extends RefCounted

## Particle/feedback effects for the player.

#region State
var _dust_burst: CPUParticles2D
var _dash_trail: CPUParticles2D
var _run_trail: CPUParticles2D
var _wall_slide_dust: CPUParticles2D
var _hallowing_dust: CPUParticles2D
var _facing_provider: Callable
var _beam_burst:GPUParticles2D
var _jump_sfx: AudioStreamPlayer
var _land_sfx: AudioStreamPlayer
var _dash_sfx: AudioStreamPlayer
var _walk_sfx: AudioStreamPlayer
var _hallow_sfx: AudioStreamPlayer
#endregion

const height_p=48
const width_p = -32;

#region Setup

func setup(dust_burst: CPUParticles2D, dash_trail: CPUParticles2D, run_trail: CPUParticles2D, wall_slide_dust: CPUParticles2D, hallowing_dust: CPUParticles2D, beamBurst:GPUParticles2D, facing_provider: Callable) -> void:
	_dust_burst = dust_burst
	_dash_trail = dash_trail
	_run_trail = run_trail
	_wall_slide_dust = wall_slide_dust
	_hallowing_dust = hallowing_dust
	_facing_provider = facing_provider
	_beam_burst = beamBurst
	_setup_sfx()

#endregion

#region Helpers
func _facing() -> int:
	if _facing_provider.is_valid():
		return int(_facing_provider.call())
	return 1

#endregion

func _setup_sfx() -> void:
	var host := _dust_burst.get_parent() if _dust_burst != null else null
	if host == null:
		return
	_jump_sfx = _make_player(host, "JumpSfx", "res://Scripts/systems/Player/sfx/jump.ogg", -14.0)
	_land_sfx = _make_player(host, "LandSfx", "res://Scripts/systems/Player/sfx/land.ogg", -7.0)
	_dash_sfx = _make_player(host, "DashSfx", "res://Scripts/systems/Player/sfx/dash.ogg", -8.0)
	_walk_sfx = _make_player(host, "WalkSfx", "res://Scripts/systems/Player/sfx/walk.ogg", -10.0)
	if _walk_sfx != null and _walk_sfx.stream != null and _walk_sfx.stream.has_method("set_loop"):
		_walk_sfx.stream.set_loop(true)
	elif _walk_sfx != null and _walk_sfx.stream is AudioStreamOggVorbis:
		(_walk_sfx.stream as AudioStreamOggVorbis).loop = true
	_hallow_sfx = _make_player(host, "HallowSfx", "res://platformer/sfx/walk.ogg", -11.0)
	if _hallow_sfx != null and _hallow_sfx.stream is AudioStreamOggVorbis:
		_hallow_sfx.stream = (_hallow_sfx.stream as AudioStreamOggVorbis).duplicate()
		(_hallow_sfx.stream as AudioStreamOggVorbis).loop = true

func _make_player(host: Node, node_name: String, path: String, volume_db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	p.stream = load(path)
	p.volume_db = volume_db
	host.add_child(p)
	return p

func play_jump() -> void:
	if _jump_sfx != null:
		_jump_sfx.play()

func play_land() -> void:
	if _land_sfx != null:
		_land_sfx.play()

func play_dash() -> void:
	if _dash_sfx != null:
		_dash_sfx.pitch_scale = 1.0
		_dash_sfx.play()

func set_walk(active: bool, fast: bool = false) -> void:
	if _walk_sfx == null:
		return
	_walk_sfx.pitch_scale = 1.25 if fast else 1.0
	if active:
		if not _walk_sfx.playing:
			_walk_sfx.play()
	else:
		if _walk_sfx.playing:
			_walk_sfx.stop()

func set_hallowing(active: bool) -> void:
	if _hallowing_dust != null:
		_hallowing_dust.emitting = active
	if _hallow_sfx == null:
		return
	_hallow_sfx.pitch_scale = 1.8
	if active:
		if not _hallow_sfx.playing:
			_hallow_sfx.play()
	else:
		if _hallow_sfx.playing:
			_hallow_sfx.stop()

#region Effects
func spawn_dust(strength: float = 1.0) -> void:
	if _dust_burst == null:
		return
	_dust_burst.position = _dust_burst.get_parent().global_position + Vector2(0.0, height_p)
	_dust_burst.amount = maxi(6, int(roundf(10.0 * strength)))
	_dust_burst.initial_velocity_min = 35.0 * strength
	_dust_burst.initial_velocity_max = 90.0 * strength
	_dust_burst.restart()
	_dust_burst.emitting = true

func set_dash(active: bool) -> void:
	if _dash_trail == null:
		return
	var facing := _facing()
	_dash_trail.direction = Vector2(-float(facing), 0.0)
	_dash_trail.position = Vector2(-10.0 * float(facing), 2.0)
	_dash_trail.emitting = active

func set_run(active: bool) -> void:
	if _run_trail == null:
		return
	var facing := _facing()
	_run_trail.direction = Vector2(-float(facing), 0.2)
	_run_trail.position = Vector2(width_p * float(facing), height_p)
	_run_trail.emitting = active

func set_wall_slide(active: bool, wall_normal_x: float = 0.0) -> void:
	if _wall_slide_dust == null:
		return
	if not active:
		_wall_slide_dust.emitting = false
		return
	var facing := _facing()
	var n: float = wall_normal_x
	if n == 0.0:
		n = -float(facing)
	_wall_slide_dust.position = Vector2(-n * width_p, 0.0)
	_wall_slide_dust.direction = Vector2(n * 0.3, 1.0).normalized()
	_wall_slide_dust.emitting = true

func update_positions(facing: int, wall_normal_x: float = 0.0) -> void:
	if _dash_trail != null and _dash_trail.emitting:
		_dash_trail.direction = Vector2(-float(facing), 0.0)
		_dash_trail.position = Vector2(width_p * float(facing), 2.0)
	if _run_trail != null and _run_trail.emitting:
		_run_trail.direction = Vector2(-float(facing), 0.2)
		_run_trail.position = Vector2((width_p-4.0)* float(facing), height_p)
	if _wall_slide_dust != null and _wall_slide_dust.emitting:
		var n := wall_normal_x
		if n == 0.0:
			n = -float(facing)
		_wall_slide_dust.position = Vector2(-n * width_p, 0.0)
	if _hallowing_dust != null and _hallowing_dust.emitting:
		_hallowing_dust.position = Vector2(0.0, height_p)
		_hallowing_dust.direction = Vector2(0.0, -1.0)
	if _beam_burst != null:
		_beam_burst.position.x = width_p * float(facing) 
		_beam_burst.rotation = 45*float(facing) 
func beam_burst():
	_beam_burst.emitting=true
	
	
#endregion
