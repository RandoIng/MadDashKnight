extends CharacterBody2D

signal enemy_defeated(points: int)

enum State { START, PATROL, CHASE, ATTACK, RETREAT, DEAD }
@export_enum("Slime verde", "Slime rosado", "Abeja") var enemy_type: int = 0
@export var green_speed: float = 30.0
@export var pink_speed: float = 50.0
@export var bee_speed: float = 65.0
@export var patrol_distance: float = 55.0
@export var detection_distance: float = 95.0
@export var attack_distance: float = 55.0
@export var dive_speed: float = 110.0
@export var hover_height: float = 4.0
@export var hover_speed: float = 4.0
@export var damage: int = 1
@export var stomp_tolerance: float = 6.0
@export var death_duration: float = 0.45
@export_flags_2d_physics var player_mask: int = 2

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_area: Area2D = $DamageArea
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var ground_ray: RayCast2D = get_node_or_null("GroundRay")
@onready var sonido_tap: AudioStreamPlayer2D = get_node_or_null("Tap")

var state: State = State.PATROL
var direction: float = 1.0
var origin: Vector2
var patrol_center: Vector2
var player: CharacterBody2D
var ray_distance: float = 8.0
var ray_center_x: float = 0.0
var attack_target: Vector2
var state_time: float = 0.0
var flight_time: float = 0.0
var start_duration: float = 0.0
var points: int = 100
var active: bool = true

# Historial de posiciones para detectar el salto aunque velocity.y cambie.
var previous_player_bounds: Rect2
var previous_enemy_bounds: Rect2
var contact_sample_valid: bool = false


func _ready() -> void:
	add_to_group("Enemy")
	origin = global_position
	patrol_center = origin
	collision_layer = 4 # Capa 3: Enemy.
	collision_mask = 1 # Capa 1: escenario.
	damage_area.collision_layer = 0
	damage_area.collision_mask = player_mask
	damage_area.monitoring = true
	if body_shape.shape == null:
		push_warning("Enemy: falta Shape en CollisionShape2D principal.")
	if enemy_type == 0:
		points = 100
	elif enemy_type == 1:
		points = 150
	else:
		points = 200
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	if enemy_type != 2:
		floor_snap_length = 4.0
		_setup_ground_ray()
	_find_player()

	# Cada instancia conserva sus propios ajustes de bucle.
	if animation.sprite_frames != null:
		animation.sprite_frames = animation.sprite_frames.duplicate() as SpriteFrames
		for anim_name in [&"Start", &"Death", &"Attack"]:
			if _has_animation(anim_name):
				animation.sprite_frames.set_animation_loop(anim_name, false)
		for anim_name in [&"Walk", &"Run", &"Idle", &"Move"]:
			if _has_animation(anim_name):
				animation.sprite_frames.set_animation_loop(anim_name, true)
	if enemy_type != 2 and _has_animation(&"Start"):
		_change_state(State.START)
		start_duration = _animation_duration(&"Start")
		_play_once(&"Start")
	else:
		_play_movement()


func _physics_process(delta: float) -> void:
	if state == State.DEAD or not active:
		return
	if not is_instance_valid(player):
		_find_player()
	state_time += delta
	if enemy_type == 2:
		flight_time += delta
		_fly()
	else:
		# Mantener una pequeña presión hacia el suelo en cada paso de física.
		if is_on_floor() and velocity.y >= 0.0:
			velocity.y = 0.0
		velocity += get_gravity() * delta
		if state == State.START:
			velocity.x = 0.0
			if state_time >= start_duration:
				_change_state(State.PATROL)
		else:
			_walk()
	if absf(velocity.x) > 0.1:
		animation.flip_h = velocity.x < 0.0
	move_and_slide()
	# Actualizar las muestras incluso durante Start.
	_check_contact(state != State.START)


func _find_player() -> void:
	player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
	if is_instance_valid(player):
		# Funciona tanto con jugador en capa 1 como en capa 2.
		damage_area.collision_mask = player.collision_layer
		# El combate usa DamageArea: evitar que los cuerpos se empujen o
		# que el aterrizaje sobre el slime anule el descenso del jugador.
		add_collision_exception_with(player)
		player.add_collision_exception_with(self)
		if ground_ray != null:
			ground_ray.add_exception(player)
	contact_sample_valid = false


func _player_available() -> bool:
	return is_instance_valid(player) and player.get("is_dead") != true and player.get("gameplay_enabled") != false


func _change_state(next: State) -> void:
	if state == next:
		return
	state = next
	state_time = 0.0
	if state == State.ATTACK:
		_play_once(&"Attack")
	elif state != State.START and state != State.DEAD:
		_play_movement()


func _setup_ground_ray() -> void:
	# Si la escena ya trae un GroundRay se conserva; si no, se crea.
	if ground_ray == null:
		ground_ray = RayCast2D.new()
		ground_ray.name = "GroundRay"
		add_child(ground_ray)
		var bounds := Rect2(-6, -5, 12, 10)
		if body_shape.shape != null:
			bounds = body_shape.transform * body_shape.shape.get_rect()
		ray_center_x = bounds.get_center().x
		ray_distance = bounds.size.x * 0.5 + 2.0
		ground_ray.position = Vector2(ray_center_x + ray_distance, bounds.end.y - 2.0)
		ground_ray.target_position = Vector2(0.0, 8.0)
	else:
		ray_distance = maxf(absf(ground_ray.position.x), 4.0)
	ground_ray.collision_mask = 1
	ground_ray.collide_with_areas = false
	ground_ray.enabled = true
	ground_ray.add_exception(self)


func _walk() -> void:
	var speed: float = green_speed if enemy_type == 0 else pink_speed
	if enemy_type == 1 and _player_available() and global_position.distance_to(player.global_position) <= detection_distance:
		_change_state(State.CHASE)
	else:
		_change_state(State.PATROL)
	match state:
		State.PATROL:
			if global_position.x >= patrol_center.x + patrol_distance:
				direction = -1.0
			elif global_position.x <= patrol_center.x - patrol_distance:
				direction = 1.0
			if _blocked(direction):
				if not _blocked(-direction):
					direction *= -1.0
					velocity.x = direction * speed
				else:
					velocity.x = 0.0
			else:
				velocity.x = direction * speed
		State.CHASE:
			var dx: float = player.global_position.x - global_position.x
			if absf(dx) > 2.0:
				direction = signf(dx)
			velocity.x = 0.0 if absf(dx) <= 2.0 or _blocked(direction) else direction * speed
	# No pausar y reanudar Walk/Run cada vez que el rayo detecta un borde.
	_play_movement()


func _blocked(side: float) -> bool:
	if is_on_wall() and get_wall_normal().x * side < -0.5:
		return true
	if ground_ray == null or not is_on_floor():
		return false
	ground_ray.position.x = ray_center_x + ray_distance * side
	ground_ray.force_raycast_update()
	return not ground_ray.is_colliding()


func _fly() -> void:
	# Oscilación de vuelo: cambia la posición real mediante velocity.
	# Así el sprite y ambas colisiones se mueven juntos.
	var wave_y: float = sin(flight_time * hover_speed) * hover_height
	match state:
		State.PATROL:
			if global_position.x >= patrol_center.x + patrol_distance:
				direction = -1.0
			elif global_position.x <= patrol_center.x - patrol_distance:
				direction = 1.0
			if is_on_wall() and get_wall_normal().x * direction < -0.5:
				direction *= -1.0
			var target_y: float = patrol_center.y + wave_y
			velocity = Vector2(direction * bee_speed, clampf((target_y - global_position.y) * 8.0, -bee_speed, bee_speed))
			if _player_available() and global_position.distance_to(player.global_position) <= detection_distance:
				_change_state(State.CHASE)
		State.CHASE:
			if not _player_available() or state_time >= 1.5:
				_change_state(State.RETREAT)
				return
			var above: Vector2 = player.global_position + Vector2(0.0, -35.0 + wave_y * 0.5)
			velocity = ((above - global_position) * 5.0).limit_length(bee_speed)
			if global_position.distance_to(player.global_position) <= attack_distance and player.global_position.y > global_position.y + 12.0:
				attack_target = player.global_position
				_change_state(State.ATTACK)
		State.ATTACK:
			# La picada apunta a la posición capturada, no sigue al jugador.
			velocity = global_position.direction_to(attack_target) * dive_speed
			if state_time >= 0.55 or global_position.distance_to(attack_target) < 5.0 or is_on_wall():
				_change_state(State.RETREAT)
		State.RETREAT:
			velocity = ((patrol_center - global_position) * 5.0).limit_length(bee_speed)
			if global_position.distance_to(patrol_center) <= 5.0:
				_change_state(State.PATROL)
			elif state_time >= 2.0:
				# Si hay un obstáculo, patrullar desde aquí sin teletransportarse.
				patrol_center = global_position
				_change_state(State.PATROL)


func _check_contact(combat_enabled: bool) -> void:
	if not _player_available():
		contact_sample_valid = false
		return
	var pshape := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if pshape == null or pshape.shape == null or body_shape.shape == null:
		return
	var p: Rect2 = pshape.global_transform * pshape.shape.get_rect()
	var e: Rect2 = body_shape.global_transform * body_shape.shape.get_rect()
	var old_p: Rect2 = previous_player_bounds if contact_sample_valid else p
	var old_e: Rect2 = previous_enemy_bounds if contact_sample_valid else e
	var valid_history: bool = contact_sample_valid and old_p.get_center().distance_to(p.get_center()) < 48.0 and old_e.get_center().distance_to(e.get_center()) < 32.0
	previous_player_bounds = p
	previous_enemy_bounds = e
	contact_sample_valid = true
	if not combat_enabled:
		return

	# El contacto del Area2D puede ir un paso por detrás. El salto se
	# evalúa también con el cruce de los pies sobre la parte superior.
	var overlapping: bool = damage_area.overlaps_body(player)
	if player.get("is_rolling") == true:
		return
	if player.get("is_hurt") == true:
		return
	if _is_stomp(p, e, old_p, old_e, valid_history):
		if player.has_method("bounce_on_enemy"):
			player.call("bounce_on_enemy")
		else:
			player.velocity.y = -180.0
		defeat()
		return

	if not overlapping:
		return
	# Evitar que un área de daño extendida por arriba interrumpa un salto
	# antes de que los pies alcancen el cuerpo del enemigo.
	var descending: bool = player.velocity.y > 0.0 or (valid_history and p.end.y > old_p.end.y + 0.1)
	if descending and p.get_center().y < e.position.y and p.end.y < e.position.y:
		return
	# Ignorar un solapamiento antiguo si las formas ya no están cerca.
	var near_damage_shape: bool = false
	for child in damage_area.get_children():
		if child is CollisionShape2D:
			var shape_node := child as CollisionShape2D
			if shape_node.shape != null and not shape_node.disabled:
				var bounds: Rect2 = shape_node.global_transform * shape_node.shape.get_rect()
				if p.intersects(bounds, true):
					near_damage_shape = true
					break
	if near_damage_shape and player.has_method("take_damage"):
		player.call("take_damage", damage)


func _is_stomp(p: Rect2, e: Rect2, old_p: Rect2, old_e: Rect2, valid_history: bool) -> bool:
	# Los pies tienen que acercarse desde arriba, no desde un costado.
	var descending: bool = player.velocity.y > 0.0 or (valid_history and p.end.y > old_p.end.y + 0.1)
	if not descending or p.get_center().y >= e.position.y:
		return false
	var old_gap: float = old_p.end.y - old_e.position.y
	var gap: float = p.end.y - e.position.y
	var horizontal: bool = p.end.x > e.position.x and p.position.x < e.end.x
	# Aceptar contacto directo dentro de una pequeña tolerancia.
	if horizontal and gap >= -1.0 and gap <= stomp_tolerance:
		if not valid_history or old_gap <= 1.0:
			return true
	# Capturar también un cruce completo entre dos frames de física.
	if valid_history and old_gap <= 0.0 and gap >= 0.0:
		var weight: float = clampf(-old_gap / maxf(gap - old_gap, 0.001), 0.0, 1.0)
		var px: float = lerpf(old_p.position.x, p.position.x, weight)
		var ex: float = lerpf(old_e.position.x, e.position.x, weight)
		return px + p.size.x > ex and px < ex + e.size.x
	return false


func defeat() -> void:
	if state == State.DEAD:
		return
	_change_state(State.DEAD)
	velocity = Vector2.ZERO
	damage_area.set_deferred("monitoring", false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	body_shape.set_deferred("disabled", true)
	var anim_time: float = 0.0
	if _has_animation(&"Death"):
		_play_once(&"Death")
		anim_time = _animation_duration(&"Death")
	else:
		animation.pause()
	var fade: Tween = create_tween()
	if anim_time > 0.0:
		fade.tween_interval(anim_time)
	fade.tween_property(animation, "modulate:a", 0.0, maxf(death_duration, 0.05))
	var wait_time: float = anim_time + maxf(death_duration, 0.05)
	if sonido_tap != null and sonido_tap.stream != null:
		sonido_tap.play()
		wait_time = maxf(wait_time, sonido_tap.stream.get_length() / maxf(sonido_tap.pitch_scale, 0.01))
	enemy_defeated.emit(points)
	await get_tree().create_timer(wait_time, false).timeout
	queue_free()


func reset_after_fall() -> void:
	if state == State.DEAD or not active:
		return
	global_position = origin
	patrol_center = origin
	velocity = Vector2.ZERO
	flight_time = 0.0
	contact_sample_valid = false
	_change_state(State.PATROL)
	_play_movement()


func _play_movement() -> void:
	var anim_name: StringName = &"Walk" if enemy_type == 0 else &"Run"
	if enemy_type == 2:
		anim_name = &"Idle"
	if not _has_animation(anim_name):
		anim_name = &"Move"
	if _has_animation(anim_name) and (animation.animation != anim_name or not animation.is_playing()):
		animation.play(anim_name)


func _has_animation(anim_name: StringName) -> bool:
	return animation.sprite_frames != null and animation.sprite_frames.has_animation(anim_name) and animation.sprite_frames.get_frame_count(anim_name) > 0


func _play_once(anim_name: StringName) -> void:
	if _has_animation(anim_name):
		animation.play(anim_name)
		animation.set_frame_and_progress(0, 0.0)


func _animation_duration(anim_name: StringName) -> float:
	if not _has_animation(anim_name):
		return 0.0
	var duration: float = 0.0
	for i in range(animation.sprite_frames.get_frame_count(anim_name)):
		duration += animation.sprite_frames.get_frame_duration(anim_name, i)
	return duration / maxf(animation.sprite_frames.get_animation_speed(anim_name) * absf(animation.speed_scale), 0.1)
