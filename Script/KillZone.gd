extends Area2D

@export var spawn_point: Marker2D
# La capa 3 corresponde a los enemigos del Enemy.gd corregido.
@export_flags_2d_physics var detected_layers: int = 5
@export var auto_detect_player: bool = true


func _ready() -> void:
	monitoring = true
	collision_layer = 0
	collision_mask = detected_layers
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	call_deferred("_sync_mask")


func _sync_mask() -> void:
	if auto_detect_player:
		var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
		if player != null:
			collision_mask = player.collision_layer | 4


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.has_method("fall_damage"):
		if spawn_point != null:
			body.call_deferred("fall_damage", spawn_point.global_position)
		else:
			push_error("KillZone: asigna el SpawnPoint en el inspector.")
	elif body.is_in_group("Enemy") and body.has_method("reset_after_fall"):
		body.call_deferred("reset_after_fall")
