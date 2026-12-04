class_name LedgerPage
extends Control
## Libro de cuentas (desde la pausa): la ganancia de los últimos días en una gráfica,
## los totales de la semana y la lista día por día (ingresos, gastos y clientes).

signal closed

## Días que muestra la gráfica.
const CHART_DAYS := 14

var chart: ProfitChart
var summary_label: Label
var _body: VBoxContainer
var _scroll: ScrollContainer
var _back: Button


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
	column.add_child(UIStyle.make_title("LEDGER_TITLE", 34))
	summary_label = Label.new()
	summary_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.custom_minimum_size.x = 1040
	summary_label.add_theme_font_size_override("font_size", 20)
	column.add_child(summary_label)
	chart = ProfitChart.new()
	chart.custom_minimum_size = Vector2(1040, 200)
	column.add_child(chart)
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(1040, 300)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 4)
	_scroll.add_child(_body)
	_back = UIStyle.make_button("MENU_BACK")
	_back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_back.pressed.connect(func() -> void: closed.emit())
	column.add_child(_back)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh()
			_scroll.scroll_vertical = 0
			_back.grab_focus.call_deferred())


func refresh() -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	var history := GameState.history
	if history.is_empty():
		summary_label.text = tr("LEDGER_EMPTY")
		chart.set_data([] as Array[float], [] as Array[String])
		return
	var week := history.slice(-7)
	var week_profit := 0.0
	for e: Dictionary in week:
		week_profit += float(e.get("profit", 0.0))
	var best: Dictionary = history[0]
	var total := 0.0
	for e: Dictionary in history:
		total += float(e.get("profit", 0.0))
		if float(e.get("profit", 0.0)) > float(best.get("profit", 0.0)):
			best = e
	summary_label.text = "%s\n%s    %s" % [
		tr("LEDGER_WEEK") % [week.size(), _money(week_profit), _money(week_profit / float(week.size()))],
		tr("LEDGER_BEST") % [int(best.get("day", 0)), _money(float(best.get("profit", 0.0)))],
		tr("LEDGER_TOTAL") % [history.size(), _money(total)],
	]
	var values: Array[float] = []
	var labels: Array[String] = []
	for e: Dictionary in history.slice(-CHART_DAYS):
		values.append(float(e.get("profit", 0.0)))
		labels.append(tr("LEDGER_DAY_SHORT") % int(e.get("day", 0)))
	chart.set_data(values, labels)
	for i in range(history.size() - 1, -1, -1):
		_add_row(history[i])


func _add_row(e: Dictionary) -> void:
	var profit := float(e.get("profit", 0.0))
	var title := Label.new()
	title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	title.text = tr("LEDGER_ROW_TITLE") % [int(e.get("day", 0)), tr(GameState.WEEKDAY_KEYS[clampi(int(e.get("weekday", 0)), 0, 6)]),
		GameState.history_place_name(e)]
	title.add_theme_font_size_override("font_size", 20)
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	_body.add_child(title)
	var detail := Label.new()
	detail.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	detail.text = tr("LEDGER_ROW_DETAIL") % [_money(float(e.get("income", 0.0))), _money(float(e.get("expenses", 0.0))),
		_money(profit), int(e.get("served", 0))]
	detail.add_theme_font_size_override("font_size", 18)
	detail.modulate = ProfitChart.COLOR_GAIN if profit >= 0.0 else ProfitChart.COLOR_LOSS
	# Inversiones y otros ingresos del día (no cuentan como ganancia, pero mueven el dinero).
	var extra: PackedStringArray = []
	if absf(float(e.get("investments", 0.0))) >= 0.005:
		extra.append(tr("LEDGER_ROW_INVESTMENTS") % _money(float(e["investments"])))
	if float(e.get("other_income", 0.0)) >= 0.005:
		extra.append(tr("LEDGER_ROW_OTHER") % _money(float(e["other_income"])))
	if e.has("money"):
		extra.append(tr("LEDGER_ROW_MONEY") % _money(float(e["money"])))
	if not extra.is_empty():
		detail.text += "\n" + " · ".join(extra)
	_body.add_child(detail)


func _money(amount: float) -> String:
	return GameState.format_money(amount)


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, true)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
