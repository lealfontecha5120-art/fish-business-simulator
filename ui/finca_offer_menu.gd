class_name FincaOfferMenu
extends GameMenu
## La finca en Noruega (Fase 13, D-261 a D-263): se ofrece en el resumen de la noche cuando la pescadería está
## abierta y el permiso de Noruega comprado. Dice qué es, qué se lleva el jugador y qué se queda en Colombia (la
## pescadería con su encargado y su remesa) y que el viaje es de ida. Comprarla es mudarse: desde el día siguiente
## se juega en la finca. La compra se guarda enseguida (con la partida del día que terminó).

## Se pide guardar la partida después de comprar (lo pone la escena: es el guardado de la noche).
var save_now: Callable
var _text: Label
var _stays: Label
var _unfinished: Label
var _buy: Button
var _back: Button
var _message: Label
## Revisión ronda 1: comprar pide confirmar (el viaje es de ida). El primer clic en "Comprar" solo pregunta.
var _armed := false


func _init() -> void:
	panel_width = 860.0
	# Como el resumen: una pausa corta antes de aceptar teclas, para que el mismo "Aceptar" que abrió la ventana no
	# apriete nada adentro.
	focus_delay = 0.6


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("FINCA_TITLE", UIStyle.SIZE_SUBTITLE))
	_text = make_label("FINCA_TEXT")
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 760
	column.add_child(_text)
	var keep := make_label("FINCA_KEEP")
	keep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	keep.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(keep)
	_stays = make_label("", 0, false)
	_stays.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stays.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(_stays)
	_unfinished = make_label("", 0, false)
	_unfinished.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unfinished.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(_unfinished)
	var one_way := make_label("FINCA_ONE_WAY")
	one_way.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	one_way.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	one_way.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(one_way)
	_message = make_label("", 0, false)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	_buy = UIStyle.make_button("")
	_buy.name = "Buy"
	_buy.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_buy.pressed.connect(_on_buy)
	row.add_child(_buy)
	_back = UIStyle.make_button("MENU_BACK")
	_back.name = "Back"
	_back.pressed.connect(close)
	row.add_child(_back)
	# El foco empieza siempre en Volver (revisión ronda 1: abría en Comprar y dos "Aceptar" la compraban).
	_first_focus = _back


func open() -> void:
	_armed = false
	_armed_at = -100000
	super.open()


func refresh() -> void:
	var remittance := 0.0
	for l in GameState.locals:
		if l.kind == "shop" and GameState.owns_local(l.id) and GameState.get_property(l.id).completed:
			remittance += GameState.shop_remittance(l.id)
	_stays.text = tr("FINCA_STAYS") % GameState.format_money(remittance)
	var unfinished := GameState.unfinished_shops_value()
	_unfinished.text = tr("FINCA_UNFINISHED") % GameState.format_money(unfinished) if unfinished > 0.0 else ""
	_unfinished.visible = unfinished > 0.0
	_buy.text = tr("FINCA_BUY_SURE" if _armed else "FINCA_BUY") % GameState.format_money(GameState.plant_balance.finca_price)
	var problem := GameState.finca_problem()
	# Recién preguntado "¿Está seguro?", el botón queda apagado un momento (un doble clic no compra; ronda 1 de la Fase 15).
	_buy.disabled = problem != "" or not confirm_ready()
	if GameState.is_plant():
		_message.text = tr("FINCA_BOUGHT")
	elif problem != "":
		_message.text = tr(problem)
	elif _armed:
		_message.text = tr("FINCA_CONFIRM_AGAIN")
	else:
		_message.text = ""
	_first_focus = _back


func _on_buy() -> void:
	# El primer clic pregunta; el segundo compra.
	if not _armed:
		_armed = true
		arm_confirm()
		refresh()
		_buy.grab_focus.call_deferred()
		return
	if not confirm_ready():
		return
	if not GameState.buy_finca():
		refresh()
		return
	Audio.play("fanfare", -3.0)
	if save_now.is_valid():
		save_now.call()
	refresh()
	close()


func close() -> void:
	var was_open := visible
	super.close()
	if not was_open:
		return
	# El resumen de la noche, si está abierto debajo: si se acaba de comprar, el plan de mañana es la finca; si no, la
	# elección del jugador no cambia (revisión ronda 3: cerrar sin comprar la devolvía a la pescadería).
	for m in get_tree().get_nodes_in_group(GROUP):
		if m is DaySummary and (m as Control).visible:
			var summary := m as DaySummary
			if GameState.is_plant():
				summary.selected_zone = GameState.default_next_choice()
			summary._refresh_plan()
			# Revisiones rondas 2 y 3: el resumen espera un momento sin foco (el "Aceptar" que cerró esta ventana no
			# aprieta nada) y después el foco vuelve a "Ver la finca", o a "Siguiente día" si ya se compró.
			summary._focus_blocked_until = Time.get_ticks_msec() + int(focus_delay * 1000.0)
			(func() -> void:
				var owner := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
				if owner and summary.is_ancestor_of(owner):
					owner.release_focus()).call_deferred()
			get_tree().create_timer(focus_delay, true).timeout.connect(_focus_summary.bind(summary))


## Después de la pausa corta: el foco vuelve a "Ver la finca" si sigue a la vista; si no (se compró), al botón de
## siempre del resumen ("Siguiente día").
func _focus_summary(summary: DaySummary) -> void:
	if not is_instance_valid(summary) or not summary.is_inside_tree() or not summary.visible:
		return
	var top := summary._top_other_menu()
	if top and top.is_greater_than(summary):
		return  # Se abrió otro menú encima mientras tanto.
	var see := summary.find_child("SeeFinca", true, false) as Control
	if see and not see.is_queued_for_deletion() and see.is_visible_in_tree():
		see.grab_focus()
	else:
		summary.focus_first()
