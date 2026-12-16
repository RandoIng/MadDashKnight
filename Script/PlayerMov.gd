extends CharacterBody2D

signal health_changed(current_health: int, maximum: int)
signal player_died

const SPEED = 150.0
const JUMP_VELOCITY = -370.0
const ROLL_SPEED = 200.0
const ROLL_DURATION = 1.0
const HURT_DURATION = 0.5
const INVULNERABILITY_DURATION = 2.0
const STOMP_BOUNCE = -180.0

@export var max_health: int = 5
@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var sonido_jump: AudioStreamPlayer2D = get_node_or_null("Jump")
@onready var sonido_hurt: AudioStreamPlayer2D = get_node_or_null("Hurt")
@onready var camera: Camera2D = get_node_or_null("Camera2D")

var health: int
var is_rolling: bool = false
var is_hurt: bool = false
var is_dead: bool = false
var facing_direction: float = 1.0
var gameplay_enabled: bool = true
var roll_left: float = 0.0
var hurt_left: float = 0.0
var invulnerability_left: float = 0.0
var visual_tween: Tween
var camera_tween: Tween
var camera_origin: Vector2 = Vector2.ZERO


func _ready() -> void:
	health = max_health
	add_to_group("Player")
	# Copia local: no cambiar los SpriteFrames de otras instancias.
	animation.sprite_frames = animation.sprite_frames.duplicate() as SpriteFrames
	for anim_name in ["Idle", "Run"]:
		animation.sprite_frames.set_animation_loop(anim_name, true)
	for anim_name in ["Roll", "Hit", "Death"]:
		animation.sprite_frames.set_animation_loop(anim_name, false)
	if not animation.animation_finished.is_connected(_on_animation_finished):
		animation.animation_finished.connect(_on_animation_finished)
	if camera != null:
		camera_origin = camera.offset
	animation.play("Idle")
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	# La gravedad sigue funcionando incluso cuando el jugador muere.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead:
		velocity.x = 0.0
		move_and_slide()
		return

	# Duraciones controladas por física: se detienen al pausar.
	if invulnerability_left > 0.0:
		invulnerability_left = maxf(invulnerability_left - delta, 0.0)
		if invulnerability_left <= 0.0:
			_reset_effects()
	if is_hurt:
		hurt_left -= delta
		if hurt_left <= 0.0:
			end_hurt()
	if is_rolling:
		roll_left -= delta
		if roll_left <= 0.0:
			end_roll()

	if not gameplay_enabled or is_hurt:
		velocity.x = 0.0
		move_and_slide()
		return

	if is_rolling:
		velocity.x = facing_direction * ROLL_SPEED
		move_and_slide()
		return

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * SPEED
		facing_direction = signf(direction)
		animation.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	if Input.is_action_just_pressed("roll") and is_on_floor():
		start_roll()
		move_and_slide()
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		if sonido_jump != null:
			sonido_jump.play()

	move_and_slide()
	if direction != 0.0 and is_on_floor():
		play_animation("Run")
	else:
		play_animation("Idle")


func play_animation(animation_name: StringName) -> void:
	if animation.animation != animation_name or not animation.is_playing():
		animation.play(animation_name)


func start_roll() -> void:
	if is_rolling or is_hurt or is_dead or not gameplay_enabled:
		return
	is_rolling = true
	roll_left = ROLL_DURATION
	velocity.x = facing_direction * ROLL_SPEED
	animation.play("Roll")
	animation.set_frame_and_progress(0, 0.0)


func end_roll() -> void:
	is_rolling = false
	roll_left = 0.0
	velocity.x = 0.0
	if not is_dead and not is_hurt:
		animation.play("Idle")


func take_damage(amount: int = 1) -> void:
	if is_dead or is_hurt or is_rolling or not gameplay_enabled or amount <= 0:
		return
	# La protección continúa aunque haya terminado la animación Hit.
	if invulnerability_left > 0.0:
		return
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	if sonido_hurt != null:
		sonido_hurt.play()
	if health == 0:
		die()
		return
	is_hurt = true
	hurt_left = HURT_DURATION
	invulnerability_left = INVULNERABILITY_DURATION
	velocity.x = 0.0
	animation.play("Hit")
	animation.set_frame_and_progress(0, 0.0)
	_damage_effects()


func end_hurt() -> void:
	is_hurt = false
	hurt_left = 0.0
	if not is_dead:
		animation.play("Idle")


func die() -> void:
	if is_dead:
		return
	if health != 0:
		health = 0
		health_changed.emit(health, max_health)
	is_dead = true
	is_hurt = false
	is_rolling = false
	roll_left = 0.0
	hurt_left = 0.0
	invulnerability_left = 0.0
	velocity.x = 0.0
	# No detener la velocidad vertical ni la gravedad.
	_reset_effects()
	animation.play("Death")
	animation.set_frame_and_progress(0, 0.0)
	player_died.emit()


func _on_animation_finished() -> void:
	if is_dead and animation.animation == &"Death":
		animation.pause() # Mantener el último fotograma.


func fall_damage(respawn_position: Vector2) -> void:
	if is_dead:
		return
	# Reiniciar acciones para que la caída también penalice durante Roll o Hit.
	is_rolling = false
	is_hurt = false
	roll_left = 0.0
	hurt_left = 0.0
	# Las caídas conservan su penalización, incluso durante la protección.
	invulnerability_left = 0.0
	velocity = Vector2.ZERO
	global_position = respawn_position
	_reset_effects()
	animation.play("Idle")
	# Permitir que una caída durante transición también vuelva al punto seguro,
	# sin descontar vida si los controles están deshabilitados.
	if gameplay_enabled:
		take_damage(1)


func heal(amount: int = 1) -> bool:
	if is_dead or not gameplay_enabled or amount <= 0 or health >= max_health:
		return false
	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)
	return true


func bounce_on_enemy() -> void:
	if not is_dead:
		velocity.y = STOMP_BOUNCE


func set_gameplay_enabled(enabled: bool) -> void:
	gameplay_enabled = enabled
	if not enabled:
		end_roll()
		velocity.x = 0.0


func _damage_effects() -> void:
	_reset_effects()
	visual_tween = create_tween()
	# Parpadeo durante los dos segundos de invulnerabilidad.
	var blink_step: float = INVULNERABILITY_DURATION / 20.0
	for i in range(10):
		visual_tween.tween_property(animation, "modulate:a", 0.35, blink_step)
		visual_tween.tween_property(animation, "modulate:a", 1.0, blink_step)
	if camera != null:
		camera_tween = create_tween()
		camera_tween.tween_property(camera, "offset", camera_origin + Vector2(2, -1), 0.04)
		camera_tween.tween_property(camera, "offset", camera_origin + Vector2(-2, 1), 0.05)
		camera_tween.tween_property(camera, "offset", camera_origin, 0.08)


func _reset_effects() -> void:
	if visual_tween != null and visual_tween.is_valid():
		visual_tween.kill()
	animation.modulate.a = 1.0
	if camera_tween != null and camera_tween.is_valid():
		camera_tween.kill()
	if camera != null:
		camera.offset = camera_origin
