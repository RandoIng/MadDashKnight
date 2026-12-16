extends VBoxContainer

signal back_requested
const UI = preload("res://Script/UIFactory.gd")


func _ready() -> void:
	theme = UI.THEME
	add_theme_constant_override("separation", 6)
	UI.label(self, "OPCIONES", 22, UI.GOLD)
	_add_slider("Música", GameManager.music_volume, GameManager.set_music_volume)
	_add_slider("Efectos", GameManager.sfx_volume, GameManager.set_sfx_volume)
	UI.button(self, "Volver", _go_back)


func _add_slider(title: String, initial: float, setter: Callable) -> void:
	var description: Label = UI.label(self, "%s: %d%%" % [title, roundi(initial * 100.0)])
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = initial * 100.0
	slider.custom_minimum_size = Vector2(180, 20)
	add_child(slider)
	slider.value_changed.connect(func(value: float):
		description.text = "%s: %d%%" % [title, roundi(value)]
		setter.call(value / 100.0)
	)


func _go_back() -> void:
	back_requested.emit()
