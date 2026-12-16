extends Node

signal score_changed(value: int)
signal high_score_changed(value: int)
signal game_finished(victory: bool)
signal volumes_changed(music: float, sfx: float)

const SAVE_PATH = "user://settings.cfg"
const MENU_PATH = "res://UI/MainMenu.tscn"
const MAP_PATH = "res://Scenes/Map.tscn"
const RESULT_PATH = "res://UI/Result.tscn"
var score: int = 0
var high_score: int = 0
var music_volume: float = 0.75
var sfx_volume: float = 0.90
var run_active: bool = false
var won: bool = false
var result_reason: String = ""
var completed_waves: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()


func start_run() -> void:
	score = 0
	completed_waves = 0
	won = false
	result_reason = ""
	run_active = true
	score_changed.emit(score)
	high_score_changed.emit(high_score)


func add_score(amount: int) -> void:
	if not run_active or amount <= 0:
		return
	score += amount
	score_changed.emit(score)
	if score > high_score:
		high_score = score
		high_score_changed.emit(high_score)
		save_settings()


func end_run(victory: bool, reason: String) -> void:
	if not run_active:
		return
	run_active = false
	won = victory
	result_reason = reason
	save_settings()
	game_finished.emit(victory)


func open_map() -> void:
	_change_scene(MAP_PATH)


func open_menu() -> void:
	run_active = false
	_change_scene(MENU_PATH)


func open_result() -> void:
	_change_scene(RESULT_PATH)


func _change_scene(path: String) -> void:
	get_tree().paused = false
	var result: Error = get_tree().change_scene_to_file(path)
	if result != OK:
		push_error("No se pudo cargar la escena: " + path)


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	volumes_changed.emit(music_volume, sfx_volume)
	save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	volumes_changed.emit(music_volume, sfx_volume)
	save_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	high_score = maxi(0, int(config.get_value("game", "high_score", 0)))
	music_volume = clampf(float(config.get_value("audio", "music_volume", 0.75)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx_volume", 0.90)), 0.0, 1.0)


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "high_score", high_score)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	if config.save(SAVE_PATH) != OK:
		push_warning("No se pudo guardar settings.cfg")
