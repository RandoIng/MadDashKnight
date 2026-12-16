extends Area2D

signal coin_collected(points: int)

@export var points: int = 10
@export var float_height: float = 2.0
@export var float_speed: float = 3.0
# Valor 1 mantiene la configuración original. Cambiar a capa 2 al migrar.
@export_flags_2d_physics var player_mask: int = 1
@export var auto_detect_player: bool = true
@export var animation_name: StringName = &""
@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var sonido_coin: AudioStreamPlayer2D = get_node_or_null("CoinSound")

var collected: bool = false
var initial_y: float
var time: float = 0.0


func _ready() -> void:
	monitoring = true
	collision_layer = 0
	collision_mask = player_mask
	_sync_mask()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	call_deferred("_sync_mask")
	initial_y = animation.position.y
	if animation_name != &"":
		animation.play(animation_name)
	else:
		animation.play()


func _process(delta: float) -> void:
	if collected:
		return
	time += delta
	animation.position.y = initial_y + sin(time * float_speed) * float_height


func _sync_mask() -> void:
	if auto_detect_player:
		var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
		if player != null:
			collision_mask = player.collision_layer


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("Player"):
		return
	if body.get("is_dead") == true or body.get("gameplay_enabled") == false:
		return
	collected = true
	animation.hide()
	set_deferred("monitoring", false)
	coin_collected.emit(points)
	if sonido_coin != null and sonido_coin.stream != null:
		sonido_coin.play()
		# Duración finita: no quedar esperando un audio configurado en loop.
		await get_tree().create_timer(maxf(0.1, sonido_coin.stream.get_length() / maxf(sonido_coin.pitch_scale, 0.01)), false).timeout
	queue_free()
