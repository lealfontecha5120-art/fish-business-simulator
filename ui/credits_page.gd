class_name CreditsPage
extends Control
## Créditos (desde el menú principal): equipo, herramientas, sonido y las licencias que
## la ley pide mostrar (Godot Engine y sus componentes de terceros, licencia MIT y otras).

signal closed

const TEAM_KEYS: Array[String] = ["CREDITS_TEAM", "CREDITS_CODE", "CREDITS_SOUND", "CREDITS_ART", "CREDITS_THANKS"]
## Licencias de las fuentes (SIL OFL 1.1): la licencia pide incluir su texto con el juego.
const FONT_LICENSES: Array[String] = ["res://assets/fonts/OFL_Baloo2.txt", "res://assets/fonts/OFL_Nunito.txt",
	"res://assets/fonts/OFL_NotoSansSymbols2.txt"]

var body: VBoxContainer
var _scroll: ScrollContainer
var _back: Button
var _locale := ""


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
	column.add_child(UIStyle.make_title("CREDITS_TITLE", UIStyle.SIZE_SUBTITLE))
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(1140, 640)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	_scroll.add_child(body)
	_fill()
	_back = UIStyle.make_button("MENU_BACK")
	_back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_back.pressed.connect(func() -> void: closed.emit())
	column.add_child(_back)
	visibility_changed.connect(func() -> void:
		if visible:
			_scroll.scroll_vertical = 0
			UIStyle.appear(self)
			UIStyle.focus_later(_back))


func _notification(what: int) -> void:
	# Si cambian el idioma en Opciones, los créditos se vuelven a escribir en el idioma nuevo.
	if what == NOTIFICATION_TRANSLATION_CHANGED and body and TranslationServer.get_locale() != _locale:
		for child in body.get_children():
			body.remove_child(child)
			child.queue_free()
		_fill()


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, true)


func _fill() -> void:
	_locale = TranslationServer.get_locale()
	for key in TEAM_KEYS:
		_paragraph(tr(key), UIStyle.SIZE_DETAIL)
	_paragraph(tr("CREDITS_FONTS_TITLE"), UIStyle.SIZE_SECTION, UIStyle.COLOR_HIGHLIGHT)
	_paragraph(tr("CREDITS_FONTS"), UIStyle.SIZE_DETAIL)
	for path in FONT_LICENSES:
		_paragraph(FileAccess.get_file_as_string(path).strip_edges(), UIStyle.SIZE_DETAIL)
	_paragraph(tr("CREDITS_GODOT_TITLE"), UIStyle.SIZE_SECTION, UIStyle.COLOR_HIGHLIGHT)
	_paragraph(Engine.get_license_text(), UIStyle.SIZE_DETAIL)
	_paragraph(tr("CREDITS_THIRD_PARTY_TITLE"), UIStyle.SIZE_SECTION, UIStyle.COLOR_HIGHLIGHT)
	var info := Engine.get_copyright_info()
	var lines: PackedStringArray = []
	for component: Dictionary in info:
		var parts: PackedStringArray = []
		for p: Dictionary in component.get("parts", []):
			parts.append("%s (%s)" % [", ".join(PackedStringArray(p.get("copyright", []))), p.get("license", "")])
		lines.append("%s: %s" % [component.get("name", ""), "; ".join(parts)])
	_paragraph("\n".join(lines), UIStyle.SIZE_DETAIL)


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
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
