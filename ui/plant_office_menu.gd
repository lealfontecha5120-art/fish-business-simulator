class_name PlantOfficeMenu
extends GameMenu
## La oficina de la finca (Fase 13; también con Tab): cómo va cada línea hoy, los camiones, la misión de ahora y
## las pescaderías que quedaron en Colombia con su remesa de cada noche. Una pescadería se puede vender desde aquí
## (con una pregunta antes): paga lo de siempre y su remesa termina (D-262).

var _lines: Label
var _mission: Label
var _shops: VBoxContainer
var _message: Label
var _confirm_id := ""


func _init() -> void:
	panel_width = 980.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("OFFICE_TITLE", UIStyle.SIZE_SUBTITLE))
	var lines_title := make_label("OFFICE_LINES")
	lines_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	lines_title.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(lines_title)
	_lines = make_label("", 0, false)
	_lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_lines)
	_mission = make_label("", 0, false)
	_mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mission.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	_mission.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_mission)
	var shops_title := make_label("OFFICE_SHOPS")
	shops_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	shops_title.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(shops_title)
	_shops = VBoxContainer.new()
	_shops.add_theme_constant_override("separation", 6)
	column.add_child(_shops)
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


func open() -> void:
	_message.text = ""
	_confirm_id = ""
	super.open()


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	var rows: PackedStringArray = []
	for li in p.lines.size():
		var data: LineData = p.lines[li].data
		var line_name := tr("SIGN_LINE") % [li + 1, tr(data.name_key)]
		if p.lines[li].open:
			rows.append(tr("OFFICE_LINE_ROW") % [line_name, p.lines[li].today_boxes, GameState.format_money(p.box_profit(li)),
				p.operators_in(li)])
		else:
			rows.append(tr("OFFICE_LINE_CLOSED") % [line_name, GameState.format_money(data.door_cost())])
	rows.append(tr("OFFICE_TRUCKS") % ["%.1f×" % p.truck_speed(), p.balance.truck_capacity])
	_lines.text = "\n".join(rows)
	var mission := GameState.next_mission()
	_mission.text = DaySummary.mission_line(mission) if mission else ""
	_mission.visible = mission != null
	for child in _shops.get_children():
		_shops.remove_child(child)
		child.queue_free()
	var shops: Dictionary = GameState.company.get("shops", {})
	if shops.is_empty():
		_shops.add_child(make_label(tr("OFFICE_NO_SHOPS"), 0, false))
		return
	for id: String in shops:
		var l := GameState.get_local(id)
		if l == null:
			continue
		var shop_name := tr(l.renovated_name_key if l.renovated_name_key != "" else l.name_key)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var info := make_label(tr("OFFICE_SHOP_ROW") % [shop_name, GameState.format_money(float(shops[id]))], 0, false)
		info.size_flags_horizontal = SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var value := GameState.sale_value(id)
		var b := make_small_button("")
		b.name = "Sell_" + id
		b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		b.custom_minimum_size.x = 280
		if _confirm_id == id:
			info.text = tr("OFFICE_SELL_CONFIRM") % [shop_name, GameState.format_money(value)]
			b.text = tr("OFFICE_SELL_YES")
			b.pressed.connect(_on_sell.bind(id, shop_name))
			var no := make_small_button("MENU_BACK")
			no.name = "Keep_" + id
			no.pressed.connect(func() -> void:
				_confirm_id = ""
				refresh())
			row.add_child(b)
			row.add_child(no)
			b.grab_focus.call_deferred()
		else:
			b.text = tr("OFFICE_SELL") % GameState.format_money(value)
			b.pressed.connect(func() -> void:
				_confirm_id = id
				refresh())
			row.add_child(b)
		_shops.add_child(row)


func _on_sell(id: String, shop_name: String) -> void:
	var value := GameState.sell_remote_shop(id)
	_confirm_id = ""
	if value > 0.0:
		Audio.play("register", -3.0)
		_message.text = tr("OFFICE_SOLD") % [shop_name, GameState.format_money(value)]
	refresh()
	focus_first.call_deferred()
