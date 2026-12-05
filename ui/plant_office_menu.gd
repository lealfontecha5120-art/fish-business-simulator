class_name PlantOfficeMenu
extends GameMenu
## La oficina de la finca (Fase 13; también con Tab): cómo va cada línea hoy, los camiones, la misión de ahora y
## las pescaderías que quedaron en Colombia con su remesa de cada noche. Una pescadería se puede vender desde aquí
## (con una pregunta antes): paga lo de siempre y su remesa termina (D-262).
## Fase 14: la subasta, el pedido y el sello de hoy; la empresa grande (el surtidor con su montacargas, la marca, el
## jefe de planta y el laboratorio); la velocidad del juego; ir a cada línea y la libreta. Todo dentro de una lista
## que se desplaza (en la Steam Deck no cabe de una vez).

var _scroll: ScrollContainer
var _body: VBoxContainer
var _message: Label
var _confirm_id := ""


func _init() -> void:
	panel_width = 1040.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("OFFICE_TITLE", UIStyle.SIZE_SUBTITLE))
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


func open() -> void:
	_message.text = ""
	_confirm_id = ""
	super.open()


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, false)


## Con teclado, Av Pág, Re Pág, Inicio y Fin bajan y suben la oficina larga (revisión ronda 1 de la Fase 15); no con
## otro menú encima, como la libreta (ronda 2).
func _input(event: InputEvent) -> void:
	if not visible:
		return
	var top := _top_other_menu()
	if top and top.is_greater_than(self):
		return
	if UIStyle.scroll_with_page_keys(_scroll, event):
		get_viewport().set_input_as_handled()


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	# Fase 21 (P-21): arriba, lo próximo (la misión que sigue); antes quedaba debajo de las ocho líneas.
	var mission := GameState.next_mission()
	if mission:
		var m := make_label(tr("OFFICE_NEXT") % DaySummary.mission_line(mission), 0, false)
		m.name = "Next"
		m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
		m.modulate = UIStyle.COLOR_HIGHLIGHT
		_body.add_child(m)
	_section("OFFICE_LINES")
	for li in p.lines.size():
		var data: LineData = p.lines[li].data
		var line_name := tr("SIGN_LINE") % [li + 1, tr(data.name_key)]
		if p.lines[li].open:
			var row := _row(tr("OFFICE_LINE_ROW") % [line_name, p.lines[li].today_boxes, GameState.format_money(p.box_profit(li)),
				p.operators_in(li)])
			var go := _button(tr("OFFICE_GO_LINE") % (li + 1), true, true)
			go.name = "Go%d" % li
			go.pressed.connect(_on_go.bind(li))
			row.add_child(go)
		elif data.stage <= p.stage:
			_row(tr("OFFICE_LINE_CLOSED") % [line_name, GameState.format_money(data.door_cost())])
	_row(tr("OFFICE_TRUCKS") % ["%.1f×" % p.truck_speed(), p.truck_capacity()])
	# Lo de hoy (Fase 14): la subasta, el pedido, la inspección y el sello.
	var today := _today_lines(p)
	if not today.is_empty():
		var info := make_label("\n".join(today), 0, false)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		_body.add_child(info)
	if p.stage >= 2:
		_company_section(p)
	if p.stage >= 5 or p.partners > 0:
		_fleet_section(p)
	_speed_section()
	var notebook := _button(tr("OFFICE_NOTEBOOK") + " (%d/%d)" % [p.notebook.size(), p.notebook_total()], true, true)
	notebook.name = "Notebook"
	notebook.pressed.connect(func() -> void:
		get_tree().call_group("menu_host", "open_menu", "notebook"))
	_body.add_child(notebook)
	_shops_section()
	_fit_scroll.call_deferred()


func _today_lines(p: Plant) -> PackedStringArray:
	var lines: PackedStringArray = []
	if p.stage >= 2 and not p.market.is_empty():
		var parts: PackedStringArray = []
		for li in p.lines.size():
			if p.lines[li].open and li < p.market.size():
				# Lo que se aplica de verdad (revisión ronda 1 de la Fase 15: con jaulas, la trucha y el salmón no bajan).
				parts.append(("%s " + tr("FMT_PERCENT_SIGNED")) % [tr(p.lines[li].data.species.name_key) if p.lines[li].data.species else p.lines[li].data.id,
					roundi((p.market_mult(li) - 1.0) * 100.0)])
		if not parts.is_empty():
			lines.append(tr("OFFICE_MARKET") % ", ".join(parts))
	# Fase 15 (D-298): la temporada de hoy y lo que cambia.
	var season := GameState.active_season()
	if season:
		lines.append(tr("OFFICE_SEASON") % [tr(season.name_key), tr(season.description_key)])
	if not p.contract.is_empty():
		var c := p.contract
		var cname := tr(p.lines[int(c["line"])].data.name_key)
		if str(c.get("kind", "")) == "star":
			lines.append(tr("OFFICE_CONTRACT_STAR") % [int(c["done"]), int(c["need"]), cname, int(c.get("min_fresh", 90))])
		else:
			lines.append(tr("OFFICE_CONTRACT") % [int(c["done"]), int(c["need"]), cname, tr("FMT_PERCENT_SIGNED") % roundi((float(c["mult"]) - 1.0) * 100.0)])
	if p.inspection_today:
		lines.append(tr("OFFICE_INSPECTION_TODAY"))
	if p.seal_days > 0:
		lines.append(tr("OFFICE_SEAL") % p.seal_days)
	return lines


## La empresa grande: lo que se puede comprar según la etapa (el surtidor desde la nave, la marca desde la planta con
## muelle, el jefe de planta y el laboratorio desde el complejo).
func _company_section(p: Plant) -> void:
	_section("OFFICE_COMPANY")
	var bal := p.balance
	var items: Array[Array] = []
	# Al máximo, solo lo de ahora (revisión ronda 1: seguía diciendo el nivel siguiente junto a "Al máximo").
	if p.forklift and p.forklift_maxed():
		items.append(["forklift", tr("OFFICE_FORKLIFT_MAXED") % p.truck_capacity()])
	elif p.forklift:
		items.append(["forklift", tr("OFFICE_FORKLIFT_LEVEL") % [p.truck_capacity(), p.truck_capacity() + bal.forklift_capacity_step]])
	else:
		items.append(["forklift", tr("OFFICE_FORKLIFT_HIRE") % [bal.forklift_capacity, GameState.format_money(bal.forklift_wage)]])
	if p.stage >= 3 and p.brand_level >= bal.brand_max:
		items.append(["brand", tr("OFFICE_BRAND_MAXED") % roundi(bal.brand_step * 100.0 * p.brand_level)])
	elif p.stage >= 3:
		items.append(["brand", tr("OFFICE_BRAND") % [roundi(bal.brand_step * 100.0 * p.brand_level), roundi(bal.brand_step * 100.0 * (p.brand_level + 1))]])
	if p.stage >= 4:
		items.append(["manager", tr("OFFICE_MANAGER") % GameState.format_money(bal.manager_wage)])
		var cold_lvl := int(p.research.get("cold", 0))
		var pack_lvl := int(p.research.get("packing", 0))
		var auto_lvl := int(p.research.get("automation", 0))
		var texts := {"cold": tr("OFFICE_RESEARCH_COLD") % [bal.cold_research_capacity, cold_lvl, cold_lvl + 1],
			"packing": tr("OFFICE_RESEARCH_PACKING") % [pack_lvl, pack_lvl + 1],
			"automation": tr("OFFICE_RESEARCH_AUTOMATION") % [auto_lvl, auto_lvl + 1]}
		for kind in ["cold", "packing", "automation"]:
			var lvl := int(p.research.get(kind, 0))
			if lvl >= bal.research_max:
				items.append([kind, tr("OFFICE_RESEARCH_MAXED") % [tr("LAB_" + kind.to_upper()), lvl]])
			else:
				items.append([kind, texts[kind]])
	for item in items:
		var what: String = item[0]
		var row := _row(item[1])
		row.name = "CompanyRow_" + what.replace(":", "_")
		var problem := p.company_problem(what)
		if problem != "":
			# El jefe de planta ya contratado dice eso (no "Ya tiene operario", que es de las estaciones).
			var l := make_label(tr("OFFICE_MANAGER_HIRED" if problem == "PLANT_ALREADY_HIRED" else problem), 300, false)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			row.add_child(l)
			continue
		var cost := p.company_cost(what)
		var text := tr("BOARD_BUY") % GameState.format_money(cost)
		var b := _button(text, GameState.can_afford(cost), true, cost)
		b.name = "Company_" + what
		b.pressed.connect(_on_company.bind(what))
		row.add_child(b)


## Fase 15: la flota y la exportadora (barcos, jaulas, rutas y barcos de carga), los socios y la meta final.
func _fleet_section(p: Plant) -> void:
	_section("OFFICE_FLEET")
	var bal := p.balance
	if p.partners > 0:
		_row(tr("OFFICE_PARTNERS") % [p.partners, roundi(bal.partner_bonus * 100.0 * p.partners)])
	if p.stage >= 6:
		if bool(GameState.company.get("final", false)):
			var done := _row(tr("OFFICE_FINAL_DONE"))
			done.get_child(0).modulate = UIStyle.COLOR_HIGHLIGHT
		else:
			_row(tr("OFFICE_FINAL_GOAL") % [GameState.format_money(bal.final_day_profit),
				GameState.format_money(maxf(float(GameState.company.get("best_final_day", 0.0)), 0.0))])
			if p.routes.size() < Plant.ROUTES.size():
				_row(tr("OFFICE_FINAL_ROUTES") % [p.routes.size(), Plant.ROUTES.size()])
	if p.stage < 5:
		return
	var items: Array[Array] = []
	items.append(["boat", tr("OFFICE_BOATS") % [p.boats, bal.boat_max, roundi(bal.boat_bonus * 100.0), bal.boat_quota]])
	items.append(["cage", tr("OFFICE_CAGES") % [p.cages, bal.cage_max, roundi(bal.cage_bonus * 100.0)]])
	if p.stage >= 6:
		for r: Dictionary in Plant.ROUTES:
			var li := p.line_index(str(r["line"]))
			var line_name := tr(p.lines[li].data.name_key) if li >= 0 else str(r["line"])
			var mult := ("%.1f" % float(r["mult"])).replace(".", "," if TranslationServer.get_locale().begins_with("es") else ".")
			var cap := maxi(p.route_capacity(r["id"]), bal.route_capacity)
			if float(r["min_fresh"]) > 0.0:
				items.append(["route:" + str(r["id"]), tr("OFFICE_ROUTE_FRESH") % [tr(r["name_key"]), line_name, int(r["min_fresh"]), mult, cap]])
			else:
				items.append(["route:" + str(r["id"]), tr("OFFICE_ROUTE") % [tr(r["name_key"]), line_name, mult, cap]])
			if p.routes.has(r["id"]):
				items.append(["ship:" + str(r["id"]), tr("OFFICE_SHIP") % [tr(r["name_key"]), bal.ship_capacity]])
	for item in items:
		var what: String = item[0]
		var row := _row(item[1])
		row.name = "CompanyRow_" + what.replace(":", "_")
		var problem := p.company_problem(what)
		if problem != "":
			var l := make_label(tr(problem), 300, false)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			row.add_child(l)
			continue
		var cost := p.company_cost(what)
		var b := _button(tr("BOARD_BUY") % GameState.format_money(cost), GameState.can_afford(cost), true, cost)
		b.name = "Company_" + what.replace(":", "_")
		b.pressed.connect(_on_company.bind(what))
		row.add_child(b)


func _speed_section() -> void:
	var row := _row(tr("OFFICE_SPEED"))
	var current := int(GameState.company.get("speed", 1))
	var group := ButtonGroup.new()
	for speed in [1, 2, 3]:
		var b := make_small_button("")
		b.name = "Speed%d" % speed
		b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		b.text = "×%d" % speed
		b.toggle_mode = true
		b.button_group = group
		b.custom_minimum_size.x = 90
		b.set_pressed_no_signal(speed == current)
		b.pressed.connect(_on_speed.bind(speed))
		row.add_child(b)


func _shops_section() -> void:
	_section("OFFICE_SHOPS")
	var shops: Dictionary = GameState.company.get("shops", {})
	if shops.is_empty():
		_body.add_child(make_label(tr("OFFICE_NO_SHOPS"), 0, false))
		return
	for id: String in shops:
		var l := GameState.get_local(id)
		if l == null:
			continue
		var shop_name := tr(l.renovated_name_key if l.renovated_name_key != "" else l.name_key)
		var row := _row(tr("OFFICE_SHOP_ROW") % [shop_name, GameState.format_money(float(shops[id]))])
		var info := row.get_child(0) as Control
		var value := GameState.sale_value(id)
		var b := make_small_button("")
		b.name = "Sell_" + id
		b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		b.custom_minimum_size.x = 280
		if _confirm_id == id:
			((info as VBoxContainer).get_child(0) as Label).text = tr("OFFICE_SELL_CONFIRM") % [shop_name, GameState.format_money(value)]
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


func _section(key: String) -> void:
	var title := make_label(key)
	title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	_body.add_child(title)


func _row(text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	var l := make_label(text, 0, false)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(l)
	row.add_child(info)
	_body.add_child(row)
	return row


func _button(text: String, affordable: bool, enabled: bool, cost := 0.0) -> Button:
	var b := make_small_button("")
	b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	b.custom_minimum_size.x = 280
	# Sin "✓" delante (jurado de accesibilidad, Fase 21: parecía "ya comprado"); si no alcanza, lo dice abajo.
	b.text = text
	b.disabled = not enabled or not affordable
	if enabled and not affordable and cost > 0.0:
		b.text = tr("BOARD_MISSING") % [text, GameState.format_money(cost - GameState.money)]
	return b


func _fit_scroll() -> void:
	if _scroll == null or not is_inside_tree():
		return
	var content := _body.get_combined_minimum_size().y
	var outside := 0.0
	for child in _column.get_children():
		if child != _scroll and child is Control and (child as Control).visible:
			outside += (child as Control).get_combined_minimum_size().y + 12.0
	var available := maxf(get_viewport_rect().size.y - outside - 120.0, 160.0)
	_scroll.custom_minimum_size.y = minf(content, available)
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if content > available else ScrollContainer.SCROLL_MODE_DISABLED


func _on_go(li: int) -> void:
	close()
	get_tree().call_group("menu_host", "go_to_line", li)


func _on_company(what: String) -> void:
	if GameState.buy_company(what):
		Audio.play("coins", -4.0)
	refresh()
	_focus_company(what)


## El foco después de comprar (revisión rondas 1 y 2 de la Fase 15): en el botón de lo que se compró, aunque quede
## apagado (ya no alcanza la plata); si la fila ya no tiene botón (al máximo, o la ruta comprada), en el siguiente de
## la lista (la ruta → su barco de carga) o, si no hay, en el último. Antes se perdía y la flecha llevaba a Cerrar.
func _focus_company(what: String) -> void:
	var key := what.replace(":", "_")
	var b := _body.find_child("Company_" + key, true, false) as Button
	if b == null:
		# Las filas son hijas de _body, en el orden de la lista: la siguiente con botón o, si no hay, la anterior.
		var rows := _body.get_children()
		var start := rows.find(_body.get_node_or_null(NodePath("CompanyRow_" + key)))
		if start >= 0:
			for k in range(start + 1, rows.size()):
				b = _company_button_in(rows[k])
				if b:
					break
			if b == null:
				for k in range(start - 1, -1, -1):
					b = _company_button_in(rows[k])
					if b:
						break
	if b:
		b.grab_focus.call_deferred()


## El botón de comprar de una fila de la empresa (o null).
func _company_button_in(row: Node) -> Button:
	for c in row.get_children():
		if c is Button and str(c.name).begins_with("Company_"):
			return c as Button
	return null


func _on_speed(speed: int) -> void:
	GameState.company["speed"] = speed
	get_tree().call_group("menu_host", "apply_game_speed")


func _on_sell(id: String, shop_name: String) -> void:
	var value := GameState.sell_remote_shop(id)
	_confirm_id = ""
	if value > 0.0:
		Audio.play("register", -3.0)
		_message.text = tr("OFFICE_SOLD") % [shop_name, GameState.format_money(value)]
	refresh()
	focus_first.call_deferred()
