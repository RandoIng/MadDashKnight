extends Node

@export var menu_music: AudioStream
@export var game_music: AudioStream
@export var fade_duration: float = 0.4
var music: AudioStreamPlayer
var fade: Tween
var requested_track: AudioStream


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = AudioStreamPlayer.new()
	music.name = "MusicPlayer"
	music.bus = &"Music"
	add_child(music)
	music.finished.connect(_on_music_finished)
	GameManager.volumes_changed.connect(_apply_volumes)
	_apply_volumes(GameManager.music_volume, GameManager.sfx_volume)


func _apply_volumes(music_value: float, sfx_value: float) -> void:
	_set_bus(&"Music", music_value)
	_set_bus(&"SFX", sfx_value)


func _set_bus(bus_name: StringName, value: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1:
		push_warning("Falta crear el bus de audio: " + String(bus_name))
		return
	AudioServer.set_bus_mute(index, value <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.001)))


func play_menu() -> void:
	_switch_track(menu_music)


func play_game() -> void:
	_switch_track(game_music)


func _switch_track(track: AudioStream) -> void:
	if track == null:
		push_warning("AudioManager: falta asignar la pista de música.")
		return
	if requested_track == track and (music.playing or (fade != null and fade.is_running())):
		return
	requested_track = track
	if fade != null and fade.is_valid():
		fade.kill()
	fade = create_tween()
	if music.playing:
		fade.tween_property(music, "volume_db", -40.0, fade_duration)
	fade.tween_callback(_start_track.bind(track))
	fade.tween_property(music, "volume_db", 0.0, fade_duration)


func _start_track(track: AudioStream) -> void:
	music.stop()
	music.stream = track
	music.volume_db = -40.0
	music.play()


func _on_music_finished() -> void:
	# Respaldo si la pista no tiene loop habilitado en la importación.
	if music.stream != null and music.stream == requested_track:
		music.play()
