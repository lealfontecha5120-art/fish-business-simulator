class_name GameMenu
extends Control
## Base de los menús que se abren durante el juego (mayorista, precios, resumen).
## Al abrirse pausa el juego y muestra el ratón; Esc lo cierra.

signal closed

## Si es false, Esc no lo cierra (por ejemplo, el resumen del día).
var closable := true
## Ancho mínimo del panel; nunca pasa del ancho visible (pantallas pequeñas o texto grande, como en la
## Steam Deck al 120 %: ahí el contenido se acomoda en vez de salirse por los lados).
var panel_width := 900.0
## Espacio libre a cada lado del panel cuando no cabe a lo ancho.
const SCREEN_MARGIN := 24.0

var _column: VBoxContainer
var _first_focus: Control
## Segundos antes de dar el foco al abrir (el resumen del día aparece solo, mientras el
## jugador puede estar pulsando A o Espacio para saltar).
var focus_delay := 0.0
## Hasta cuándo (Time.get_ticks_msec) se ignoran aceptar y las flechas, después de abrir.
var _focus_blocked_until := 0
## Revisión ronda 1 de la Fase 15: después del "¿Está seguro?" de algo que no se deshace (vender la empresa, comprar la
## finca), el botón de confirmar queda apagado un momento: un doble clic, A-A o Enter-Enter no lo confirma sin querer.
const CONFIRM_DELAY := 0.8
var _armed_at := -100000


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


func _fit_width() -> void:
	var panel := _column.get_parent() as Control
	if panel:
		panel.custom_minimum_size.x = minf(panel_width, get_viewport_rect().size.x - 2.0 * SCREEN_MARGIN)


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
	# Después de refresh: un menú puede pedir otro ancho según lo que muestra (el tablero del local).
	_fit_width()
	_animate_in()
	if focus_delay > 0.0:
		var owner := get_viewport().gui_get_focus_owner()
		if owner:
			owner.release_focus()
		_focus_blocked_until = Time.get_ticks_msec() + int(focus_delay * 1000.0)
		get_tree().create_timer(focus_delay, true).timeout.connect(_on_focus_delay_done)
	else:
		focus_first.call_deferred()


## Entrada del menú (Paso 7): un fundido corto y el panel que crece un poco. Solo dibujo: el
## menú ya está abierto y responde desde el primer cuadro.
func _animate_in() -> void:
	if DisplayServer.get_name() == "headless" or _column == null:
		return
	var panel := _column.get_parent() as Control
	if panel == null:
		return
	modulate.a = 0.0
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, 0.14)
	# Con "Reducir movimiento y destellos" el menú solo aparece, sin el pequeño rebote.
	if UIStyle.reduce_motion():
		return
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.96, 0.96)
	t.tween_property(panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close() -> void:
	if not visible:
		return
	visible = false
	# Si queda otro menú abierto debajo (por ejemplo, el resumen), el juego sigue en pausa
	# y ese menú recupera el foco (para seguir con teclado o mando).
	var below := _top_other_menu()
	if below == null:
		get_tree().paused = false
		if DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		below.focus_first.call_deferred()
	closed.emit()


func _on_focus_delay_done() -> void:
	# El lugar pudo cambiar mientras esperaba (el temporizador vence fuera de la escena): no hay a quién darle el foco.
	if not is_inside_tree():
		return
	# Si mientras tanto se abrió otro menú encima (por ejemplo, el mapa), el foco es de ese.
	var top := _top_other_menu()
	if top and top.is_greater_than(self):
		return
	focus_first()


## El menú visible que queda más arriba, sin contar este (o null).
func _top_other_menu() -> GameMenu:
	var top: GameMenu = null
	for m in get_tree().get_nodes_in_group(GROUP):
		if m != self and m is GameMenu and (m as Control).visible and (top == null or m.is_greater_than(top)):
			top = m
	return top


## Da el foco al primer botón del menú (si el de siempre ya no existe, al primero que haya).
func focus_first() -> void:
	if not visible or not is_inside_tree():
		return
	if _first_focus and is_instance_valid(_first_focus) and _first_focus.is_visible_in_tree() \
			and not _first_focus.is_queued_for_deletion():
		_first_focus.grab_focus()
		return
	var c := UIStyle.first_focusable(self)
	if c:
		c.grab_focus()


## Empieza la pausa de la confirmación (ver CONFIRM_DELAY); al terminar, el menú se vuelve a dibujar con el botón activo.
func arm_confirm() -> void:
	_armed_at = Time.get_ticks_msec()
	# En tiempo real (como confirm_ready): la velocidad del motor no la acorta.
	get_tree().create_timer(CONFIRM_DELAY, true, false, true).timeout.connect(_on_confirm_delay_done)


## ¿Ya pasó la pausa de la confirmación?
func confirm_ready() -> bool:
	return Time.get_ticks_msec() - _armed_at >= int(CONFIRM_DELAY * 1000.0)


func _on_confirm_delay_done() -> void:
	if not visible or not is_inside_tree():
		return
	# El temporizador puede vencer un instante antes que el reloj de confirm_ready: se vuelve a mirar enseguida.
	if not confirm_ready():
		get_tree().create_timer(0.05, true, false, true).timeout.connect(_on_confirm_delay_done)
		return
	refresh()


const NAV_ACTIONS: Array[StringName] = [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next",
	&"ui_focus_prev", &"ui_accept"]


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if closable:
			close()
		get_viewport().set_input_as_handled()
		return
	# Recién abierto (el resumen del día): aceptar y las flechas no hacen nada un momento,
	# así un salto con A o Espacio no pasa el día.
	if Time.get_ticks_msec() < _focus_blocked_until:
		for action in NAV_ACTIONS:
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				return
	# Si ningún botón tiene el foco (por ejemplo, se rehízo una lista), la primera flecha
	# o botón del mando lo devuelve al menú de más arriba (los menús de encima reciben esto primero).
	if get_viewport().gui_get_focus_owner() == null:
		for action in NAV_ACTIONS:
			if event.is_action_pressed(action):
				focus_first()
				get_viewport().set_input_as_handled()
				return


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
