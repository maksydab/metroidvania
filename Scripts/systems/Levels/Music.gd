
extends Node

@onready var player1: AudioStreamPlayer = $Player1
@onready var player2: AudioStreamPlayer = $Player2
var active_player: AudioStreamPlayer
var fading_player: AudioStreamPlayer
var current_track_path := ""
var fade_duration := 2.0
var current_tween: Tween
const base_vol = -15.0
func _ready():
	active_player = player1
	fading_player = player2
	active_player.volume_db = 0.0
	fading_player.volume_db = -80.0
	change_track("res://assets/music/environmental/jade_veil_A-bubblepixel.wav")


func change_track(path: String):
	if path == "" or path == current_track_path:
		return

	var stream = load(path) as AudioStream

	if stream == null:
		push_error("culd not load: " + path)
		return

	current_track_path = path

	if stream is AudioStreamWAV:
		if stream.loop_end <= 0:
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamMP3:
		stream.loop = true

	if current_tween and current_tween.is_running():
		current_tween.kill()

	fading_player.stop()
	fading_player.stream = stream
	fading_player.volume_db = -80.0
	fading_player.play()
	current_tween = create_tween().set_parallel(true)
	current_tween.tween_property(active_player, "volume_db", -80.0, fade_duration)
	current_tween.tween_property(fading_player, "volume_db", base_vol, fade_duration)
	current_tween.chain().tween_callback(finish_transition)

func finish_transition():
	active_player.stop()
	var temp = active_player
	active_player = fading_player
	fading_player = temp



func _process(_delta):
	for x in get_tree().get_nodes_in_group("Music"):
		if x.music_path != current_track_path:
			change_track(x.music_path)
