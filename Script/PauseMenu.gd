extends CanvasLayer

const UI = preload("res://Script/UIFactory.gd")
const OPTIONS = preload("res://Script/Options.gd")
var root: Control
var menu: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	root = Control.new()
	add_child(root)
	UI.full_rect(root)
	menu = UI.screen(root, Color(0.04, 0.06, 0.09, 0.72))
	root.hide()
	_show_main()


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	# ui_cancel permite Esc aunque todavía no exista la acción pause.
	if event.is_action_pressed("ui_cancel") or (InputMap.has_action("pause") and event.is_action_pressed("pause")):
		if not GameManager.run_active:
			return
		if root.visible:
			_resume()
		else:
			_pause()
		get_viewport().set_input_as_handled()


func _pause() -> void:
	get_tree().paused = true
	root.show()
	_show_main()


func _resume() -> void:
	root.hide()
	get_tree().paused = false


func _show_main() -> void:
	UI.clear(menu)
	UI.label(menu, "PAUSA", 24, UI.GOLD)
	var resume_button: Button = UI.button(menu, "Continuar", _resume)
	UI.button(menu, "Opciones", _show_options)
	UI.button(menu, "Reintentar", GameManager.open_map)
	UI.button(menu, "Menú principal", GameManager.open_menu)
	if root.visible:
		resume_button.grab_focus()


func _show_options() -> void:
	UI.clear(menu)
	var options = OPTIONS.new()
	options.back_requested.connect(_show_main)
	menu.add_child(options)
