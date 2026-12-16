extends Control

const UI = preload("res://Script/UIFactory.gd")


func _ready() -> void:
	AudioManager.play_menu()
	var menu: VBoxContainer = UI.screen(self, Color("202631"))
	var title_color: Color = UI.GOLD if GameManager.won else Color("e36b6b")
	UI.label(menu, "¡VICTORIA!" if GameManager.won else "GAME OVER", 28, title_color)
	UI.label(menu, GameManager.result_reason, 14)
	UI.label(menu, "Oleadas: %d / 3" % GameManager.completed_waves, 14, UI.ICE)
	UI.label(menu, "Puntaje: %d" % GameManager.score, 22, UI.GOLD)
	UI.label(menu, "Récord: %d" % GameManager.high_score, 14)
	UI.button(menu, "Volver a jugar" if GameManager.won else "Reintentar", GameManager.open_map).grab_focus()
	UI.button(menu, "Menú principal", GameManager.open_menu)
