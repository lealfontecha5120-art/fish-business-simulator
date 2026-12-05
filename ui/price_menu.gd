class_name PriceMenu
extends GameMenu
## Menú de la pizarra: el jugador fija su precio de venta por kilo.
## Muestra el costo de hoy en el mayorista y el precio de referencia del barrio.

const STEP := 0.1

var _grid: GridContainer
var _help: Label
var _price_labels := {}
var _margin_labels := {}
## Fase 22 (P-27): cada precio dice con palabras si es justo, algo caro o muy caro (antes solo con el color: con la
## opción para daltonismo, el amarillo y el naranja casi no se distinguían).
var _verdict_labels := {}


func _init() -> void:
	panel_width = 1100.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("PRICES_TITLE", UIStyle.SIZE_SUBTITLE))
	_help = UIStyle.make_title("PRICES_HELP", UIStyle.SIZE_DETAIL)
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_help)
	var levels := UIStyle.make_title("PRICES_LEVELS", UIStyle.SIZE_DETAIL)
	levels.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(levels)
	_grid = GridContainer.new()
	_grid.columns = 8
	_grid.add_theme_constant_override("h_separation", 18)
	_grid.add_theme_constant_override("v_separation", 8)
	column.add_child(_grid)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)


func refresh() -> void:
	GameState.prices_reviewed = true
	GameState.mark_tutorial("prices")
	# Con colores para daltonismo la ayuda dice azul y naranja (revisión del Paso 8).
	_help.text = UIStyle.color_key("PRICES_HELP")
	for child in _grid.get_children():
		child.queue_free()
	_price_labels.clear()
	_margin_labels.clear()
	_verdict_labels.clear()
	for header in ["WHOLESALE_SPECIES", "PRICES_COST", "PRICES_REFERENCE", "", "PRICES_YOURS", "", "PRICES_VERDICT", "PRICES_MARGIN"]:
		var h := make_label(header)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		_grid.add_child(h)
	_first_focus = null
	for s in GameState.get_zone_species():
		_grid.add_child(make_label(s.name_key, 160))
		_grid.add_child(make_label("%s/kg" % GameState.format_money(GameState.get_wholesale_price(s.id)), 120, false))
		_grid.add_child(make_label("%s/kg" % GameState.format_money(GameState.get_reference_price(s.id)), 120, false))
		var minus := make_small_button("−")
		minus.custom_minimum_size.x = 56
		minus.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		minus.pressed.connect(_change.bind(s.id, -STEP))
		_grid.add_child(minus)
		var price_label := make_label("", 130, false)
		price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_grid.add_child(price_label)
		_price_labels[s.id] = price_label
		var plus := make_small_button("+")
		plus.custom_minimum_size.x = 56
		plus.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		plus.pressed.connect(_change.bind(s.id, STEP))
		_grid.add_child(plus)
		var verdict := make_label("", 120)
		_grid.add_child(verdict)
		_verdict_labels[s.id] = verdict
		var margin := make_label("", 130, false)
		_grid.add_child(margin)
		_margin_labels[s.id] = margin
		if _first_focus == null:
			_first_focus = plus
		_update_row(s.id)


func _change(species_id: String, amount: float) -> void:
	GameState.set_sell_price(species_id, GameState.get_sell_price(species_id) + amount)
	_update_row(species_id)


func _update_row(species_id: String) -> void:
	var price := GameState.get_sell_price(species_id)
	var cost := GameState.get_wholesale_price(species_id)
	var reference := GameState.get_reference_price(species_id)
	var price_label: Label = _price_labels[species_id]
	price_label.text = GameState.format_money(price)
	# Verde: precio justo. Amarillo: algo caro. Rojo: muchos clientes no lo pagarán (con colores para
	# daltonismo, azul y naranja en vez de verde y rojo).
	var level := price_level(price, reference)
	price_label.modulate = [UIStyle.good(Color(0.6, 1.0, 0.6)), Color(1.0, 0.9, 0.5), UIStyle.bad(Color(1.0, 0.5, 0.45))][level]
	var verdict: Label = _verdict_labels[species_id]
	verdict.text = ["PRICE_LEVEL_FAIR", "PRICE_LEVEL_BIT_HIGH", "PRICE_LEVEL_TOO_HIGH"][level]
	verdict.modulate = price_label.modulate
	var margin_label: Label = _margin_labels[species_id]
	margin_label.text = "%s/kg" % GameState.format_money(price - cost)
	margin_label.modulate = UIStyle.good(Color(0.6, 1.0, 0.6)) if price > cost else UIStyle.bad(Color(1.0, 0.5, 0.45))


## 0: justo (hasta el precio de la zona), 1: algo caro (hasta un 15 % más), 2: muy caro.
static func price_level(price: float, reference: float) -> int:
	if price <= reference:
		return 0
	return 1 if price <= reference * 1.15 else 2
