class_name SellCompanyMenu
extends GameMenu
## Vender la empresa a los socios (Fase 15, D-274): se abre desde el resumen de la noche con el complejo comprado.
## Dice qué se pierde (la finca vuelve a empezar: el galpón con la línea de la caballa) y qué se queda (logros,
## récords, libro de cuentas, libreta y pescaderías de Colombia), cuántos socios tendría y qué ganan. Vender pide
## confirmar (no se puede deshacer) y abre con el foco en Volver.

## Se pide guardar la partida después de vender (lo pone el resumen: es el guardado de la noche).
var save_now: Callable
var _text: Label
var _partners: Label
var _how: Label
var _message: Label
var _sell: Button
var _armed := false


func _init() -> void:
	panel_width = 860.0
	focus_delay = 0.6


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("SELL_TITLE", UIStyle.SIZE_SUBTITLE))
	for i in 3:
		var l := make_label("", 0, false)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 760
		if i == 2:
			l.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		column.add_child(l)
		match i:
			0:
				_text = l
			1:
				_partners = l
			_:
				_how = l
	_message = make_label("", 0, false)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	_sell = UIStyle.make_button("")
	_sell.name = "Sell"
	_sell.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_sell.pressed.connect(_on_sell)
	row.add_child(_sell)
	var back := UIStyle.make_button("MENU_BACK")
	back.name = "Back"
	back.pressed.connect(close)
	row.add_child(back)
	_first_focus = back


func open() -> void:
	_armed = false
	_armed_at = -100000
	super.open()


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	var bal := GameState.plant_balance
	var after := GameState.partners_if_sold()
	_text.text = tr("SELL_TEXT") % GameState.format_money(bal.restart_money)
	_partners.text = tr("SELL_PARTNERS") % [after, p.partners, roundi(bal.partner_bonus * 100.0)]
	_how.text = tr("SELL_HOW") % bal.partner_first_gift
	_sell.text = (tr("SELL_SURE") if _armed else tr("SELL_BUY")) % after
	var problem := GameState.sell_company_problem()
	# Recién preguntado "¿Está seguro?", el botón queda apagado un momento (un doble clic no vende).
	_sell.disabled = problem != "" or not confirm_ready()
	if problem != "":
		_message.text = tr(problem)
	elif _armed:
		_message.text = tr("SELL_CONFIRM")
	elif after <= p.partners:
		_message.text = tr("SELL_NO_GAIN")
	else:
		_message.text = ""
	_first_focus = find_child("Back", true, false) as Control


func _on_sell() -> void:
	# El primer clic pregunta; el segundo vende, pero no enseguida (revisión ronda 1: un doble clic vendía).
	if not _armed:
		_armed = true
		arm_confirm()
		refresh()
		_sell.grab_focus.call_deferred()
		return
	if not confirm_ready():
		return
	if GameState.sell_company() < 0:
		refresh()
		return
	Audio.play("fanfare", -3.0)
	if save_now.is_valid():
		save_now.call()
	close()
	for m in get_tree().get_nodes_in_group(GROUP):
		if m is DaySummary and (m as Control).visible:
			(m as DaySummary)._refresh_plan()
