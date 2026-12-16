extends CanvasLayer

@export var player: CharacterBody2D
@export var wave_manager: Node
const UI = preload("res://Script/UIFactory.gd")
var health_bar: ProgressBar
var health_label: Label
var coins_label: Label
var enemies_label: Label
var wave_label: Label
var time_label: Label
var score_label: Label
var best_label: Label
var message_label: Label
var score_tween: Tween
var life_tween: Tween
var message_tween: Tween
var previous_health: int = -1


func _ready() -> void:
	layer = 10
	_build()
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.high_score_changed.connect(_on_best_changed)
	if player != null:
		player.connect("health_changed", _on_health_changed)
	if wave_manager != null:
		wave_manager.connect("wave_changed", _on_wave_changed)
		wave_manager.connect("time_changed", _on_time_changed)
		wave_manager.connect("enemies_changed", _on_enemies_changed)
		wave_manager.connect("coins_changed", _on_coins_changed)
		wave_manager.connect("wave_message", _on_message)
	else:
		push_error("HUD: falta asignar WaveManager.")
	call_deferred("_sync_initial_values")


func _build() -> void:
	var root := Control.new()
	root.theme = UI.THEME
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	UI.full_rect(root)
	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 8.0
	bar.offset_right = -8.0
	bar.offset_top = 6.0
	bar.add_theme_constant_override("separation", 8)
	var left := VBoxContainer.new()
	var center := VBoxContainer.new()
	var right := VBoxContainer.new()
	for column in [left, center, right]:
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(column)
	health_label = UI.label(left, "VIDA: 5/5", 12)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size.y = 9.0
	health_bar.max_value = 5.0
	health_bar.value = 5.0
	health_bar.show_percentage = false
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(health_bar)
	coins_label = UI.label(left, "MONEDAS: 0/0", 12, UI.GOLD)
	enemies_label = UI.label(left, "DERROTADOS: 0/0", 12)
	wave_label = UI.label(center, "OLEADA: 0/3", 14, UI.ICE)
	time_label = UI.label(center, "00:00", 24, UI.GOLD)
	score_label = UI.label(right, "PUNTOS: 0", 15)
	best_label = UI.label(right, "RÉCORD: 0", 12, UI.GOLD)
	for label in [health_label, coins_label, enemies_label, wave_label, time_label, score_label, best_label]:
		label.add_theme_color_override("font_outline_color", Color("202631"))
		label.add_theme_constant_override("outline_size", 3)
	# Mensajes centrados, independientes de la cámara.
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", UI.GOLD)
	message_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	message_label.add_theme_constant_override("shadow_offset_x", 1)
	message_label.add_theme_constant_override("shadow_offset_y", 1)
	message_label.add_theme_font_size_override("font_size", 22)
	message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(message_label)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	message_label.offset_left = -145.0
	message_label.offset_right = 145.0
	message_label.offset_top = -20.0
	message_label.offset_bottom = 20.0
	message_label.hide()


func _sync_initial_values() -> void:
	_on_score_changed(GameManager.score)
	_on_best_changed(GameManager.high_score)
	if player != null:
		_on_health_changed(int(player.get("health")), int(player.get("max_health")))
	if wave_manager != null:
		_on_wave_changed(int(wave_manager.get("wave")))
		_on_time_changed(int(wave_manager.get("time_left")))
		_on_enemies_changed(int(wave_manager.get("enemies_remaining")), int(wave_manager.get("enemies_total")))
		_on_coins_changed(int(wave_manager.get("coins_collected")), int(wave_manager.get("coins_total")))


func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = "VIDA: %d/%d" % [current, maximum]
	health_bar.max_value = maximum
	health_bar.value = current
	if previous_health >= 0 and current < previous_health:
		if life_tween != null and life_tween.is_valid():
			life_tween.kill()
		health_bar.modulate = Color.WHITE
		life_tween = create_tween()
		life_tween.tween_property(health_bar, "modulate:a", 0.35, 0.10)
		life_tween.tween_property(health_bar, "modulate:a", 1.0, 0.15)
	previous_health = current


func _on_score_changed(value: int) -> void:
	score_label.text = "PUNTOS: %d" % value
	if score_tween != null and score_tween.is_valid():
		score_tween.kill()
	score_label.pivot_offset = score_label.size * 0.5
	score_label.scale = Vector2.ONE
	score_tween = create_tween()
	score_tween.tween_property(score_label, "scale", Vector2(1.15, 1.15), 0.08)
	score_tween.tween_property(score_label, "scale", Vector2.ONE, 0.14)


func _on_best_changed(value: int) -> void:
	best_label.text = "RÉCORD: %d" % value


func _on_coins_changed(collected: int, total: int) -> void:
	coins_label.text = "MONEDAS: %d/%d" % [collected, total]


func _on_enemies_changed(remaining: int, total: int) -> void:
	enemies_label.text = "DERROTADOS: %d/%d" % [total - remaining, total]


func _on_wave_changed(number: int) -> void:
	wave_label.text = "OLEADA: %d/3" % number


func _on_time_changed(seconds: int) -> void:
	time_label.text = "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	time_label.add_theme_color_override("font_color", Color("ff7777") if seconds <= 5 else UI.GOLD)


func _on_message(message: String) -> void:
	if message_tween != null and message_tween.is_valid():
		message_tween.kill()
	message_label.text = message
	message_label.modulate.a = 1.0
	message_label.show()
	message_tween = create_tween()
	message_tween.tween_interval(0.9)
	message_tween.tween_property(message_label, "modulate:a", 0.0, 0.3)
	message_tween.tween_callback(message_label.hide)
