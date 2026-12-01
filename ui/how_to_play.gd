class_name HowToPlay
extends Control
## Página "Cómo jugar" (desde la pausa): controles y explicación de cada parte del juego.

signal closed

const SECTIONS: Array[String] = ["HOWTO_CONTROLS", "HOWTO_STREET", "HOWTO_CUSTOMERS", "HOWTO_GROWTH",
	"HOWTO_LOCAL", "HOWTO_BUILD", "HOWTO_SHOP", "HOWTO_STAFF", "HOWTO_HOME", "HOWTO_ZONES", "HOWTO_GOALS"]


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 1100.0)
	column.add_child(UIStyle.make_title("HOWTO_TITLE", 34))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1040, 640)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	scroll.add_child(body)
	for key in SECTIONS:
		var title := Label.new()
		title.text = key + "_TITLE"
		title.modulate = UIStyle.COLOR_HIGHLIGHT
		title.add_theme_font_size_override("font_size", 26)
		body.add_child(title)
		var text := Label.new()
		text.text = key
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 1000
		text.add_theme_font_size_override("font_size", 20)
		body.add_child(text)
	var back := UIStyle.make_button("MENU_BACK")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
