class_name WholesaleMenu
extends GameMenu
## Menú del mayorista: comprar pescado (precio del día) y bolsas de hielo.
## Lo comprado llega directo a la carretilla.
## Fase 12, Paso 7: "Repetir el último pedido" compra de una vez lo del último día que se compró (los pescados
## que hay en esta zona, el hielo y los limones), hasta donde alcance la plata y el espacio. Se usa una vez por
## visita (un doble clic no compra dos veces).

var cart: FishCart

var _grid: GridContainer
var _info: Label
var _message: Label
## Fase 18: la sugerencia del primer día (qué y cuánto comprar), en su propio renglón.
var _tip: Label
var _ice_label: Label
var _lemon_label: Label
var _repeat_row: HBoxContainer
var _repeat_label: Label
var _repeat_button: Button
## Ya se repitió el pedido en esta visita: el botón queda apagado hasta volver a abrir el menú.
var _repeated := false
## El primer botón de comprar: recibe el foco cuando se apaga el de repetir.
var _first_buy: Control


func _init() -> void:
	panel_width = 1100.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("WHOLESALE_TITLE", UIStyle.SIZE_SUBTITLE))
	var subtitle := UIStyle.make_title("WHOLESALE_SUBTITLE", UIStyle.SIZE_DETAIL)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)

	_repeat_row = HBoxContainer.new()
	_repeat_row.add_theme_constant_override("separation", 22)
	_repeat_label = make_label("", 640, false)
	_repeat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_repeat_row.add_child(_repeat_label)
	_repeat_button = make_small_button("WHOLESALE_REPEAT")
	_repeat_button.custom_minimum_size.x = 300
	_repeat_button.pressed.connect(_on_repeat)
	_repeat_row.add_child(_repeat_button)
	column.add_child(_repeat_row)

	_grid = GridContainer.new()
	_grid.columns = 6
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 8)
	column.add_child(_grid)

	var ice_row := HBoxContainer.new()
	ice_row.add_theme_constant_override("separation", 22)
	_ice_label = make_label("", 640, false)
	ice_row.add_child(_ice_label)
	var buy_ice := make_small_button("WHOLESALE_BUY_ICE")
	buy_ice.custom_minimum_size.x = 260
	buy_ice.pressed.connect(_on_buy_ice)
	ice_row.add_child(buy_ice)
	column.add_child(ice_row)

	var lemon_row := HBoxContainer.new()
	lemon_row.add_theme_constant_override("separation", 22)
	_lemon_label = make_label("", 640, false)
	lemon_row.add_child(_lemon_label)
	var buy_lemons := make_small_button("WHOLESALE_BUY_LEMONS")
	buy_lemons.custom_minimum_size.x = 260
	buy_lemons.pressed.connect(_on_buy_lemons)
	lemon_row.add_child(buy_lemons)
	column.add_child(lemon_row)

	_info = make_label("", 0, false)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_info)
	_message = make_label("", 0, false)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	_tip = make_label("", 0, false)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.modulate = UIStyle.COLOR_HIGHLIGHT
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_tip)

	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)


func refresh() -> void:
	for child in _grid.get_children():
		child.queue_free()
	for header in ["WHOLESALE_SPECIES", "WHOLESALE_PRICE", "WHOLESALE_WEIGHT", "WHOLESALE_EACH", "", ""]:
		var h := make_label(header)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		_grid.add_child(h)
	_first_focus = null
	_first_buy = null
	for s in GameState.get_zone_species():
		var price := GameState.get_wholesale_price(s.id)
		_grid.add_child(make_label(s.name_key, 170))
		var price_label := make_label("%s/kg" % GameState.format_money(price), 140, false)
		match GameState.get_news_for(s.id):
			"deal":
				price_label.text += "  " + tr("WHOLESALE_TAG_DEAL")
				price_label.modulate = UIStyle.good(Color(0.6, 1.0, 0.6))
			"shortage":
				price_label.text += "  " + tr("WHOLESALE_TAG_SHORTAGE")
				price_label.modulate = UIStyle.bad(Color(1.0, 0.55, 0.45))
		_grid.add_child(price_label)
		_grid.add_child(make_label("%.2f–%.2f kg" % [s.min_weight_kg, s.max_weight_kg], 170, false))
		_grid.add_child(make_label("≈ %s" % GameState.format_money(price * s.average_weight()), 120, false))
		var buy_one := make_small_button("WHOLESALE_BUY_1")
		buy_one.pressed.connect(_on_buy.bind(s, 1))
		_grid.add_child(buy_one)
		var buy_five := make_small_button("WHOLESALE_BUY_5")
		buy_five.pressed.connect(_on_buy.bind(s, 5))
		_grid.add_child(buy_five)
		if _first_focus == null:
			_first_focus = buy_one
			_first_buy = buy_one
	_update_repeat()
	# Lo más rápido primero: con Enter (o A en el mando) se repite el pedido de siempre.
	if _repeat_row.visible and not _repeated:
		_first_focus = _repeat_button
	_update_info()


## Lo del último pedido que se puede comprar aquí: [[id, cantidad]] (pescados de esta zona, hielo y limones).
## En la calle, si el último pedido no trajo hielo (fue en la pescadería, donde no hace falta), lleva el que
## falta para llenar la carretilla: sin hielo, el pescado se daña en la tarde (revisión del Paso 7).
func order_items() -> Array:
	var items := []
	for s in GameState.get_zone_species():
		if int(GameState.last_order.get(s.id, 0)) > 0:
			items.append([s.id, int(GameState.last_order[s.id])])
	if cart and not cart is ShopStock:
		var ice := int(GameState.last_order.get("ice", 0))
		if ice == 0 and not items.is_empty():
			ice = ceili(maxf(0.0, 100.0 - cart.ice_level) / maxf(GameState.balance.ice_per_bag, 1.0))
		if ice > 0:
			items.append(["ice", ice])
	if int(GameState.last_order.get("lemons", 0)) > 0:
		items.append(["lemons", int(GameState.last_order.lemons)])
	return items


## Lo que cuestan hoy, aquí, esos artículos (el pescado a su peso promedio).
func order_cost(items: Array) -> float:
	var cost := 0.0
	for item: Array in items:
		var key: String = item[0]
		var count := int(item[1])
		if key == "ice":
			cost += GameState.balance.ice_bag_price * count
		elif key == "lemons":
			cost += GameState.balance.lemon_pack_price * count
		else:
			cost += GameState.get_wholesale_price(key) * GameState.get_species(key).average_weight() * count
	return cost


## "Mojarra ×6, Bagre ×4, Hielo ×2" (sin plurales: funciona igual en español y en inglés).
func order_text(items: Array) -> String:
	var parts: PackedStringArray = []
	for item: Array in items:
		var key: String = item[0]
		var name := tr("WHOLESALE_ORDER_ICE") if key == "ice" else tr("WHOLESALE_ORDER_LEMONS") if key == "lemons" \
			else tr(GameState.get_species(key).name_key)
		parts.append("%s ×%d" % [name, int(item[1])])
	return ", ".join(parts)


func _update_repeat() -> void:
	var items := order_items()
	_repeat_row.visible = not items.is_empty() and cart != null
	_repeat_button.disabled = _repeated
	if items.is_empty():
		return
	_repeat_label.text = tr("WHOLESALE_REPEAT_ROW") % [order_text(items), GameState.format_money(order_cost(items))]


## Compra otra vez el último pedido: primero el hielo (si la plata no alcanza para todo, que la carretilla no
## quede sin hielo: sin él, el pescado se daña en la tarde), después el pescado y al final los limones, solo
## hasta tener los de un pedido (repetir dos veces no los duplica). Si no cabe más pescado sigue con lo demás;
## si se acaba la plata, para. Si compró algo, el botón se apaga hasta la próxima visita.
func _on_repeat() -> void:
	if _repeated:
		return
	var bought := []
	var problem := FishCart.BuyResult.OK
	var items := order_items()
	items = items.filter(func(i: Array) -> bool: return i[0] == "ice") + items.filter(func(i: Array) -> bool: return i[0] != "ice")
	for item: Array in items:
		var key: String = item[0]
		var count := int(item[1])
		if key == "lemons":
			var pack := maxi(GameState.balance.lemon_pack_size, 1)
			count = mini(count, ceili(maxf(0.0, float(count * pack - cart.lemons)) / float(pack)))
		var n := 0
		var result := FishCart.BuyResult.OK
		for i in count:
			if key == "ice":
				result = cart.buy_ice()
			elif key == "lemons":
				result = cart.buy_lemons()
			else:
				result = cart.buy_fish(GameState.get_species(key))
			if result != FishCart.BuyResult.OK:
				break
			n += 1
		if n > 0:
			bought.append([key, n])
			GameState.note_order(key, n)
		# Los limones del pedido quedan en el pedido de hoy aunque hoy sobren: si no, mañana ya no vendrían.
		if key == "lemons":
			GameState.keep_in_order(key, int(item[1]))
		if result == FishCart.BuyResult.NO_MONEY:
			problem = result
			break
		if result == FishCart.BuyResult.NO_SPACE:
			problem = result
	var lines: PackedStringArray = []
	if not bought.is_empty():
		lines.append(tr("WHOLESALE_REPEATED") % order_text(bought))
	if problem == FishCart.BuyResult.NO_SPACE:
		lines.append(_full_text())
	elif problem == FishCart.BuyResult.NO_MONEY:
		lines.append(tr("NOT_ENOUGH_MONEY"))
	if lines.is_empty():
		lines.append(tr("WHOLESALE_REPEAT_NOTHING"))
	_message.text = " ".join(lines)
	if not bought.is_empty():
		_repeated = true
		var had_focus := _repeat_button.has_focus()
		_repeat_button.disabled = true
		if had_focus and _first_buy and is_instance_valid(_first_buy):
			_first_buy.grab_focus()
	_update_info()


## "La carretilla está llena" o, en la pescadería, "Las neveras y vitrinas están llenas".
func _full_text() -> String:
	return tr("SHOP_STORAGE_FULL") if cart is ShopStock else tr("CART_FULL")


func _update_info() -> void:
	if cart == null:
		return
	_ice_label.text = tr("WHOLESALE_ICE_ROW") % [GameState.format_money(GameState.balance.ice_bag_price),
		GameState.balance.ice_per_bag, cart.ice_level]
	_lemon_label.text = tr("WHOLESALE_LEMON_ROW") % [GameState.format_money(GameState.balance.lemon_pack_price),
		GameState.balance.lemon_pack_size, cart.lemons]
	_info.text = tr("WHOLESALE_INFO") % [GameState.format_money(GameState.money),
		cart.capacity - cart.free_slots(), cart.capacity]


func _on_buy(species: FishSpecies, count: int) -> void:
	var bought := 0
	var result := FishCart.BuyResult.OK
	for i in count:
		result = cart.buy_fish(species)
		if result != FishCart.BuyResult.OK:
			break
		bought += 1
	GameState.note_order(species.id, bought)
	if bought > 0:
		_message.text = tr("WHOLESALE_BOUGHT") % [bought, tr(species.name_key)]
	if result == FishCart.BuyResult.NO_SPACE:
		_message.text = _full_text()
	elif result == FishCart.BuyResult.NO_MONEY:
		_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func _on_buy_ice() -> void:
	match cart.buy_ice():
		FishCart.BuyResult.OK:
			GameState.note_order("ice", 1)
			_message.text = tr("WHOLESALE_ICE_BOUGHT")
		FishCart.BuyResult.FULL_ICE:
			_message.text = tr("WHOLESALE_ICE_FULL")
		FishCart.BuyResult.NO_MONEY:
			_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func _on_buy_lemons() -> void:
	if cart.buy_lemons() == FishCart.BuyResult.OK:
		GameState.note_order("lemons", 1)
		_message.text = tr("WHOLESALE_LEMONS_BOUGHT")
	else:
		_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func open() -> void:
	_message.text = ""
	# Fase 18 (P-39): el primer día, con la carretilla vacía al abrir, qué y cuánto comprar (queda mientras se compra).
	var empty := cart == null or not cart.has_method("get_fish") or (cart.get_fish() as Array).is_empty()
	_tip.text = tr("WHOLESALE_FIRST_DAY_TIP") if GameState.day <= 1 and empty else ""
	_tip.visible = _tip.text != ""
	_repeated = false
	super.open()
