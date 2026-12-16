extends Area2D

@export var heal_amount: int = 1
@export_flags_2d_physics var player_mask: int = 1
@export var auto_detect_player: bool = true
@onready var sonido: AudioStreamPlayer2D = get_node_or_null("HeartSound")
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
var collected: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = player_mask
	_sync_mask()
	monitoring = true
	if sprite != null and sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation(sprite.animation) and not sprite.is_playing():
			sprite.play()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	call_deferred("_sync_mask")


func _sync_mask() -> void:
	if auto_detect_player:
		var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
		if player != null:
			collision_mask = player.collision_layer


func _physics_process(_delta: float) -> void:
	if collected:
		return
	for body in get_overlapping_bodies():
		_on_body_entered(body)
		if collected:
			break


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("Player") or not body.has_method("heal"):
		return
	if not body.call("heal", heal_amount):
		return
	collected = true
	hide()
	set_deferred("monitoring", false)
	if sonido != null and sonido.stream != null:
		sonido.play()
		await get_tree().create_timer(maxf(0.1, sonido.stream.get_length() / maxf(sonido.pitch_scale, 0.01)), false).timeout
	queue_free()
