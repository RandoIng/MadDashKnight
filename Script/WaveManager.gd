extends Node

signal wave_changed(current_wave: int)
signal time_changed(time_left: int)
signal enemies_changed(remaining: int, total: int)
signal coins_changed(collected: int, total: int)
signal wave_message(message: String)
signal wave_completed(current_wave: int)

enum Phase { IDLE, PLAYING, BETWEEN, FINISHED }
const WAVE_TIMES = [30, 25, 20]
const GREEN_COUNTS = [2, 2, 2]
const PINK_COUNTS = [0, 2, 2]
const BEE_COUNTS = [0, 0, 2]
const COIN_COUNTS = [4, 6, 8]

@export var player: CharacterBody2D
@export var green_slime_scene: PackedScene
@export var pink_slime_scene: PackedScene
@export var bee_scene: PackedScene
@export var coin_scene: PackedScene
@export var heart_scene: PackedScene
@export var ground_spawn_points: Node2D
@export var air_spawn_points: Node2D
@export var coin_spawn_points: Node2D
@export var heart_spawn: Marker2D
@export var active_enemies: Node2D
@export var active_items: Node2D
@export var transition_duration: float = 2.0
@export var result_delay: float = 1.5

var phase: Phase = Phase.IDLE
var wave: int = 0
var time_left: int = 0
var enemies_remaining: int = 0
var enemies_total: int = 0
var coins_collected: int = 0
var coins_total: int = 0
var timer: Timer


func _ready() -> void:
	timer = Timer.new()
	timer.name = "WaveTimer"
	timer.wait_time = 1.0
	timer.one_shot = false
	add_child(timer)
	timer.timeout.connect(_on_timer_timeout)
	call_deferred("_start_game")


func _start_game() -> void:
	if not _validate_setup():
		wave_message.emit("Faltan referencias en WaveManager. Revisa la consola.")
		return
	player.connect("player_died", _on_player_died)
	GameManager.start_run()
	AudioManager.play_game()
	_start_wave(1)


func _validate_setup() -> bool:
	if player == null or not player.has_method("set_gameplay_enabled") or not player.has_signal("player_died") or not player.has_signal("health_changed"):
		push_error("WaveManager: asigna el jugador con PlayerMov.gd.")
		return false
	if green_slime_scene == null or pink_slime_scene == null or bee_scene == null or coin_scene == null:
		push_error("WaveManager: faltan escenas de enemigos o monedas.")
		return false
	if ground_spawn_points == null or air_spawn_points == null or coin_spawn_points == null or active_enemies == null or active_items == null:
		push_error("WaveManager: faltan contenedores o puntos de aparición.")
		return false
	var ground_needed: int = 0
	var air_needed: int = 0
	var coin_needed: int = 0
	for i in range(WAVE_TIMES.size()):
		ground_needed = maxi(ground_needed, GREEN_COUNTS[i] + PINK_COUNTS[i])
		air_needed = maxi(air_needed, BEE_COUNTS[i])
		coin_needed = maxi(coin_needed, COIN_COUNTS[i])
	if _markers(ground_spawn_points).size() < ground_needed or _markers(air_spawn_points).size() < air_needed or _markers(coin_spawn_points).size() < coin_needed:
		push_error("WaveManager: faltan Marker2D. Mínimo: %d terrestres, %d aéreos y %d monedas." % [ground_needed, air_needed, coin_needed])
		return false
	for scene in [green_slime_scene, pink_slime_scene, bee_scene]:
		if not _scene_has_signal(scene, &"enemy_defeated"):
			push_error("WaveManager: un enemigo no tiene la señal enemy_defeated(points).")
			return false
	if not _scene_has_signal(coin_scene, &"coin_collected"):
		push_error("WaveManager: Coin.tscn necesita coin_collected(points). Usa el adaptador Coin.gd.")
		return false
	if heart_scene != null and heart_spawn == null:
		push_warning("WaveManager: asigna Heart Spawn para activar la curación.")
	return true


func _scene_has_signal(scene: PackedScene, signal_name: StringName) -> bool:
	# Comprobar el contrato sin añadir una instancia de prueba al mapa.
	var instance: Node = scene.instantiate()
	if instance == null:
		return false
	var valid: bool = instance is Node2D and instance.has_signal(signal_name)
	instance.free()
	return valid


func _markers(container: Node2D) -> Array[Marker2D]:
	var result: Array[Marker2D] = []
	for child in container.get_children():
		if child is Marker2D:
			result.append(child)
	return result


func _start_wave(number: int) -> void:
	wave = number
	var index: int = wave - 1
	time_left = WAVE_TIMES[index]
	enemies_total = GREEN_COUNTS[index] + PINK_COUNTS[index] + BEE_COUNTS[index]
	enemies_remaining = enemies_total
	coins_total = COIN_COUNTS[index]
	coins_collected = 0
	phase = Phase.PLAYING
	var ground: Array[Marker2D] = _markers(ground_spawn_points)
	var air: Array[Marker2D] = _markers(air_spawn_points)
	var coin_markers: Array[Marker2D] = _markers(coin_spawn_points)
	# Orden estable, fácil de ajustar desde el árbol de escenas.
	for i in range(GREEN_COUNTS[index]):
		_spawn_enemy(green_slime_scene, ground[i])
	for i in range(PINK_COUNTS[index]):
		_spawn_enemy(pink_slime_scene, ground[GREEN_COUNTS[index] + i])
	for i in range(BEE_COUNTS[index]):
		_spawn_enemy(bee_scene, air[i])
	for i in range(coins_total):
		_spawn_coin(coin_markers[i])
	if wave >= 2 and heart_scene != null and heart_spawn != null:
		var heart := heart_scene.instantiate() as Node2D
		heart.position = active_items.to_local(heart_spawn.global_position)
		active_items.add_child(heart)
	player.call("set_gameplay_enabled", true)
	wave_changed.emit(wave)
	time_changed.emit(time_left)
	enemies_changed.emit(enemies_remaining, enemies_total)
	coins_changed.emit(coins_collected, coins_total)
	wave_message.emit("¡OLEADA %d!" % wave)
	timer.start()


func _spawn_enemy(scene: PackedScene, marker: Marker2D) -> void:
	var enemy := scene.instantiate() as Node2D
	enemy.position = active_enemies.to_local(marker.global_position)
	enemy.connect("enemy_defeated", _on_enemy_defeated)
	active_enemies.add_child(enemy)


func _spawn_coin(marker: Marker2D) -> void:
	var coin := coin_scene.instantiate() as Node2D
	coin.position = active_items.to_local(marker.global_position)
	coin.connect("coin_collected", _on_coin_collected)
	active_items.add_child(coin)


func _on_enemy_defeated(points: int) -> void:
	if phase != Phase.PLAYING:
		return
	enemies_remaining = maxi(0, enemies_remaining - 1)
	GameManager.add_score(points)
	enemies_changed.emit(enemies_remaining, enemies_total)
	_check_objectives()


func _on_coin_collected(points: int) -> void:
	if phase != Phase.PLAYING:
		return
	coins_collected = mini(coins_total, coins_collected + 1)
	GameManager.add_score(points)
	coins_changed.emit(coins_collected, coins_total)
	_check_objectives()


func _check_objectives() -> void:
	if phase != Phase.PLAYING or enemies_remaining != 0 or coins_collected != coins_total:
		return
	phase = Phase.BETWEEN
	timer.stop()
	GameManager.add_score(200 + time_left * 5)
	GameManager.completed_waves = wave
	wave_completed.emit(wave)
	player.call("set_gameplay_enabled", false)
	call_deferred("_complete_wave")


func _complete_wave() -> void:
	wave_message.emit("¡OLEADA COMPLETADA!")
	await get_tree().create_timer(transition_duration, false).timeout
	_cleanup_wave()
	if wave == WAVE_TIMES.size():
		phase = Phase.FINISHED
		GameManager.end_run(true, "Completaste las tres oleadas.")
		GameManager.open_result()
	else:
		_start_wave(wave + 1)


func _on_timer_timeout() -> void:
	if phase != Phase.PLAYING:
		return
	time_left = maxi(0, time_left - 1)
	time_changed.emit(time_left)
	if time_left == 0:
		_lose("Tiempo agotado")


func _on_player_died() -> void:
	if phase == Phase.PLAYING:
		_lose("Sin puntos de vida")


func _lose(reason: String) -> void:
	if phase != Phase.PLAYING:
		return
	phase = Phase.FINISHED
	timer.stop()
	player.call("set_gameplay_enabled", false)
	for enemy in active_enemies.get_children():
		enemy.set("active", false)
		if enemy is CharacterBody2D:
			enemy.velocity = Vector2.ZERO
	wave_message.emit(reason)
	GameManager.end_run(false, reason)
	call_deferred("_show_result")


func _show_result() -> void:
	await get_tree().create_timer(result_delay, false).timeout
	GameManager.open_result()


func _cleanup_wave() -> void:
	for container in [active_enemies, active_items]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
