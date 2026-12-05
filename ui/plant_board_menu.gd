class_name PlantBoardMenu
extends GameMenu
## El tablero de una línea de la planta (Fase 13): contratar un operario para cada estación y comprar las mejoras
## de la línea y de toda la planta. Cada mejora dice "antes → después", su precio en dólares y "se paga con N
## cajas" (D-269). Si alcanza la plata, el botón va en verde y con un visto bueno (no solo el color, D-271).

var line := 0
var _title: Label
var _today: Label
var _scroll: ScrollContainer
var _body: VBoxContainer
var _message: Label


func _init() -> void:
	panel_width = 1040.0


func open_for(li: int) -> void:
	line = li
	_message.text = ""
	open()


func _build(column: VBoxContainer) -> void:
	_title = UIStyle.make_title("", UIStyle.SIZE_SUBTITLE)
	_title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_title)
	_today = make_label("", 0, false)
	_today.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	_today.modulate = UIStyle.COLOR_HIGHLIGHT
	_today.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_today)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	column.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 6)
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_scroll.add_child(_body)
	_message = make_label("", 0, false)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.name = "Close"
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)
	_first_focus = close_button


## Nombre de una mejora de la línea (la de la máquina tiene el suyo: "Selladora más rápida").
static func upgrade_name(li: int, kind: String) -> String:
	match kind:
		"value":
			return TranslationServer.translate("UPG_VALUE")
		"operators":
			return TranslationServer.translate("UPG_OPERATORS")
		"machine":
			return TranslationServer.translate(GameState.lines_data[li].machine_upgrade_key)
		"cold":
			return TranslationServer.translate("UPG_COLD")
	return kind


## "antes → después" de una mejora (dólares por caja, velocidad o cajas del cuarto frío).
static func before_after(li: int, kind: String) -> String:
	var p := GameState.plant
	var lvl := p.level(li, kind)
	var now := p.upgrade_stat(li, kind, lvl)
	var next := p.upgrade_stat(li, kind, lvl + 1)
	return "%s → %s" % [_stat_text(kind, now), _stat_text(kind, next)]


static func _stat_text(kind: String, value: float) -> String:
	match kind:
		"value":
			return TranslationServer.translate("BOARD_PER_BOX") % GameState.format_money(value)
		"cold":
			return TranslationServer.translate("BOARD_CAPACITY") % int(value)
	return "%.1f×" % value


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	var data: LineData = p.lines[line].data
	_title.text = tr("BOARD_TITLE") % [line + 1, tr(data.name_key)]
	_today.text = tr("BOARD_TODAY") % [p.lines[line].today_boxes, GameState.format_money(p.lines[line].today_sales),
		GameState.format_money(p.box_profit(line))]
	if p.stage >= 2 and absf(p.market_mult(line) - 1.0) > 0.001:
		_today.text += "   ·   " + tr("BOARD_MARKET") % (tr("FMT_PERCENT_SIGNED") % roundi((p.market_mult(line) - 1.0) * 100.0))
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	var buttons: Array[Button] = []
	_section(tr("BOARD_OPERATORS") % GameState.format_money(GameState.plant_balance.wage_boxes * data.base_profit))
	for si in data.station_count():
		buttons.append(_operator_row(si))
	_section(tr("BOARD_UPGRADES"))
	for kind in Plant.UPGRADES:
		buttons.append(_upgrade_row(kind))
	_section(tr("BOARD_PLANT"))
	buttons.append(_trucks_row())
	# Arriba y abajo recorren los botones de la lista; izquierda y derecha no la dejan.
	_order.clear()
	for b in buttons:
		if b != null:
			b.focus_neighbor_left = NodePath(".")
			b.focus_neighbor_right = NodePath(".")
			_order.append(b.name)
	var first := _first_enabled(0)
	_first_focus = first if first else (_column.find_child("Close", true, false) as Control)
	_fit_scroll.call_deferred()


## Los botones de compra en orden (por su nombre), para dejar el foco en el más cercano después de comprar.
var _order: Array[String] = []


func _first_enabled(from: int) -> Button:
	for i in range(from, _order.size()):
		var b := _body.find_child(_order[i], true, false) as Button
		if b and not b.disabled and not b.is_queued_for_deletion():
			return b
	for i in range(mini(from, _order.size()) - 1, -1, -1):
		var b := _body.find_child(_order[i], true, false) as Button
		if b and not b.disabled and not b.is_queued_for_deletion():
			return b
	return null


func _section(text: String) -> void:
	var title := make_label(text, 0, false)
	title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	_body.add_child(title)


func _row(info_text: String, detail: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	var name_label := make_label(info_text, 0, false)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(name_label)
	if detail != "":
		var d := make_label(detail, 0, false)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		d.modulate = Color(0.82, 0.86, 0.9)
		info.add_child(d)
	row.add_child(info)
	_body.add_child(row)
	return row


func _buy_button(row: HBoxContainer, text: String, affordable: bool, enabled: bool, cost := 0.0) -> Button:
	var b := make_small_button("")
	b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	b.custom_minimum_size.x = 300
	b.text = text  # Sin "✓" delante (jurado de la Fase 21: parecía "ya comprado")
	if enabled and not affordable and cost > 0.0:
		# Además del color, cuánto falta (revisión ronda 1: el candado del plan no estaba).
		b.text = tr("BOARD_MISSING") % [text, GameState.format_money(cost - GameState.money)]
	b.disabled = not enabled or not affordable
	if enabled and affordable:
		b.add_theme_color_override("font_color", UIStyle.good(Color(0.6, 1.0, 0.6)))
	row.add_child(b)
	return b


func _operator_row(si: int) -> Button:
	var p := GameState.plant
	var data: LineData = p.lines[line].data
	var st: Plant.Station = p.lines[line].stations[si]
	var station_name := tr(data.station_keys[si])
	# Fase 22 (jurado de accesibilidad, ronda 1): la que no da abasto también se dice aquí, en texto de menú (el letrero
	# 3D de la estación se ve chico desde lejos).
	if p.slow_station(line) == si:
		station_name += " · " + tr("SIGN_SLOW")
	if st.machine:
		_row(station_name, tr("BOARD_MACHINE_ALONE"))
		return null
	if st.operator:
		var row := _row(station_name, tr("BOARD_HIRED"))
		var done := make_label("✓", 300, false)
		done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done.modulate = UIStyle.good(Color(0.6, 1.0, 0.6))
		row.add_child(done)
		return null
	var problem := p.hire_problem(line, si)
	var cost := p.hire_cost(line)
	var row := _row(station_name, tr(problem) if problem != "" else tr("SIGN_NO_OPERATOR"))
	var b := _buy_button(row, tr("BOARD_HIRE") % GameState.format_money(cost), GameState.can_afford(cost), problem == "", cost)
	b.name = "Hire%d" % si
	b.pressed.connect(_on_hire.bind(si))
	return b


func _upgrade_row(kind: String) -> Button:
	var p := GameState.plant
	var name_text := upgrade_name(line, kind)
	if p.is_maxed(line, kind):
		var row := _row(name_text, _stat_text(kind, p.upgrade_stat(line, kind, p.level(line, kind))))
		var top := make_label(tr("BOARD_MAXED"), 300, false)
		top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(top)
		return null
	var cost := p.upgrade_cost(line, kind)
	var boxes := ceili(cost / maxf(p.box_profit(line), 0.01))
	var row := _row(name_text, "%s   ·   %s" % [before_after(line, kind), tr("BOARD_PAYS_WITH") % boxes])
	var b := _buy_button(row, tr("BOARD_BUY") % GameState.format_money(cost), GameState.can_afford(cost), true, cost)
	b.name = "Upgrade_" + kind
	b.pressed.connect(_on_upgrade.bind(kind))
	return b


func _trucks_row() -> Button:
	var p := GameState.plant
	if p.trucks_maxed():
		var row := _row(tr("UPG_TRUCKS"), "%.1f×" % p.truck_speed())
		row.add_child(make_label(tr("BOARD_MAXED"), 300, false))
		return null
	var cost := p.trucks_cost()
	var boxes := ceili(cost / maxf(p.box_profit(0), 0.01))
	var now_trip := roundi(p.balance.truck_trip_seconds / p.truck_speed())
	var next_trip := roundi(p.balance.truck_trip_seconds / p.truck_speed(p.truck_level + 1))
	var detail := "%.1f× → %.1f× (%s → %s)   ·   %s" % [p.truck_speed(), p.truck_speed(p.truck_level + 1),
		tr("BOARD_TRIP") % now_trip, tr("BOARD_TRIP") % next_trip, tr("BOARD_PAYS_WITH") % boxes]
	var row := _row(tr("UPG_TRUCKS"), detail)
	var b := _buy_button(row, tr("BOARD_BUY") % GameState.format_money(cost), GameState.can_afford(cost), true, cost)
	b.name = "Upgrade_trucks"
	b.pressed.connect(_on_trucks)
	return b


## El cuerpo se desplaza si no cabe (la Steam Deck con el texto grande): se ve todo lo que cabe y la lista sigue
## al foco.
func _fit_scroll() -> void:
	if _scroll == null or not is_inside_tree():
		return
	var content := _body.get_combined_minimum_size().y
	var view_h := get_viewport_rect().size.y
	var outside := 0.0
	for child in _column.get_children():
		if child != _scroll and child is Control and (child as Control).visible:
			outside += (child as Control).get_combined_minimum_size().y + 12.0
	var available := maxf(view_h - outside - 120.0, 160.0)
	_scroll.custom_minimum_size.y = minf(content, available)
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if content > available else ScrollContainer.SCROLL_MODE_DISABLED


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, false)


## Después de comprar: el mismo botón si se puede seguir usando; si no, el siguiente que sí (o el anterior). El foco
## se pide en el cuadro siguiente y solo si el botón sigue ahí (revisión ronda 1: pedirlo a uno que se rehízo daba
## error).
func _keep_focus(button_name: String, old_index := -1) -> void:
	var index := _order.find(button_name)
	# El botón ya no está (se contrató: la fila queda sin botón): el siguiente es el que ocupa su lugar ahora.
	if index < 0:
		index = old_index
	var b := _first_enabled(clampi(index, 0, maxi(_order.size() - 1, 0)))
	var target: Control = b if b else (_column.find_child("Close", true, false) as Control)
	(func() -> void:
		if is_instance_valid(target) and target.is_inside_tree() and target.is_visible_in_tree():
			target.grab_focus()).call_deferred()


func _on_hire(si: int) -> void:
	var old_index := _order.find("Hire%d" % si)
	if GameState.hire_operator(line, si):
		Audio.play("coins", -4.0)
		_message.text = tr("PLANT_HIRED") % tr(GameState.plant.lines[line].data.station_keys[si])
	refresh()
	_keep_focus("Hire%d" % si, old_index)


func _on_upgrade(kind: String) -> void:
	# Revisión ronda 3: al comprar el último nivel el botón se va; el foco pasa al que quedó en su lugar.
	var old_index := _order.find("Upgrade_" + kind)
	if GameState.buy_plant_upgrade(line, kind):
		Audio.play("coins", -4.0)
		_message.text = "%s: %s" % [upgrade_name(line, kind), _stat_text(kind, GameState.plant.upgrade_stat(line, kind, GameState.plant.level(line, kind)))]
	refresh()
	_keep_focus("Upgrade_" + kind, old_index)


func _on_trucks() -> void:
	var old_index := _order.find("Upgrade_trucks")
	if GameState.buy_trucks():
		Audio.play("coins", -4.0)
		_message.text = "%s: %.1f×" % [tr("UPG_TRUCKS"), GameState.plant.truck_speed()]
	refresh()
	_keep_focus("Upgrade_trucks", old_index)
