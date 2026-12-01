class_name CreditsPage
extends Control
## Créditos (desde el menú principal): equipo, herramientas, sonido y las licencias que
## la ley pide mostrar (Godot Engine y sus componentes de terceros, licencia MIT y otras).

signal closed

const TEAM_KEYS: Array[String] = ["CREDITS_TEAM", "CREDITS_CODE", "CREDITS_SOUND", "CREDITS_ART", "CREDITS_THANKS"]

var body: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 1200.0)
	column.add_child(UIStyle.make_title("CREDITS_TITLE", 34))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1140, 640)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)
	for key in TEAM_KEYS:
		_paragraph(tr(key), 20)
	_paragraph(tr("CREDITS_GODOT_TITLE"), 24, UIStyle.COLOR_HIGHLIGHT)
	_paragraph(Engine.get_license_text(), 14)
	_paragraph(tr("CREDITS_THIRD_PARTY_TITLE"), 24, UIStyle.COLOR_HIGHLIGHT)
	var info := Engine.get_copyright_info()
	var lines: PackedStringArray = []
	for component: Dictionary in info:
		var parts: PackedStringArray = []
		for p: Dictionary in component.get("parts", []):
			parts.append("%s (%s)" % [", ".join(PackedStringArray(p.get("copyright", []))), p.get("license", "")])
		lines.append("%s: %s" % [component.get("name", ""), "; ".join(parts)])
	_paragraph("\n".join(lines), 13)
	var back := UIStyle.make_button("MENU_BACK")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)


func _paragraph(text: String, size: int, color := Color.WHITE) -> void:
	var label := Label.new()
	label.text = text
	label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 1100
	label.add_theme_font_size_override("font_size", size)
	label.modulate = color
	body.add_child(label)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
