class_name CityMapMenu
extends GameMenu
## Mapa de la ciudad (tecla Tab o desde el resumen): lotes y locales en venta, con su
## ficha (tamaño, precio, estado, clientes estimados, requisitos) y botón Comprar.

const MAP_SIZE := Vector2(760, 520)

var selected_id := ""

var _map: CityMapView
var _card_title: Label
var _card_body: Label
var _buy: Button
var _message: Label


func _init() -> void:
	panel_width = 1300.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("MAP_TITLE", UIStyle.SIZE_SUBTITLE))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	column.add_child(row)
	_map = CityMapView.new()
	_map.custom_minimum_size = MAP_SIZE
	row.add_child(_map)
	var card := VBoxContainer.new()
	card.custom_minimum_size.x = 440
	card.add_theme_constant_override("separation", 10)
	row.add_child(card)
	_card_title = make_label("", 0, false)
	_card_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	_card_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(_card_title)
	_card_body = make_label("", 0, false)
	_card_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_body.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	card.add_child(_card_body)
	_buy = UIStyle.make_button("")
	_buy.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_buy.pressed.connect(_on_buy)
	card.add_child(_buy)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(_message)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)
	_first_focus = close_button


func open() -> void:
	_message.text = ""
	if selected_id == "" and not GameState.locals.is_empty():
		selected_id = GameState.locals[0].id
	super.open()


func close() -> void:
	super.close()
	# Si el resumen del día está abierto debajo, se actualiza (por si se compró un local).
	for m in get_tree().get_nodes_in_group(GROUP):
		if m is DaySummary and (m as Control).visible:
			(m as DaySummary)._refresh_plan()


func refresh() -> void:
	for child in _map.get_children():
		child.queue_free()
	_map.selected_rect = Rect2()
	for i in GameState.locals.size():
		var l := GameState.locals[i]
		var pin := Button.new()
		pin.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		pin.text = str(i + 1)
		pin.tooltip_text = tr(l.name_key)
		var pin_size := 56.0 if l.id == selected_id else 44.0
		pin.custom_minimum_size = Vector2(pin_size, pin_size)
		pin.position = l.map_position * MAP_SIZE - Vector2(pin_size, pin_size) * 0.5
		# El elegido conserva el color de su estado y se marca con un anillo (revisión del Paso 8, ronda 2: el
		# dorado de antes casi no se distinguía del naranja de "todavía no", con daltonismo y sin él).
		pin.modulate = _pin_color(l.id)
		if l.id == selected_id:
			_map.selected_rect = Rect2(pin.position, pin.custom_minimum_size)
		pin.pressed.connect(select.bind(l.id))
		_map.add_child(pin)
	_map.queue_redraw()
	_update_card()


func _pin_color(id: String) -> Color:
	var p := GameState.get_property(id)
	if p.owned:
		# Con colores para daltonismo el verde de "se puede comprar" pasa a azul: lo suyo va en blanco.
		return Color(0.95, 0.95, 0.95) if UIStyle.colorblind() else Color(0.4, 0.7, 1.0)
	if p.sold:
		return Color(0.6, 0.6, 0.6)
	return UIStyle.good(Color(0.4, 1.0, 0.5)) if GameState.local_purchase_problem(id) in ["", "NOT_ENOUGH_MONEY"] \
		else UIStyle.bad(Color(1.0, 0.75, 0.4))


func select(id: String) -> void:
	selected_id = id
	_message.text = ""
	refresh()


func _update_card() -> void:
	var l := GameState.get_local(selected_id)
	if l == null:
		return
	var p := GameState.get_property(l.id)
	_card_title.text = tr(l.name_key)
	var status := tr("MAP_STATUS_OWNED") if p.owned else (tr("MAP_STATUS_SOLD") if p.sold else tr("MAP_STATUS_FOR_SALE"))
	var condition := tr("MAP_CONDITION_READY") if l.condition == "ready" else tr("MAP_CONDITION_ABANDONED")
	var lines: PackedStringArray = [
		tr(l.description_key), "",
		tr("MAP_ZONE") % tr(GameState.get_zone(l.zone_id).name_key),
		tr("MAP_STATE") % [status, condition],
		tr("MAP_SIZE") % l.size_m2,
		tr("LOCAL_PRICE") % GameState.format_money(l.price) + "    " + tr("LOCAL_YOUR_MONEY") % GameState.format_money(GameState.money),
		tr("LOCAL_SALE_VALUE" if l.condition == "ready" else "LOCAL_VALUE") % GameState.format_money(GameState.sale_value(l.id)),
		tr("MAP_CUSTOMERS") % GameState.estimated_customers_per_hour(l.id),
		tr("LOCAL_REQUIRES") % l.required_reputation,
	]
	if l.requires_zone_permit != "":
		lines.append(tr("MAP_REQUIRES_PERMIT") % tr(GameState.get_zone(l.requires_zone_permit).name_key))
	if l.requires_completed_local != "":
		lines.append(tr("MAP_REQUIRES_LOCAL") % tr(GameState.get_local(l.requires_completed_local).name_key))
	if p.owned:
		var r := GameState.shop_readiness(l.id)
		lines.append("")
		lines.append(tr("MAP_SHOP_READY") if r.ready else tr("MAP_SHOP_NOT_READY"))
	_card_body.text = "\n".join(lines)
	var problem := GameState.local_purchase_problem(l.id)
	_buy.visible = not p.owned and not p.sold
	_buy.text = tr("LOCAL_BUY") % GameState.format_money(l.price)
	_buy.disabled = problem != ""
	if problem == "DEMO_LOCKED":
		_message.text = tr("DEMO_LOCKED")
	elif problem in ["LOCAL_NEEDS_REPUTATION"]:
		_message.text = tr("LOCAL_NEEDS_REPUTATION") % l.required_reputation
	elif problem == "LOCAL_NEEDS_ZONE":
		_message.text = tr("TOOL_NEEDS_ZONE") % tr(GameState.get_zone(l.requires_zone_permit).name_key)
	elif problem == "LOCAL_NEEDS_FIRST_LOCAL":
		_message.text = tr("LOCAL_NEEDS_FIRST_LOCAL") % tr(GameState.get_local(l.requires_completed_local).name_key)
	elif problem == "NOT_ENOUGH_MONEY" and _message.text == "":
		_message.text = tr("NOT_ENOUGH_MONEY")


func _on_buy() -> void:
	if GameState.buy_local(selected_id):
		_message.text = tr("MAP_BOUGHT")
	refresh()
