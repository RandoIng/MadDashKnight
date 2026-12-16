extends RefCounted

const THEME = preload("res://UI/GameTheme.tres")
const GOLD = Color("e1b653")
const ICE = Color("8ac8e6")


static func full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func label(parent: Control, value: String, font_size: int = 14, color: Color = Color.WHITE) -> Label:
	var item := Label.new()
	item.text = value
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	parent.add_child(item)
	return item


static func button(parent: Control, value: String, action: Callable) -> Button:
	var item := Button.new()
	item.text = value
	item.custom_minimum_size.y = 28.0
	item.pressed.connect(action)
	parent.add_child(item)
	return item


static func screen(root: Control, shade: Color) -> VBoxContainer:
	root.theme = THEME
	var background := ColorRect.new()
	background.color = shade
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(background)
	full_rect(background)
	var center := CenterContainer.new()
	root.add_child(center)
	full_rect(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 260.0
	center.add_child(panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	panel.add_child(list)
	return list


static func clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
