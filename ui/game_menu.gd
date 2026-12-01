class_name GameMenu
extends Control
## Base de los menús que se abren durante el juego (mayorista, precios, resumen).
## Al abrirse pausa el juego y muestra el ratón; Esc lo cierra.

signal closed

## Si es false, Esc no lo cierra (por ejemplo, el resumen del día).
var closable := true
var panel_width := 900.0

var _column: VBoxContainer
var _first_focus: Control


const GROUP := "game_menu"


func _ready() -> void:
	add_to_group(GROUP)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	_column = UIStyle.make_centered_panel(self, panel_width)
	_build(_column)
	visible = false


## Las subclases arman su contenido aquí.
func _build(_column_node: VBoxContainer) -> void:
	pass


## Las subclases actualizan sus datos aquí (se llama al abrir).
func refresh() -> void:
	pass


func open() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	refresh()
	if _first_focus:
		_first_focus.grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	# Si queda otro menú abierto debajo (por ejemplo, el resumen), el juego sigue en pausa.
	if not _another_menu_open():
		get_tree().paused = false
		if DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


func _another_menu_open() -> bool:
	for m in get_tree().get_nodes_in_group(GROUP):
		if m != self and (m as Control).visible:
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if closable:
			close()
		get_viewport().set_input_as_handled()


func make_label(text: String, min_width := 0.0, translate := true) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size.x = min_width
	if not translate:
		l.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	return l


func make_small_button(text_key: String) -> Button:
	var b := Button.new()
	b.text = text_key
	b.custom_minimum_size = Vector2(130, 44)
	return b
