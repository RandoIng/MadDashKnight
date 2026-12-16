extends Control

const UI = preload("res://Script/UIFactory.gd")
const OPTIONS = preload("res://Script/Options.gd")
@export var logo: Texture2D
@export var menu_background: Texture2D
var menu: VBoxContainer


func _ready() -> void:
	AudioManager.play_menu()
	# La imagen de Canva es opcional; sin ella hay un fondo de color.
	if menu_background != null:
		var image := TextureRect.new()
		image.texture = menu_background
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(image)
		UI.full_rect(image)
	menu = UI.screen(self, Color(0.08, 0.11, 0.16, 0.70 if menu_background != null else 1.0))
	_show_main()


func _show_main() -> void:
	UI.clear(menu)
	if logo != null:
		var image := TextureRect.new()
		image.texture = logo
		image.custom_minimum_size = Vector2(210, 65)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menu.add_child(image)
	else:
		UI.label(menu, "MAD DASH KNIGHT", 24, UI.GOLD)
	UI.label(menu, "Récord: %d" % GameManager.high_score, 14, UI.ICE)
	var play_button: Button = UI.button(menu, "Jugar", GameManager.open_map)
	UI.button(menu, "Instrucciones", _show_instructions)
	UI.button(menu, "Opciones", _show_options)
	UI.button(menu, "Salir", _quit)
	play_button.grab_focus()


func _show_instructions() -> void:
	UI.clear(menu)
	UI.label(menu, "INSTRUCCIONES", 22, UI.GOLD)
	var description: Label = UI.label(menu, "A / D o flechas: moverse\nEspacio: saltar\nShift: rodar (protección ante enemigos)\nEsc: pausa\n\nSalta encima de los enemigos.\nRecoge todas las monedas.\nCompleta 3 oleadas: 30, 25 y 20 s.\nCaer resta una vida. Vida inicial: 5.\nEl corazón recupera 1 vida.\nTras un golpe: 2 s de protección.\nDerrota si pierdes la vida o el tiempo.", 13)
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UI.button(menu, "Volver", _show_main).grab_focus()


func _show_options() -> void:
	UI.clear(menu)
	var options = OPTIONS.new()
	options.back_requested.connect(_show_main)
	menu.add_child(options)


func _quit() -> void:
	get_tree().quit()
