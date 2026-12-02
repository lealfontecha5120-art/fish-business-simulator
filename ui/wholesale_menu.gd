class_name WholesaleMenu
extends GameMenu
## Menú del mayorista: comprar pescado (precio del día) y bolsas de hielo.
## Lo comprado llega directo a la carretilla.

var cart: FishCart

var _grid: GridContainer
var _info: Label
var _message: Label
var _ice_label: Label
var _lemon_label: Label


func _init() -> void:
	panel_width = 1100.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("WHOLESALE_TITLE", UIStyle.SIZE_SUBTITLE))
	var subtitle := UIStyle.make_title("WHOLESALE_SUBTITLE", UIStyle.SIZE_DETAIL)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)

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
	for s in GameState.get_zone_species():
		var price := GameState.get_wholesale_price(s.id)
		_grid.add_child(make_label(s.name_key, 170))
		var price_label := make_label("%s/kg" % GameState.format_money(price), 140, false)
		match GameState.get_news_for(s.id):
			"deal":
				price_label.text += "  " + tr("WHOLESALE_TAG_DEAL")
				price_label.modulate = Color(0.6, 1.0, 0.6)
			"shortage":
				price_label.text += "  " + tr("WHOLESALE_TAG_SHORTAGE")
				price_label.modulate = Color(1.0, 0.55, 0.45)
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
	_update_info()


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
	if bought > 0:
		_message.text = tr("WHOLESALE_BOUGHT") % [bought, tr(species.name_key)]
	if result == FishCart.BuyResult.NO_SPACE:
		_message.text = tr("CART_FULL")
	elif result == FishCart.BuyResult.NO_MONEY:
		_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func _on_buy_ice() -> void:
	match cart.buy_ice():
		FishCart.BuyResult.OK:
			_message.text = tr("WHOLESALE_ICE_BOUGHT")
		FishCart.BuyResult.FULL_ICE:
			_message.text = tr("WHOLESALE_ICE_FULL")
		FishCart.BuyResult.NO_MONEY:
			_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func _on_buy_lemons() -> void:
	if cart.buy_lemons() == FishCart.BuyResult.OK:
		_message.text = tr("WHOLESALE_LEMONS_BOUGHT")
	else:
		_message.text = tr("NOT_ENOUGH_MONEY")
	_update_info()


func open() -> void:
	_message.text = ""
	super.open()
