class_name HowToPlay
extends Control
## Página "Cómo jugar" (desde la pausa): controles y explicación de cada parte del juego.

signal closed

var _scroll: ScrollContainer
var _back: Button
## Etiqueta de cada sección → clave del texto (se rellena con las teclas actuales al abrir).
var _texts := {}
## Fase 21 (P-56): el título de cada sección, para abrir la página en la de lo que se está haciendo.
var _titles := {}

const SECTIONS: Array[String] = ["HOWTO_FIRST_DAY", "HOWTO_CONTROLS", "HOWTO_STREET", "HOWTO_CUSTOMERS", "HOWTO_MONEY", "HOWTO_GROWTH",
	"HOWTO_LOCAL", "HOWTO_BUILD", "HOWTO_SHOP", "HOWTO_STAFF", "HOWTO_HOME", "HOWTO_ZONES", "HOWTO_FINCA", "HOWTO_COMPANY",
	"HOWTO_FINAL", "HOWTO_GOALS", "HOWTO_WORDS"]
## Las del segundo acto: la demo no las muestra (en la demo no se ofrece la finca; revisión ronda 1 de la Fase 16).
const ACT_2_SECTIONS: Array[String] = ["HOWTO_FINCA", "HOWTO_COMPANY", "HOWTO_FINAL"]


## Las secciones que se muestran (sin las del segundo acto en la demo).
static func sections() -> Array[String]:
	var out: Array[String] = []
	for key in SECTIONS:
		if not (GameState.is_demo() and key in ACT_2_SECTIONS):
			out.append(key)
	return out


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
	column.add_child(UIStyle.make_title("HOWTO_TITLE", UIStyle.SIZE_SUBTITLE))
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(1040, 640)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	_scroll.add_child(body)
	for key in sections():
		var title := Label.new()
		title.text = key + "_TITLE"
		title.modulate = UIStyle.COLOR_HIGHLIGHT
		title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
		body.add_child(title)
		_titles[key] = title
		var text := Label.new()
		text.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		_texts[text] = key
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 1000
		text.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		body.add_child(text)
	_back = UIStyle.make_button("MENU_BACK")
	_back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_back.pressed.connect(func() -> void: closed.emit())
	column.add_child(_back)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh()
			_scroll_to.call_deferred(current_section()))
	refresh()


## La sección de lo que se está haciendo ahora (P-56: la página es larga; antes siempre abría arriba).
static func current_section() -> String:
	if GameState.is_plant():
		return "HOWTO_COMPANY"
	match GameState.activity_mode:
		"renovate":
			return "HOWTO_LOCAL"
		"shop":
			return "HOWTO_SHOP"
		"home":
			return "HOWTO_HOME"
	return "HOWTO_FIRST_DAY" if GameState.day <= 2 else "HOWTO_STREET"


func _scroll_to(key: String) -> void:
	if _titles.has(key) and is_inside_tree():
		await get_tree().process_frame
		_scroll.scroll_vertical = int((_titles[key] as Control).position.y)


## Los textos con las teclas actuales (si el jugador las cambió) y el idioma actual.
func refresh() -> void:
	for label: Label in _texts:
		# Esta página explica el teclado y el mando: las teclas se muestran siempre.
		label.text = Settings.key_text(tr(UIStyle.color_key(_texts[label])), true)
	if visible and is_inside_tree():
		UIStyle.focus_later(_back)


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, true)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
